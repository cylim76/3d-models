"""Create dimensioned companions from already rendered CAD previews and meshes."""

import argparse
from hashlib import sha256
import json
import math
import os
from pathlib import Path
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory

from PIL import Image

import dimension_drawing
from registry import ROOT, catalogue, find, inside, read
from render import fingerprint, valid_artifact

CACHE = ROOT / "website/output/cache"
SITE = ROOT / "website/output/pages"
FONT_PATHS = (
    "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
    "C:/Windows/Fonts/msyh.ttc",
    "/System/Library/Fonts/PingFang.ttc",
)


def dimension_views(info):
    views = info["views"]
    if not views:
        return []
    main = next((view["id"] for view in views if view["id"] == "assembled"), views[0]["id"])
    extras = info.get("dimension_views", [])
    by_id = {view["id"]: view for view in views}
    print_parts = [name for name in (*info.get("print_3mf_parts", []), *info.get("print_views", []))
                   if name not in {"assembled", "assembly", "exploded", "layout"}]
    ids = dict.fromkeys([main, *print_parts, *extras])
    return [(by_id[view_id], bool(info.get("dimension_source")) or view_id in extras) for view_id in ids]


def mesh_bounds(mesh):
    with mesh.open("rb") as stream:
        stream.read(84)
        low, high = [math.inf] * 3, [-math.inf] * 3
        for triangle in struct.iter_unpack("<12fH", stream.read()):
            for index in (3, 6, 9):
                for axis, value in enumerate(triangle[index:index + 3]):
                    low[axis] = min(low[axis], value)
                    high[axis] = max(high[axis], value)
    return low, high


def empty_features():
    return {"summary": [], "profile": None, "lines": [], "ellipses": [], "capsules": [], "note": None}


def measure_features(folder, view, openscad, directory, annotation_source=None):
    source = inside(folder, annotation_source or view["source"])
    with TemporaryDirectory(dir=directory) as temp:
        output = Path(temp) / "dimensions.echo"
        args = [openscad, "-D", "$preview_dimensions=true", "-o", str(output)]
        for name, value in view.get("defines", {}).items():
            args.extend(["-D", f"{name}={json.dumps(value)}"])
        if "parameters" in view:
            p = view["parameters"]
            args.extend(["-p", str(inside(folder, p["file"])), "-P", p["set"]])
        result = subprocess.run([*args, str(source)], cwd=source.parent, check=True,
                                capture_output=True, text=True, encoding="utf-8")
        log = output.read_text(encoding="utf-8")
    if any("ERROR:" in text for text in (log, result.stderr)):
        raise ValueError(f"OpenSCAD 尺寸读取失败 {view['id']}\n{log}\n{result.stderr}")
    features = empty_features()
    for line in log.splitlines():
        if not line.startswith('ECHO: ["preview-'):
            continue
        tag, *values = json.loads(line.removeprefix("ECHO: "))
        if tag == "preview-mm":
            label, value = values
            numbers = value if isinstance(value, list) else [value]
            if not isinstance(label, str) or not numbers or any(
                type(v) not in (int, float) or not math.isfinite(v) for v in numbers
            ):
                raise ValueError(f"无效的预览尺寸 {line}")
            features["summary"].append([label, " × ".join(f"{v:g}" for v in numbers)])
        elif tag == "preview-line":
            projection, label, p, q, side, lane = values
            if (projection not in {"top", "front", "side", "profile"}
                    or side not in {"left", "right", "above", "below"}
                    or not isinstance(lane, int) or lane < 0):
                raise ValueError(f"无效的尺寸线 {line}")
            features["lines"].append(values)
        elif tag == "preview-profile":
            features["profile"] = values
        elif tag == "preview-ellipse":
            features["ellipses"].append(values)
        elif tag == "preview-capsule":
            features["capsules"].append(values)
        elif tag == "preview-note":
            features["note"], = values
    return features


def select_font():
    for path in (os.environ.get("CAD_DIMENSION_FONT"), *FONT_PATHS):
        if path and Path(path).is_file():
            return path
    raise OSError("尺寸图需要中文字体。请安装 Noto Sans CJK 或设置 CAD_DIMENSION_FONT。")


