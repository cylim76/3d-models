const viewport = document.querySelector('#viewer');
const status = document.querySelector('#status');
const select = document.querySelector('#design');
const viewNav = document.querySelector('#views');
const metadata = document.querySelector('#metadata');
const source = document.querySelector('#model-source');
const preview = document.querySelector('#preview');
const imageLink = document.querySelector('#image-link');
const printLinks = document.querySelector('#print-links');
let catalogue;
let renderer;

let yaw = -0.45;
let pitch = 0.65;
let zoom = 1;
let geometry;
let request = 0;
let frame;
const pointers = new Map();
const meshCache = new Map();
const rotation = new Float32Array(9);

function readStl(buffer, color, palette = []) {
  const data = new DataView(buffer);
  if (data.byteLength < 84) throw new Error('Invalid binary STL');
  const count = data.getUint32(80, true);
  if (!count || data.byteLength !== 84 + 50 * count) throw new Error('Invalid binary STL');
  function rgb(value) {
    const hex = /^#[\da-f]{6}$/i.test(value || '') ? value : '#d6c7ad';
    return hex.slice(1).match(/../g).map(channel => parseInt(channel, 16));
  }
  return { data, count, color: rgb(color), palette: palette.map(rgb) };
}

function buildGeometry(meshes) {
  const count = meshes.reduce((sum, mesh) => sum + mesh.count, 0);
  const vertices = new Float32Array(count * 18);
  const colors = new Uint8Array(count * 9);
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  let offset = 0;
  for (const mesh of meshes) {
    for (let i = 0; i < mesh.count; i++) {
      const start = 84 + i * 50;
      const rgb = mesh.palette[mesh.data.getUint16(start + 48, true)] || mesh.color;
      for (let j = 0; j < 3; j++, offset += 6) {
        for (let axis = 0; axis < 3; axis++) {
          const point = mesh.data.getFloat32(start + 12 + 12 * j + 4 * axis, true);
          vertices[offset + axis] = point;
          vertices[offset + 3 + axis] = mesh.data.getFloat32(start + 4 * axis, true);
          colors[offset / 2 + axis] = rgb[axis];
          min[axis] = Math.min(min[axis], point);
          max[axis] = Math.max(max[axis], point);
        }
      }
    }
  }
  const center = min.map((value, axis) => (value + max[axis]) / 2);
  const radius = Math.hypot(...max.map((value, axis) => value - center[axis])) || 1;
  return { vertices, colors, center, radius, count };
}

function webglRenderer(canvas) {
  const gl = canvas.getContext('webgl', { antialias: true, alpha: true });
  if (!gl) throw new Error('WebGL unavailable');
  function compile(kind, source) {
    const shader = gl.createShader(kind);
    gl.shaderSource(shader, source);
    gl.compileShader(shader);
    if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(shader));
    return shader;
  }
  const program = gl.createProgram();
  gl.attachShader(program, compile(gl.VERTEX_SHADER, `
    attribute vec3 position;
    attribute vec3 normal;
    attribute vec3 color;
    uniform mat3 rotation;
    uniform vec3 center;
    uniform vec3 scale;
    varying vec3 litColor;
    void main() {
      vec3 point = rotation * (position - center);
      float shade = clamp(dot(rotation * normal, vec3(-0.32, 0.5, 0.8)), 0.0, 1.0);
      litColor = color * (0.39 + 0.61 * shade);
      gl_Position = vec4(point * scale, 1.0);
    }
  `));
  gl.attachShader(program, compile(gl.FRAGMENT_SHADER, `
    precision mediump float;
    varying vec3 litColor;
    void main() { gl_FragColor = vec4(litColor, 1.0); }
  `));
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program));
  gl.useProgram(program);
  gl.enable(gl.DEPTH_TEST);
  gl.enable(gl.CULL_FACE);
  gl.clearColor(0, 0, 0, 0);
  const vertexBuffer = gl.createBuffer();
  const colorBuffer = gl.createBuffer();
  function attribute(id, type, normalized, stride, offset) {
    const location = gl.getAttribLocation(program, id);
    gl.enableVertexAttribArray(location);
    gl.vertexAttribPointer(location, 3, type, normalized, stride, offset);
  }
  gl.bindBuffer(gl.ARRAY_BUFFER, vertexBuffer);
  attribute('position', gl.FLOAT, false, 24, 0);
  attribute('normal', gl.FLOAT, false, 24, 12);
  gl.bindBuffer(gl.ARRAY_BUFFER, colorBuffer);
  attribute('color', gl.UNSIGNED_BYTE, true, 0, 0);
  const pose = gl.getUniformLocation(program, 'rotation');
  const center = gl.getUniformLocation(program, 'center');
  const scale = gl.getUniformLocation(program, 'scale');
  canvas.dataset.renderer = 'webgl';
  return {
    canvas,
    setGeometry(mesh) {
      if (!mesh) return;
      gl.bindBuffer(gl.ARRAY_BUFFER, vertexBuffer);
      gl.bufferData(gl.ARRAY_BUFFER, mesh.vertices, gl.STATIC_DRAW);
      gl.bindBuffer(gl.ARRAY_BUFFER, colorBuffer);
      gl.bufferData(gl.ARRAY_BUFFER, mesh.colors, gl.STATIC_DRAW);
      gl.uniform3fv(center, mesh.center);
    },
    draw(width, height, density, size) {
      gl.viewport(0, 0, canvas.width, canvas.height);
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      if (!geometry) return;
      gl.uniformMatrix3fv(pose, false, rotation);
      gl.uniform3f(scale, 2 * size / width, 2 * size / height, -0.95 / geometry.radius);
      gl.drawArrays(gl.TRIANGLES, 0, 3 * geometry.count);
    },
  };
}

