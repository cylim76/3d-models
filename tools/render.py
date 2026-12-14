"""Render actual OpenSCAD previews and optionally generate the shared site."""
import argparse
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys
from registry import ROOT, catalogue, inside
from validate import validate

def command(design, view, output, executable):
    src = inside(design, view["source"])
    args = [executable]
    if (sys.platform.startswith("linux") and not os.environ.get("DISPLAY")
            and shutil.which("xvfb-run") and shutil.which("xauth")):
        args = ["xvfb-run", "-a", *args]
    for key, value in view.get("defines", {}).items():
        args += ["-D", key + "=" + json.dumps(value)]
    if "parameters" in view:
        args += ["-p", str(inside(design, view["parameters"]["file"])), "-P", view["parameters"]["set"]]
    output.parent.mkdir(parents=True, exist_ok=True)
    tmp = output.with_name(output.stem + ".tmp" + output.suffix)
    tmp.unlink(missing_ok=True)
    if output.suffix == ".png":
        camera = view.get("camera", "0,0,0,55,0,25,200")
        args += ["--render", "--imgsize=1200,900", "--viewall", "--autocenter",
                 "--projection=ortho", "--colorscheme=Tomorrow", "--camera=" + camera]
    elif output.suffix == ".stl":
        args += ["--export-format", "binstl"]
    else:
        raise ValueError(output)
    try:
        result = subprocess.run(args + ["-o", str(tmp), str(src)], cwd=src.parent,
                                capture_output=True, text=True, encoding="utf-8", errors="replace")
        print(result.stdout + result.stderr)
        if result.returncode or "ERROR:" in result.stderr or not tmp.is_file():
            raise RuntimeError(f"Render failed: {src} {view['id']}")
        if output.suffix == ".stl":
            with tmp.open("rb") as stream:
                header = stream.read(84)
            if len(header) != 84:
                raise ValueError(f"Invalid STL: {tmp}")
            count = struct.unpack_from("<I", header, 80)[0]
            if not count or tmp.stat().st_size != 84 + 50 * count:
                raise ValueError(f"Empty/invalid STL: {tmp}")
        else:
            with tmp.open("rb") as stream:
                header = stream.read(24)
            if header[:8] != b"\x89PNG\r\n\x1a\n" or struct.unpack(">II", header[16:24]) != (1200,900):
                raise ValueError(f"Invalid PNG: {tmp}")
        tmp.replace(output)
    finally:
        tmp.unlink(missing_ok=True)

def fingerprint(design, view, version, *, renderer_source=None):
    h = hashlib.sha256()
    h.update(version.encode("utf-8"))
    h.update(json.dumps({k:v for k,v in view.items() if k != "title"}, sort_keys=True).encode("utf-8"))
    if renderer_source is None:
        renderer_source = (ROOT / "tools" / "render.py").read_bytes()
    h.update(renderer_source)
    for folder in (design, design.parent / "common", design.parent / "references", ROOT / "libraries"):
        if not folder.is_dir():
            continue
        for file in sorted(folder.rglob("*")):
            rel = file.relative_to(folder)
            if not file.is_file() or any(p in {"output","preview","drawings","print","tests","__pycache__",".git"} for p in rel.parts):
                continue
            if file.name in {"design.json","README.md","CHANGELOG.md",".gitkeep"}:
                continue
            name = file.relative_to(ROOT).as_posix().encode("utf-8")
            data = file.read_bytes()
            h.update(len(name).to_bytes(8,"big") + name)
            h.update(len(data).to_bytes(8,"big") + data)
    return h.hexdigest()

