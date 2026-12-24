"""Per-design Actions cache. Only validated, current outputs enter the next snapshot."""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
from types import SimpleNamespace

from registry import ROOT, catalogue, inside, read
from print_state import digest, fingerprint, relative, write_json
import print_job
import render

OUTPUT = ROOT / "website/output"
SITE = OUTPUT / "pages"
STAGE = OUTPUT / "model-cache"
PLAN = OUTPUT / "model-cache-plan.json"
PREFIX = "design-v1-Linux-"
DESIGN = r"[0-9]{3,}-[A-Z]+"
HASH = r"[0-9a-f]{64}"
KEY = re.compile(rf"{PREFIX}(views|colors|print)-({DESIGN})-({HASH})-([0-9]+)-([0-9]+)")
COLOR_FIELDS = ("color", "parts", "camera", "preview", "gzip")


def tools_hash(*names):
    return fingerprint({name: digest(ROOT / name) for name in names})


def print_tasks(folder, info):
    """Use exactly the same material expansion and dependency snapshot as check."""
    args = SimpleNamespace(plan=None, select=[])
    engine = {"version": print_job.normalized_version(print_job.pin()["bambu_version"])}
    tasks = {}
    for plan in print_job.plans(folder, info, args):
        plan = print_job.task_plan(folder, plan)
        for opts in print_job.job_variants(info, folder, plan, print_job.overrides_for(args)):
            task = print_job.task_id(relative(plan) if plan else None, opts)
            tasks[task] = fingerprint(print_job.snapshot(info, folder, plan, opts, engine)[-1])
    return tasks


def plan(scope, design="", version=None):
    if scope == "preview" and version is None:
        tool = subprocess.run(["openscad", "--version"], check=True, capture_output=True, text=True)
        version = tool.stdout + tool.stderr
    entries = []
    renderer = tools_hash("scripts/setup-cad-renderer.sh")
    for _, _, folder, info in catalogue():
        ident = info["id"]
        if not re.fullmatch(DESIGN, ident):
            raise ValueError(f"Invalid design ID: {ident}")
        if design and ident != design.upper():
            continue

        def add(kind, inputs, **fields):
            signature = fingerprint([ident, renderer, inputs])
            entries.append(dict(kind=kind, design=ident, folder=relative(folder),
                                path=relative(STAGE / kind / ident),
                                prefix=f"{PREFIX}{kind}-{ident}-", signature=signature,
                                renderer=renderer, **fields))

        if scope == "print":
            tasks = print_tasks(folder, info)
            if tasks:
                add("print", tasks, tasks=tasks)
            continue
        keys = {v["id"]: render.fingerprint(folder, v, version) for v in info["views"]}
        # Dimensions and packaging can change without requiring new CAD meshes.
        drawing = {k: info.get(k) for k in ("version", "dimension_views", "dimension_source",
                                             "print_views", "print_3mf_parts")}
        if info.get("dimension_source"):
            drawing["annotation"] = digest(inside(folder, info["dimension_source"]))
        drawing["titles"] = [v["title"] for v in info["views"]]
        add("views", [keys, drawing, tools_hash("tools/preview_dimensions.py",
            "tools/dimension_drawing.py", "tools/package_3mf.py")], views=keys)
        add("colors", [keys, tools_hash("tools/color_preview.py", "tools/pack_previews.py")],
            views=keys)
    return entries


def file_hashes(folder):
    files = {}
    for path in sorted(folder.rglob("*")):
        if path.is_symlink():
            raise ValueError("Symlink in cache")
        if path.is_file():
            files[path.relative_to(folder).as_posix()] = digest(path)
    return files


def hydrate(entries):
    """Ignore corrupt downloads. Fallbacks are still checked by the render/print engines."""
    for e in entries:
        e["hit"] = False
        if e["kind"] == "views":
            (OUTPUT / "packages" / (e["design"] + ".3mf")).unlink(missing_ok=True)
        directory = ROOT / e["path"]
        payload = directory / "files"
        try:
            if not e.get("matched"):
                continue
            key = KEY.fullmatch(e["matched"])
            if not key or not key[0].startswith(e["prefix"]):
                raise ValueError("unexpected cache key")
            meta = read(directory / "manifest.json")
            if (meta["signature"] != key[3] or meta["renderer"] != e["renderer"]
                    or not meta["files"] or meta["files"] != file_hashes(payload)):
                raise ValueError("manifest mismatch")
            exact = key[3] == e["signature"]
            folder = ROOT / e["folder"]
            if e["kind"] == "print":
                shutil.copytree(payload, folder / "output/print-toolkit", dirs_exist_ok=True)
            elif e["kind"] == "views":
                for h in e["views"].values():
                    if (payload / h).is_dir():
                        shutil.copytree(payload / h, OUTPUT / "cache" / h, dirs_exist_ok=True)
                if exact and (payload / "generic.3mf").is_file():
                    target = OUTPUT / "packages" / (e["design"] + ".3mf")
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(payload / "generic.3mf", target)
            elif not exact:
                continue
            e["hit"] = exact
        except (OSError, KeyError, ValueError, TypeError) as exc:
            print(f"Cache ignored for {e['design']} {e['kind']}: {exc}", file=sys.stderr)
    write_json(PLAN, entries)