def valid_dimensions(path):
    try:
        with Image.open(path) as image:
            correct_size = image.size == dimension_drawing.SIZE
            image.verify()
            return correct_size
    except (OSError, SyntaxError):
        return False


def companion_path(folder, view):
    name = Path(view["image"]).stem
    return inside(folder, f"drawings/{name}-dimensions.png")


def changed_paths(base):
    changed = subprocess.run(["git", "diff", "--name-only", "--no-renames", "-z", base, "HEAD"],
                             cwd=ROOT, check=True, capture_output=True)
    return [(ROOT / os.fsdecode(path)) for path in changed.stdout.split(b"\0") if path]


def build_dimensions(folder, info, openscad, version):
    images = []
    font = select_font()
    style = sha256(Path(__file__).read_bytes() + Path(dimension_drawing.__file__).read_bytes())
    annotation_source = info.get("dimension_source")
    if annotation_source:
        style.update(inside(folder, annotation_source).read_bytes())
    for view, extra in dimension_views(info):
        raw = CACHE / fingerprint(folder, view, version)
        image, mesh = raw / "preview.png", raw / "mesh.stl"
        if not all(map(valid_artifact, (image, mesh))):
            raise FileNotFoundError(f"{info['id']}/{view['id']} 缺少当前 CAD 缓存，请先运行 tools/render.py。")
        title = f"{info['id']} V{info['version']} · {view['title']}"
        signature = sha256(f"{style.hexdigest()}\n{title}\n{font}\n{extra}".encode()).hexdigest()
        saved = raw / f"dimensions-{signature}.png"
        summary_file = saved.with_suffix(".json")
        if not valid_dimensions(saved) or not summary_file.is_file():
            with TemporaryDirectory(dir=raw) as temp:
                scratch = Path(temp)
                features = (measure_features(folder, view, openscad, scratch, annotation_source)
                            if extra else empty_features())
                low, high = mesh_bounds(mesh)
                summary = [[axis + " 外廓", f"{round(b-a, 2):g}"]
                           for axis, a, b in zip("XYZ", low, high)] + features["summary"]
                working = scratch / "dimensions.png"
                dimension_drawing.compose(mesh, image, (low, high), features, title, font,
                                          openscad, scratch, working)
                record = scratch / "measurements.json"
                record.write_text(json.dumps(summary, ensure_ascii=False), encoding="utf-8")
                working.replace(saved)
                record.replace(summary_file)
            print(f"DIMENSIONS {info['id']}/{view['id']}")
        target = companion_path(folder, view)
        if not target.is_file() or target.read_bytes() != saved.read_bytes():
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(saved, target)
        images.append((view["id"], target, read(summary_file)))
    return images


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--design")
    mode.add_argument("--site", action="store_true")
    parser.add_argument("--openscad", default="openscad")
    parser.add_argument("--changed-since", help="Publish companions for changed designs and existing companions")
    args = parser.parse_args()
    if args.changed_since and not args.site:
        parser.error("--changed-since 仅用于 --site")
    version = subprocess.run([args.openscad, "--version"], capture_output=True,
                             text=True, check=True)
    combined = version.stdout + version.stderr
    if args.design:
        _, folder, info = find(args.design)
        build_dimensions(folder, info, args.openscad, combined)
        return
    manifest = SITE / "catalogue.json"
    data = read(manifest)
    changed = changed_paths(args.changed_since) if args.changed_since else None
    for _, _, folder, info in catalogue():
        if (changed is not None and not any(path.is_relative_to(folder) for path in changed)
                and not any(companion_path(folder, view).is_file() for view, _ in dimension_views(info))):
            continue
        entry = next(item for item in data["designs"] if item["id"] == info["id"])
        views = {view["id"]: view for view in entry["views"]}
        for view_id, file, summary in build_dimensions(folder, info, args.openscad, combined):
            target = SITE / "views" / info["id"] / file.name
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(file, target)
            views[view_id]["dimensions_image"] = target.relative_to(SITE).as_posix()
            views[view_id]["preview_measurements"] = summary
    output = manifest.with_suffix(".tmp")
    output.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    output.replace(manifest)


if __name__ == "__main__":
    main()