def valid_artifact(path):
    try:
        with path.open("rb") as stream:
            header = stream.read(84 if path.suffix == ".stl" else 24)
        if path.suffix == ".stl":
            return len(header) == 84 and (n := struct.unpack_from("<I",header,80)[0]) > 0 and path.stat().st_size == 84+50*n
        return len(header) == 24 and header[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II",header[16:24]) == (1200,900)
    except (OSError, ValueError, struct.error):
        return False

def cached_view(design, view, png, stl, executable, version, force):
    key = fingerprint(design, view, version)
    cached = ROOT / "website" / "output" / "cache" / key
    cached.mkdir(parents=True, exist_ok=True)
    cp, cs = cached / "preview.png", cached / "mesh.stl"
    if force or not (valid_artifact(cp) and valid_artifact(cs)):
        print(f"BUILD {design.name}/{view['id']}", flush=True)
        command(design, view, cp, executable)
        command(design, view, cs, executable)
    else:
        print(f"CACHE HIT {design.name}/{view['id']}", flush=True)
    for src,dst in ((cp,png),(cs,stl)):
        dst.parent.mkdir(parents=True,exist_ok=True)
        if not dst.exists() or src.read_bytes() != dst.read_bytes():
            shutil.copy2(src,dst)
    return key

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--design", help="Render just one ID, e.g. 001-A")
    ap.add_argument("--site", action="store_true")
    ap.add_argument("--openscad", default="openscad")
    ap.add_argument("--force", action="store_true", help="Force rendering of selected views")
    args = ap.parse_args()
    if args.design and args.site:
        ap.error("--site builds all designs; omit --design")
    validate()
    all_designs = list(catalogue())
    chosen = [item for item in all_designs if not args.design or item[3]["id"] == args.design.upper()]
    if not chosen:
        ap.error("Unknown design")
    site = ROOT / "website" / "output" / "pages"
    if args.site:
        if site.exists():
            shutil.rmtree(site)
        site.mkdir(parents=True)
        for name in ("index.html", "viewer.js"):
            shutil.copy2(ROOT / "website" / name, site / name)
    manifest = []
    used_keys = set()
    tool = subprocess.run([args.openscad, "--version"], capture_output=True, text=True, check=True)
    tool_version = tool.stdout + tool.stderr
    for model, _, design, info in chosen:
        item = {k: info[k] for k in ("id","title","version","status","description","derived_from")}
        item["model_title"] = model["title"]
        item["views"] = []
        item["print_files"] = []
        keep_print = set()
        print_ids = set(info.get("print_views", []))
        for view in info["views"]:
            if inside(design, view["source"]).suffix.lower() != ".scad":
                raise ValueError("FreeCAD rendering requires a separate configured renderer")
            png = inside(design, view["image"])
            folder = site / "views" / info["id"] if args.site else design / "output"
            stl = folder / ((view["id"] if args.site else f"M{info['id']}-V{info['version']}-{view['id']}") + ".stl")
            used_keys.add(cached_view(design, view, png, stl, args.openscad, tool_version, args.force or not args.site))
            if view["id"] in print_ids:
                name = f"M{info['id']}-V{info['version']}-{view['id']}.stl"
                target = design / "print" / name
                target.parent.mkdir(parents=True, exist_ok=True)
                if not target.exists() or target.read_bytes() != stl.read_bytes():
                    shutil.copy2(stl, target)
                keep_print.add(name)
                if args.site:
                    item["print_files"].append({"id":view["id"],"title":view["title"],
                        "filename":name,"url":stl.relative_to(site).as_posix(),
                        "repository_path":target.relative_to(ROOT).as_posix()})
            if args.site:
                thumb = folder / png.name
                shutil.copy2(png, thumb)
                item["views"].append({"id":view["id"],"title":view["title"],
                    "image":thumb.relative_to(site).as_posix(),"stl":stl.relative_to(site).as_posix(),
                    "source":inside(design,view["source"]).relative_to(ROOT).as_posix()})
        print_dir = design / "print"
        if print_dir.is_dir():
            for old in print_dir.glob(f"M{info['id']}-V*.stl"):
                if old.name not in keep_print:
                    old.unlink()
        manifest.append(item)
    if args.site:
        cache = ROOT / "website" / "output" / "cache"
        if cache.exists():
            for entry in cache.iterdir():
                if entry.is_dir() and entry.name not in used_keys:
                    shutil.rmtree(entry)
        version = os.environ.get("GITHUB_SHA", "main")
        (site / "catalogue.json").write_text(json.dumps({"revision":version,"designs":manifest},ensure_ascii=False,indent=2),encoding="utf-8")
        (site / "revision.txt").write_text(version+"\n",encoding="utf-8")
    print(f"Processed {len(chosen)} registered designs; see BUILD/CACHE HIT for actual rendering.")

if __name__ == "__main__":
    main()
