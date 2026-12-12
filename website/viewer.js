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
const canvas = document.createElement('canvas');
const context = canvas.getContext('2d');
viewport.prepend(canvas);

let yaw = -0.45;
let pitch = 0.65;
let zoom = 1;
let radius = 1;
let faces = [];
let request = 0;
let frame;
const pointers = new Map();

function readStl(buffer, color) {
  const data = new DataView(buffer);
  const count = data.getUint32(80, true);
  if (!count || data.byteLength !== 84 + 50 * count) throw new Error('Invalid binary STL');
  const material = /^#[\da-f]{6}$/i.test(color || '') ? color : '#d6c7ad';
  const rgb = material.slice(1).match(/../g).map(channel => parseInt(channel, 16));
  return Array.from({ length: count }, (_, index) => {
    const start = 84 + index * 50;
    const readVector = offset => [0, 1, 2].map(axis => data.getFloat32(start + offset + axis * 4, true));
    return { normal: readVector(0), vertices: [12, 24, 36].map(readVector), rgb };
  });
}

function centerFaces(triangles) {
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  for (const face of triangles) {
    for (const vertex of face.vertices) {
      vertex.forEach((value, axis) => {
        min[axis] = Math.min(min[axis], value);
        max[axis] = Math.max(max[axis], value);
      });
    }
  }
  const center = min.map((value, axis) => (value + max[axis]) / 2);
  radius = Math.hypot(...max.map((value, axis) => value - center[axis]));
  for (const face of triangles) {
    face.vertices = face.vertices.map(vertex => vertex.map((value, axis) => value - center[axis]));
  }
  return triangles;
}

function draw() {
  frame = undefined;
  const width = viewport.clientWidth;
  const height = viewport.clientHeight;
  const density = Math.min(devicePixelRatio || 1, 3);
  const pixelWidth = Math.round(width * density);
  const pixelHeight = Math.round(height * density);
  if (canvas.width !== pixelWidth || canvas.height !== pixelHeight) {
    canvas.width = pixelWidth;
    canvas.height = pixelHeight;
    canvas.style.width = width + 'px';
    canvas.style.height = height + 'px';
  }
  context.setTransform(density, 0, 0, density, 0, 0);
  context.clearRect(0, 0, width, height);
  const scale = Math.min(width, height) * 0.46 * zoom / radius;
  const cy = Math.cos(yaw), sy = Math.sin(yaw);
  const cp = Math.cos(pitch), sp = Math.sin(pitch);

  function rotate([x, y, z]) {
    const depth = x * sy + y * cy;
    return [x * cy - y * sy, z * cp + depth * sp, z * sp - depth * cp];
  }

  const projected = faces.map(({ normal, vertices, rgb }) => {
    const points = vertices.map(rotate);
    const [nx, ny, nz] = rotate(normal);
    const depth = points.reduce((sum, point) => sum + point[2], 0);
    const light = Math.max(0, Math.min(1, -0.32 * nx + 0.5 * ny + 0.8 * nz));
    return { points, depth, nz, light, rgb };
  }).filter(face => face.nz > 0).sort((a, b) => a.depth - b.depth);

  context.lineWidth = 0.5;
  context.lineJoin = 'round';
  for (const { points, light, rgb } of projected) {
    const illumination = 0.39 + 0.61 * light;
    const color = `rgb(${rgb.map(channel => Math.round(channel * illumination)).join(' ')})`;
    context.fillStyle = color;
    context.strokeStyle = color;
    context.beginPath();
    points.forEach(([x, y], index) => {
      const px = width / 2 + x * scale;
      const py = height / 2 - y * scale;
      if (index === 0) context.moveTo(px, py);
      else context.lineTo(px, py);
    });
    context.closePath();
    context.fill();
    context.stroke();
  }
}

function scheduleDraw() {
  if (frame === undefined) frame = requestAnimationFrame(draw);
}

function changeZoom(factor) {
  zoom = Math.max(0.35, Math.min(5, zoom * factor));
  scheduleDraw();
}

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

async function fetchMesh(mesh) {
    const response = await fetch(mesh.stl, {cache:'no-cache'});
    if (!response.ok) throw new Error('HTTP ' + response.status);
    return readStl(await response.arrayBuffer(), mesh.color);
}

async function loadMeshes(view) {
    if (view.parts?.length) {
        try {
            return (await Promise.all(view.parts.map(fetchMesh))).flat();
        } catch {
            // A missing material asset should leave the standard STL usable.
        }
    }
    return fetchMesh(view);
}

async function load(view, button) {
    const id = ++request;
    faces = [];
    scheduleDraw();
    const imageUrl = new URL(view.image, document.baseURI);
    imageUrl.searchParams.set('rev', catalogue.revision);
    preview.src = imageUrl;
    preview.hidden = false;
    imageLink.href = imageUrl;
    imageLink.hidden = false;
    source.href = 'https://github.com/cylim76/3d-models/blob/' + catalogue.revision + '/' + view.source;
    source.hidden = false;
    for (const b of viewNav.querySelectorAll('button')) b.setAttribute('aria-pressed', b === button);
    status.textContent = '正在加载 3D 模型…';
    try {
        const triangles = await loadMeshes(view);
        if (id !== request) return;
        faces = centerFaces(triangles);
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
    faces = [];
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
