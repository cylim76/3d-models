"""Compress viewer assets and store preview-only face colors in binary STL tags."""

from concurrent.futures import ThreadPoolExecutor
from gzip import compress
from hashlib import sha256
from itertools import product
from math import floor
import json
from pathlib import Path
from struct import Struct, pack, pack_into, unpack_from
from tempfile import TemporaryDirectory

from registry import ROOT

BODY_COLOR = "#3e999f"
CUT_COLOR = "#eab700"
FACET = Struct("<12fH")
HEADER = b"OpenSCAD gallery preview with face colors".ljust(80, b" ")
SCALE = (1000, 1000, 1000, 100)
TOLERANCE = (.0003, .0003, .0003, .012)


def count_faces(data):
    count = unpack_from("<I", data, 80)[0]
    if len(data) != 84 + 50 * count or not count:
        raise ValueError("Invalid preview mesh")
    return count


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def cutters(nodes, transforms=()):
    """Collect cutters from solid operations, retaining their world transforms."""
    for node in nodes:
        name = node.statement.split("(", 1)[0]
        if name == "multmatrix":
            yield from cutters(node.children, (*transforms, node.statement))
        elif name in {"color", "union", "group", "intersection", "render"}:
            yield from cutters(node.children, transforms)
        elif name == "difference" and node.children:
            for child in node.children[1:]:
                yield "\n".join(transforms) + "\n" + child.csg() + "}\n" * len(transforms)
            yield from cutters(node.children[:1], transforms)


def index_cutters(data):
    index = {}
    for facet in FACET.iter_unpack(memoryview(data)[84:]):
        normal = tuple(-x for x in facet[:3])
        a, b, c = facet[3:6], facet[6:9], facet[9:12]
        u, v = sub(b, a), sub(c, a)
        uu, uv, vv = dot(u, u), dot(u, v), dot(v, v)
        determinant = uu * vv - uv * uv
        if determinant <= 1e-14:
            continue
        plane = (*normal, dot(a, normal))
        key = tuple(floor(value * factor + .5) for value, factor in zip(plane, SCALE))
        index.setdefault(key, []).append((a, u, v, normal, uu, uv, vv, determinant))
    return index


def cut_face(facet, index):
    normal = facet[:3]
    center = tuple((facet[i] + facet[i + 3] + facet[i + 6]) / 3 for i in range(3, 6))
    plane = (*normal, dot(center, normal))
    candidates = (
        range(floor((value - limit) * factor + .5), floor((value + limit) * factor + .5) + 1)
        for value, limit, factor in zip(plane, TOLERANCE, SCALE)
    )
    for key in product(*candidates):
        for a, u, v, n, uu, uv, vv, determinant in index.get(key, ()):
            delta = sub(center, a)
            if abs(dot(delta, n)) > .003 or dot(n, normal) < .9999:
                continue
            uw, vw = dot(u, delta), dot(v, delta)
            x = (uw * vv - vw * uv) / determinant
            y = (vw * uu - uw * uv) / determinant
            if min(x, y, 1 - x - y) >= -.0001:
                return True
    return False


def structural_mesh(data, geometry, cache, parse_csg, run_openscad):
    """Mark surfaces exposed by CSG subtraction without changing geometry."""
    negative = "".join(cutters(parse_csg(geometry)))
    if not negative:
        return None
    digest = sha256(b"structural-2\n" + pack("<H", 1) + data + negative.encode()).hexdigest()
    cached = cache / (digest + ".stl")
    if cached.exists():
        return cached.read_bytes()
    with TemporaryDirectory(dir=cache) as directory:
        work = Path(directory)
        source = work / "cutters.csg"
        source.write_text("union() {\n" + negative + "\n}", encoding="utf-8")
        output = work / "cutters.stl"
        run_openscad(["--export-format", "binstl", "-o", str(output), str(source)], work)
        index = index_cutters(output.read_bytes())
        tagged = bytearray(data)
        marked = 0
        for i, facet in enumerate(FACET.iter_unpack(memoryview(data)[84:])):
            if cut_face(facet, index):
                pack_into("<H", tagged, 84 + 50 * i + 48, 1)
                marked += 1
        if marked:
            result = work / "tagged.stl"
            result.write_bytes(tagged)
            result.replace(cached)
            return tagged
        return None


