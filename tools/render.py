"""Render actual OpenSCAD previews and optionally generate the shared site."""
import argparse
import json
import os
import shutil
import struct
import subprocess
from registry import ROOT, catalogue, inside
from validate import validate

def command(design, view, output, executable):
    src = inside(design, view["source"])
    args = [executable]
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
        result = subprocess.run(args + ["-o", str(tmp), str(src)], cwd=src.parent, capture_output=True, text=True)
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

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--design", help="Render just one ID, e.g. 001-A")
    ap.add_argument("--site", action="store_true")
    ap.add_argument("--openscad", default="openscad")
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
    for model, _, design, info in chosen:
        item = {k: info[k] for k in ("id","title","version","status","description","derived_from")}
        item["model_title"] = model["title"]
        item["views"] = []
        for view in info["views"]:
            if inside(design, view["source"]).suffix.lower() != ".scad":
                raise ValueError("FreeCAD rendering requires a separate configured renderer")
            png = inside(design, view["image"])
            command(design, view, png, args.openscad)
            if args.site:
                folder = site / "views" / info["id"]
                stl = folder / (view["id"] + ".stl")
                command(design, view, stl, args.openscad)
                thumb = folder / png.name
                shutil.copy2(png, thumb)
                item["views"].append({"id":view["id"],"title":view["title"],
                    "image":thumb.relative_to(site).as_posix(),"stl":stl.relative_to(site).as_posix(),
                    "source":inside(design,view["source"]).relative_to(ROOT).as_posix()})
        manifest.append(item)
    if args.site:
        version = os.environ.get("GITHUB_SHA", "main")
        (site / "catalogue.json").write_text(json.dumps({"revision":version,"designs":manifest},ensure_ascii=False,indent=2),encoding="utf-8")
        (site / "revision.txt").write_text(version+"\n",encoding="utf-8")
    print(f"Rendered {len(chosen)} registered designs; no images fabricated for planned designs.")

if __name__ == "__main__":
    main()
