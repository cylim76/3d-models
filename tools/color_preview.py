"""Attach OpenSCAD display colors to the website's 3D previews."""

from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory

from registry import ROOT, catalogue, inside
from render import valid_artifact

TEXT_LITERAL = re.compile(r'^(text\(text = )(".*")(, size = .+)$')


@dataclass
class Node:
    statement: str
    children: list = field(default_factory=list)

    def csg(self):
        if self.statement.endswith("{"):
            return self.statement + "\n" + "".join(child.csg() for child in self.children) + "}\n"
        return self.statement + "\n"


def parse_csg(text):
    """Read the block structure written by OpenSCAD's expanded CSG exporter."""
    root = Node("")
    stack = [root]
    for row in text.splitlines():
        statement = row.strip()
        if not statement:
            continue
        match = TEXT_LITERAL.fullmatch(statement)
        if match:
            prefix, literal, suffix = match.groups()
            try:
                json.loads(literal)
            except json.JSONDecodeError:
                # Older OpenSCAD emits a raw backslash for the keyboard legend.
                statement = prefix + json.dumps(literal[1:-1], ensure_ascii=False) + suffix
        if statement == "}":
            if len(stack) == 1:
                raise ValueError("Unexpected CSG block closing")
            stack.pop()
            continue
        node = Node(statement)
        stack[-1].children.append(node)
        if statement.endswith("{"):
            stack.append(node)
    if len(stack) != 1:
        raise ValueError("Unclosed CSG block")
    return root.children


def partition(nodes, color=None, transforms=()):
    for node in nodes:
        name = node.statement.split("(", 1)[0]
        if name.startswith("%"):
            continue
        if name.startswith(("!", "#", "*")):
            raise ValueError("CSG preview modifiers require the combined mesh")
        if name in {"group", "union"}:
            yield from partition(node.children, color, transforms)
        elif name == "multmatrix":
            yield from partition(node.children, color, (*transforms, node.statement))
        elif name == "color":
            channels = json.loads(node.statement[node.statement.index("["):node.statement.rindex("]") + 1])
            rgb = "#" + "".join(f"{round(255 * min(1, max(0, value))):02x}" for value in channels[:3])
            yield from partition(node.children, rgb, transforms)
        else:
            # Keep a boolean operation and all its operands in the same mesh.
            yield color, "\n".join(transforms) + "\n" + node.csg() + "}\n" * len(transforms)


def run_openscad(args, cwd):
    result = subprocess.run(["openscad", *args], cwd=cwd, capture_output=True, text=True)
    if result.returncode or "ERROR:" in result.stderr:
        raise RuntimeError(result.stderr.strip() or "OpenSCAD failed")


def expanded_csg(design, view, work):
    source = inside(design, view["source"])
    expanded = work / "expanded.csg"
    args = []
    for key, value in view.get("defines", {}).items():
        args += ["-D", f"{key}={json.dumps(value)}"]
    if "parameters" in view:
        preset = view["parameters"]
        args += ["-p", str(inside(design, preset["file"])), "-P", preset["set"]]
    run_openscad([*args, "-o", str(expanded), str(source)], source.parent)
    return parse_csg(expanded.read_text(encoding="utf-8"))


def colored_groups(design, view, work):
    groups = {}
    for color, geometry in partition(expanded_csg(design, view, work)):
        groups.setdefault(color, []).append(geometry)
    return {color: "".join(geometry) for color, geometry in groups.items()}


def mesh_key(geometry, version):
    return hashlib.sha256((version + "\n" + geometry).encode()).hexdigest()


def export_mesh(key, geometry, cache):
    target = cache / (key + ".stl")
    if not valid_artifact(target):
        with TemporaryDirectory(dir=cache) as directory:
            source = Path(directory) / "part.csg"
            mesh = source.with_suffix(".stl")
            source.write_text(geometry, encoding="utf-8")
            run_openscad(["--export-format", "binstl", "-o", str(mesh), str(source)], source.parent)
            if not valid_artifact(mesh):
                raise ValueError("Empty or invalid color mesh")
            mesh.replace(target)
    return target


def main(failures=None):
    failures = set() if failures is None else failures
    output = ROOT / "website" / "output"
    site = output / "pages"
    catalogue_path = site / "catalogue.json"
    data = json.loads(catalogue_path.read_text(encoding="utf-8"))
    cache = output / "color-cache"
    cache.mkdir(parents=True, exist_ok=True)
    mesh_dir = site / "materials"
    mesh_dir.mkdir(exist_ok=True)
    source_views = {
        (info["id"], view["id"]): (design, view)
        for _, _, design, info in catalogue() for view in info["views"]
    }
    tool = subprocess.run(["openscad", "--version"], capture_output=True, text=True, check=True)
    version = tool.stdout + tool.stderr
    jobs = {}
    grouped = {}
    geometry_by_view = {}
    with TemporaryDirectory() as directory:
        for model in data["designs"]:
            for published in model["views"]:
                published.pop("color", None)
                published.pop("parts", None)
                design, view = source_views[model["id"], published["id"]]
                if "camera" in view:
                    _, _, _, x, _, z, _ = map(float, view["camera"].split(","))
                    published["camera"] = [x, z]
                identity = (design, view["source"], json.dumps(view.get("defines"), sort_keys=True),
                            json.dumps(view.get("parameters"), sort_keys=True))
                try:
                    if identity not in grouped:
                        grouped[identity] = colored_groups(design, view, Path(directory))
                    groups = grouped[identity]
                except (OSError, ValueError, RuntimeError) as error:
                    failures.add(model["id"])
                    print(f"Color preview unavailable for {model['id']}/{view['id']}: {error}")
                    continue
                geometry_by_view[model["id"], view["id"]] = groups
                if len(groups) == 1:
                    color = next(iter(groups))
                    if color:
                        published["color"] = color
                elif groups:
                    parts = []
                    for color, geometry in groups.items():
                        key = mesh_key(geometry, version)
                        jobs.setdefault(key, geometry)
                        parts.append({"stl": f"materials/{key}.stl", "color": color})
                    published["parts"] = parts
    workers = min(4, os.cpu_count() or 1)
    with ThreadPoolExecutor(max_workers=workers) as pool:
        pending = {key: pool.submit(export_mesh, key, geometry, cache) for key, geometry in jobs.items()}
        failed = set()
        for key, future in pending.items():
            try:
                mesh = future.result()
                shutil.copy2(mesh, mesh_dir / mesh.name)
            except (OSError, ValueError, RuntimeError) as error:
                print(f"Color mesh {key[:8]} unavailable: {error}")
                failed.add(f"materials/{key}.stl")
    for model in data["designs"]:
        for view in model["views"]:
            if any(part["stl"] in failed for part in view.get("parts", [])):
                failures.add(model["id"])
                view.pop("parts")
    for mesh in cache.glob("*.stl"):
        if mesh.stem not in jobs:
            mesh.unlink()
    catalogue_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Exported {len(jobs) - len(failed)} color meshes for the gallery.")
    return geometry_by_view


if __name__ == "__main__":
    from pack_previews import main as pack_previews

    pack_previews(main(), parse_csg, run_openscad)
