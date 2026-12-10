const viewport = document.querySelector('#viewer');
const status = document.querySelector('#status');
const buttons = document.querySelectorAll('[data-view]');
const models = document.querySelectorAll('[data-model]');
const title = document.querySelector('#model-title');
const source = document.querySelector('#model-source');
const localSource = source.getAttribute('href');
let model = 'esp32-c6';
const version = new URL(import.meta.url).searchParams.get('v');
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

function readStl(buffer) {
  const data = new DataView(buffer);
  const count = data.getUint32(80, true);
  if (!count || data.byteLength !== 84 + 50 * count) throw new Error('Invalid binary STL');
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  const triangles = Array.from({ length: count }, (_, index) => {
    const start = 84 + index * 50;
    const readVector = offset => [0, 1, 2].map(axis => data.getFloat32(start + offset + axis * 4, true));
    const vertices = [12, 24, 36].map(readVector);
    for (const vertex of vertices) {
      vertex.forEach((value, axis) => {
        min[axis] = Math.min(min[axis], value);
        max[axis] = Math.max(max[axis], value);
      });
    }
    return { normal: readVector(0), vertices };
  });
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

  const projected = faces.map(({ normal, vertices }) => {
    const points = vertices.map(rotate);
    const [nx, ny, nz] = rotate(normal);
    const depth = points.reduce((sum, point) => sum + point[2], 0);
    const light = Math.max(0, -0.32 * nx + 0.5 * ny + 0.8 * nz);
    return { points, depth, nz, light };
  }).filter(face => face.nz > 0).sort((a, b) => a.depth - b.depth);

  context.lineWidth = 0.5;
  context.lineJoin = 'round';
  for (const { points, light } of projected) {
    const color = `hsl(206 48% ${29 + 35 * light}%)`;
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

function selectModel(button) {
  model = button.dataset.model;
  const standalone = model === 'esp32-c6';
  title.textContent = button.textContent;
  models.forEach(entry => entry.setAttribute('aria-pressed', entry === button));
  buttons.forEach(entry => { entry.hidden = !standalone; });
  source.href = standalone
    ? localSource
    : `https://github.com/cylim76/3d-models/blob/${version === 'local' ? 'main' : version}/${button.dataset.source}`;
  source.toggleAttribute('download', standalone);
  source.textContent = standalone ? '下载 .scad' : '查看 .scad';
  load(standalone ? 'layout' : model);
}

async function load(view) {
  const id = ++request;
  faces = [];
  scheduleDraw();
  status.textContent = '正在加载 3D 模型…';
  try {
    const response = await fetch(`./${view}.stl?v=${version}`, { cache: 'no-cache' });
    if (!response.ok) throw new Error('HTTP ' + response.status);
    const buffer = await response.arrayBuffer();
    if (id !== request) return;
    faces = readStl(buffer);
    zoom = 1;
    scheduleDraw();
    buttons.forEach(button => button.setAttribute('aria-pressed', button.dataset.view === view));
    status.textContent = '拖动旋转 · 滚轮或双指缩放';
  } catch {
    if (id === request) status.textContent = '模型加载失败。请刷新网页重试。';
  }
}

new ResizeObserver(scheduleDraw).observe(viewport);
buttons.forEach(button => button.addEventListener('click', () => load(button.dataset.view)));
models.forEach(button => button.addEventListener('click', () => selectModel(button)));
selectModel(models[0]);