function canvasRenderer(canvas) {
  const context = canvas.getContext('2d');
  canvas.dataset.renderer = 'canvas';
  let projected, depths, shades;
  const visible = [];
  return {
    canvas,
    setGeometry(mesh) {
      const count = mesh?.count || 0;
      projected = new Float32Array(count * 6);
      depths = new Float32Array(count);
      shades = new Float32Array(count);
    },
    draw(width, height, density, size) {
      context.setTransform(density, 0, 0, density, 0, 0);
      context.clearRect(0, 0, width, height);
      if (!geometry) return;
      const { vertices, colors, center, count } = geometry;
      const [xx, yx, zx, xy, yy, zy, xz, yz, zz] = rotation;
      visible.length = 0;
      for (let i = 0; i < count; i++) {
        const offset = i * 18;
        const nx = vertices[offset + 3], ny = vertices[offset + 4], nz = vertices[offset + 5];
        const normalZ = zx * nx + zy * ny + zz * nz;
        if (normalZ <= 0) continue;
        const light = -0.32 * (xx * nx + xy * ny + xz * nz) + 0.5 * (yx * nx + yy * ny + yz * nz) + 0.8 * normalZ;
        shades[i] = 0.39 + 0.61 * Math.max(0, Math.min(1, light));
        let depth = 0;
        for (let j = 0; j < 3; j++) {
          const start = offset + j * 6;
          const x = vertices[start] - center[0], y = vertices[start + 1] - center[1], z = vertices[start + 2] - center[2];
          projected[6 * i + 2 * j] = width / 2 + size * (xx * x + xy * y + xz * z);
          projected[6 * i + 2 * j + 1] = height / 2 - size * (yx * x + yy * y + yz * z);
          depth += zx * x + zy * y + zz * z;
        }
        depths[i] = depth;
        visible.push(i);
      }
      visible.sort((a, b) => depths[a] - depths[b]);
      context.lineWidth = 0.8;
      context.lineJoin = 'round';
      for (const i of visible) {
        const shade = shades[i];
        const c = i * 9, p = i * 6;
        const color = `rgb(${Math.round(colors[c] * shade)} ${Math.round(colors[c + 1] * shade)} ${Math.round(colors[c + 2] * shade)})`;
        context.fillStyle = color;
        context.strokeStyle = color;
        context.beginPath();
        context.moveTo(projected[p], projected[p + 1]);
        context.lineTo(projected[p + 2], projected[p + 3]);
        context.lineTo(projected[p + 4], projected[p + 5]);
        context.closePath();
        context.fill();
        context.stroke();
      }
    },
  };
}