def combine_parts(site, parts, groups, mark_cuts):
    palette = []
    payload = bytearray(HEADER + b"\0" * 4)
    total = 0
    for i, part in enumerate(parts):
        # The first CAD component is the main part; keep distinct secondary materials.
        color = BODY_COLOR if i == 0 else (part.get("color") or "#d6c7ad")
        if color not in palette:
            palette.append(color)
        tag = palette.index(color)
        data = (site / part["stl"]).read_bytes()
        count = count_faces(data)
        cut_mesh = mark_cuts(data, groups.get(part.get("color"), ""))
        if cut_mesh and CUT_COLOR not in palette:
            palette.append(CUT_COLOR)
        cut_tag = palette.index(CUT_COLOR) if cut_mesh else tag
        start = len(payload)
        payload.extend(memoryview(data)[84:])
        for i in range(count):
            cut = cut_mesh and unpack_from("<H", cut_mesh, 84 + 50 * i + 48)[0] == 1
            pack_into("<H", payload, start + 50 * i + 48, cut_tag if cut else tag)
        total += count
    pack_into("<I", payload, 80, total)
    return payload, palette


def main(geometry_by_view, parse_csg, run_openscad, failures=None):
    failures = set() if failures is None else failures
    output = ROOT / "website" / "output"
    site = output / "pages"
    manifest = site / "catalogue.json"
    data = json.loads(manifest.read_text(encoding="utf-8"))
    cache = output / "color-cache" / "structure"
    cache.mkdir(parents=True, exist_ok=True)
    asset_dir = site / "materials"
    asset_dir.mkdir(exist_ok=True)

    def color_asset(tagged, palette):
        key = sha256(tagged).hexdigest()
        file = asset_dir / f"preview-{key}.stl"
        file.write_bytes(tagged)
        return {"stl": file.relative_to(site).as_posix(), "palette": palette}

    def pack_view(item):
        design_id, view = item
        mesh = (site / view["stl"]).read_bytes()
        count_faces(mesh)
        view.pop("preview", None)
        view.pop("gzip", None)
        chosen = view
        view["color"] = BODY_COLOR
        palette = [BODY_COLOR]
        groups = geometry_by_view.get((design_id, view["id"]), {})

        def mark_cuts(raw, geometry):
            try:
                return structural_mesh(raw, geometry, cache, parse_csg, run_openscad)
            except (OSError, RuntimeError, ValueError) as error:
                failures.add(design_id)
                print(f"Structure colors unavailable for {design_id}/{view['id']}: {error}")
                return None

        if view.get("parts"):
            mesh, palette = combine_parts(site, view["parts"], groups, mark_cuts)
        else:
            tagged = mark_cuts(mesh, "".join(groups.values()))
            if tagged:
                mesh = tagged
                palette.append(CUT_COLOR)
        if len(palette) > 1:
            chosen = view["preview"] = color_asset(mesh, palette)
        if len(mesh) > 8192:
            compressed = compress(mesh, compresslevel=6, mtime=0)
            if len(compressed) < len(mesh) * .95:
                name = chosen["stl"] + ".gz"
                (site / name).write_bytes(compressed)
                chosen["gzip"] = name
                print(f"{design_id}/{view['id']}: {len(mesh)} -> {len(compressed)} preview bytes")

    with ThreadPoolExecutor(max_workers=3) as pool:
        list(pool.map(pack_view, [(model["id"], view) for model in data["designs"] for view in model["views"]]))
    manifest.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    from color_preview import main as export_colors, parse_csg, run_openscad

    main(export_colors(), parse_csg, run_openscad)