def collect_print(e, payload):
    # Do not copy historical output directories, logs, pending or failed tasks.
    runs = list(print_job.history(ROOT / e["folder"]))
    for task, signature in e["tasks"].items():
        active = print_job.matching(runs, task)
        if print_job.current_status(active, signature)["status"] != "sliced_verified":
            return False
        run, record = active[0]
        if record["design"] != e["design"] or not record["inputs"]:
            return False
        for name in ["integration.json", *record["inputs"], *record["artifacts"]]:
            target = inside(payload / run.name, name)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(inside(run, name), target)
    return True


def collect_views(e, payload):
    info = read(ROOT / e["folder"] / "design.json")
    for h in e["views"].values():
        source = OUTPUT / "cache" / h
        if not all(render.valid_artifact(source / x) for x in ("mesh.stl", "preview.png")):
            return False
        shutil.copytree(source, payload / h, dirs_exist_ok=True)
    if info.get("print_3mf_parts"):
        name = f"M{info['id']}-V{info['version']}.3mf"
        shutil.copy2(ROOT / e["folder"] / "print" / name, payload / "generic.3mf")
    return True


def color_assets(fragment):
    """Only gallery assets, never arbitrary paths from catalogue metadata."""
    for view in fragment.values():
        for obj in [view, view.get("preview", {}), *view.get("parts", [])]:
            for field in ("stl", "gzip"):
                if field in obj:
                    yield obj[field]


def colors(entries):
    """Assemble one full gallery, running CSG and face coloring only on misses."""
    from color_preview import main as export, parse_csg, run_openscad
    from pack_previews import main as pack

    path = SITE / "catalogue.json"
    data = read(path)
    hits = {e["design"]: ROOT / e["path"] / "files" for e in entries
            if e["kind"] == "colors" and e["hit"]}
    models = {m["id"]: m for m in data["designs"]}
    for ident, source in hits.items():
        fragment = read(source / "views.json")
        for view in models[ident]["views"]:
            view.update(fragment[view["id"]])
        for name in set(color_assets(fragment)):
            dest = inside(SITE, name)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(inside(source, name), dest)
    missing = [m for i, m in models.items() if i not in hits]
    failures = set()
    if missing:
        write_json(path, dict(data, designs=missing))
        pack(export(failures), parse_csg, run_openscad, failures)
        models.update({m["id"]: m for m in read(path)["designs"]})
    write_json(path, dict(data, designs=list(models.values())))
    write_json(OUTPUT / "color-failures.json", sorted(failures))


def collect_colors(e, payload):
    if e["design"] in read(OUTPUT / "color-failures.json"):
        return False
    model = next(m for m in read(SITE / "catalogue.json")["designs"] if m["id"] == e["design"])
    fragment = {v["id"]: {k: v[k] for k in COLOR_FIELDS if k in v} for v in model["views"]}
    if fragment.keys() != e["views"].keys():
        return False
    write_json(payload / "views.json", fragment)
    for name in set(color_assets(fragment)):
        target = inside(payload, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        source = inside(SITE, name)
        if not source.stat().st_size or (name.endswith(".stl") and not render.valid_artifact(source)):
            return False
        shutil.copy2(source, target)
    return True


def stage(entries):
    ready = []
    for e in entries:
        if e["hit"]:
            continue
        directory = ROOT / e["path"]
        if directory.exists():
            shutil.rmtree(directory)
        payload = directory / "files"
        collect = {"print": collect_print, "views": collect_views, "colors": collect_colors}
        if collect[e["kind"]](e, payload):
            files = file_hashes(payload)
            if files:
                write_json(directory / "manifest.json", dict(signature=e["signature"],
                           renderer=e["renderer"], files=files))
                ready.append(e)
    return ready


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=["plan", "hydrate", "colors", "stage"])
    parser.add_argument("--scope", choices=["preview", "print"])
    args = parser.parse_args()
    if args.command == "plan":
        print(json.dumps(plan(args.scope, os.getenv("CACHE_DESIGN", ""))))
    elif args.command == "hydrate":
        hydrate(json.load(sys.stdin))
    elif args.command == "colors":
        colors(read(PLAN))
    else:
        print(json.dumps(stage(read(PLAN))))