function draw() {
  frame = undefined;
  const width = viewport.clientWidth;
  const height = viewport.clientHeight;
  if (!width || !height) return;
  const canvas = renderer.canvas;
  const density = Math.min(devicePixelRatio || 1, canvas.dataset.renderer === 'webgl' ? 3 : 2);
  const pixelWidth = Math.round(width * density);
  const pixelHeight = Math.round(height * density);
  if (canvas.width !== pixelWidth || canvas.height !== pixelHeight) {
    canvas.width = pixelWidth;
    canvas.height = pixelHeight;
    canvas.style.width = width + 'px';
    canvas.style.height = height + 'px';
  }
  const cy = Math.cos(yaw), sy = Math.sin(yaw);
  const cp = Math.cos(pitch), sp = Math.sin(pitch);
  rotation.set([cy, sy * sp, -sy * cp, -sy, cy * sp, -cy * cp, 0, cp, sp]);
  renderer.draw(width, height, density, Math.min(width, height) * 0.46 * zoom / (geometry?.radius || 1));
}

function scheduleDraw() {
  if (frame === undefined) frame = requestAnimationFrame(draw);
}

function changeZoom(factor) {
  zoom = Math.max(0.35, Math.min(5, zoom * factor));
  scheduleDraw();
}

function setupRenderer(webgl = true) {
  const previous = renderer?.canvas;
  if (webgl) {
    try {
      renderer = webglRenderer(document.createElement('canvas'));
    } catch {
      return setupRenderer(false);
    }
  } else {
    renderer = canvasRenderer(document.createElement('canvas'));
  }
  const { canvas } = renderer;
  if (previous) previous.replaceWith(canvas);
  else viewport.prepend(canvas);
  pointers.clear();
  renderer.setGeometry(geometry);
  canvas.addEventListener('webglcontextlost', event => {
    event.preventDefault();
    setupRenderer(false);
    scheduleDraw();
  }, { once: true });
  canvas.addEventListener('pointerdown', event => {
    canvas.setPointerCapture(event.pointerId);
    pointers.set(event.pointerId, [event.clientX, event.clientY]);
  });
  canvas.addEventListener('pointermove', event => {
    const previous = pointers.get(event.pointerId);
    if (!previous) return;
    const current = [event.clientX, event.clientY];
    if (pointers.size === 1) {
      yaw += (current[0] - previous[0]) * 0.012;
      pitch = Math.max(-1.56, Math.min(1.56, pitch + (current[1] - previous[1]) * 0.012));
    } else if (pointers.size === 2) {
      const other = [...pointers.entries()].find(([id]) => id !== event.pointerId)[1];
      const distance = point => Math.hypot(point[0] - other[0], point[1] - other[1]);
      changeZoom(distance(current) / Math.max(1, distance(previous)));
    }
    pointers.set(event.pointerId, current);
    scheduleDraw();
  });
  canvas.addEventListener('lostpointercapture', event => pointers.delete(event.pointerId));
  canvas.addEventListener('wheel', event => {
    event.preventDefault();
    changeZoom(Math.exp(-event.deltaY * 0.001));
  }, { passive: false });
}

function assetUrl(path) {
  const url = new URL(path, document.baseURI);
  url.searchParams.set('rev', catalogue.revision);
  return url;
}

async function fetchMesh(mesh) {
  async function fetchAsset(path, compressed) {
    const response = await fetch(assetUrl(path));
    if (!response.ok) throw new Error('HTTP ' + response.status);
    const content = compressed ? new Response(response.body.pipeThrough(new DecompressionStream('gzip'))) : response;
    return readStl(await content.arrayBuffer(), mesh.color, mesh.palette);
  }
  if (mesh.gzip && typeof DecompressionStream === 'function') {
    try {
      return await fetchAsset(mesh.gzip, true);
    } catch {
      // The original asset also works on browsers without compressed preview support.
    }
  }
  return fetchAsset(mesh.stl, false);
}

async function loadMeshes(view) {
  const cached = meshCache.get(view);
  if (cached) {
    meshCache.delete(view);
    meshCache.set(view, cached);
    return cached;
  }
  async function selected() {
    if (view.preview) {
      try { return [await fetchMesh(view.preview)]; } catch { /* Fall back to the standard mesh. */ }
    }
    if (view.parts?.length) {
      try { return await Promise.all(view.parts.map(fetchMesh)); } catch { /* Fall back to the standard mesh. */ }
    }
    return [await fetchMesh(view)];
  }
  const pending = selected();
  meshCache.set(view, pending);
  if (meshCache.size > 3) meshCache.delete(meshCache.keys().next().value);
  try {
    return await pending;
  } catch (error) {
    if (meshCache.get(view) === pending) meshCache.delete(view);
    throw error;
  }
}

async function load(view, button) {
    const id = ++request;
    geometry = undefined;
    scheduleDraw();
    const imageUrl = assetUrl(view.image);
    preview.src = imageUrl;
    preview.hidden = false;
    imageLink.href = imageUrl;
    imageLink.hidden = false;
    source.href = 'https://github.com/cylim76/3d-models/blob/' + catalogue.revision + '/' + view.source;
    source.hidden = false;
    for (const b of viewNav.querySelectorAll('button')) b.setAttribute('aria-pressed', b === button);
    status.textContent = '正在加载 3D 模型…';
    try {
        const meshes = await loadMeshes(view);
        if (id !== request) return;
        geometry = buildGeometry(meshes);
        renderer.setGeometry(geometry);
        zoom = 1;
        if (view.camera) {
            yaw = -view.camera[1] * Math.PI / 180;
            pitch = Math.max(-1.56, Math.min(1.56, (90 - view.camera[0]) * Math.PI / 180));
        }
        scheduleDraw();
        status.textContent = '拖动旋转 · 滚轮或双指缩放';
    } catch {
        if (id === request) status.textContent = '3D 模型加载失败，仍可查看 PNG（如已生成）。';
    }
}
function choose() {
    ++request;
    const d = catalogue.designs.find(d => d.id === select.value);
    const origins = d.derived_from.map(o => o.id + ' V' + o.version).join(' + ');
    const state = {prototype:'试装', development:'开发中'}[d.status] || d.status;
    metadata.textContent = ['V' + d.version, state, d.description, origins && '源自 ' + origins].filter(Boolean).join(' · ');
    viewNav.replaceChildren();
    printLinks.replaceChildren();
    const printFiles = d.print_files || [];
    if (printFiles.length) {
        const label = document.createElement('strong');
        label.textContent = '下载打印 STL：';
        printLinks.append(label);
        for (const f of printFiles) {
            const a = document.createElement('a');
            a.href = f.url;
            a.download = f.filename;
            a.textContent = ({layout:'全套',base:'仅底壳',lid:'仅上盖'})[f.id] || f.title;
            a.title = f.filename;
            printLinks.append(a);
        }
        const note = document.createElement('small');
        note.textContent = d.status === 'development' ? '（试装版，尚未实物验证）' : '（请按设计说明检查打印条件）';
        printLinks.append(note);
    }
    preview.hidden = imageLink.hidden = source.hidden = true;
    geometry = undefined;
    scheduleDraw();
    if (!d.views.length) { status.textContent = '待开发，暂无可预览 CAD 模型'; return; }
    for (const v of d.views) {
        const b = document.createElement('button');
        b.textContent = v.title;
        b.addEventListener('click', () => load(v,b));
        viewNav.append(b);
    }
    load(d.views[0],viewNav.firstChild);
}
setupRenderer();
new ResizeObserver(scheduleDraw).observe(viewport);
try {
    const response = await fetch('./catalogue.json',{cache:'no-cache'});
    if (!response.ok) throw new Error('Catalogue unavailable');
    catalogue = await response.json();
    for (const d of catalogue.designs) {
        const o = document.createElement('option');
        o.value = d.id;
        o.textContent = d.id + ' · ' + d.title;
        select.append(o);
    }
    select.addEventListener('change',choose);
    if (catalogue.designs.length) choose();
    else status.textContent = '暂无登记模型';
} catch { status.textContent = '模型清单加载失败，请刷新重试。'; }
