"""Build a Bambu Studio project from a registered design's independent STL objects.
No printer connection or MakerWorld upload is performed.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile
from zipfile import ZipFile
from registry import ROOT, find

def load_profiles(root, kind, name, stack=()):
    if name in stack:
        raise ValueError(f"Cyclic profile inheritance: {name}")
    path = root / kind / (name + ".json")
    if not path.is_file():
        paths = list(root.rglob(name + ".json"))
        if len(paths) != 1:
            raise FileNotFoundError(f"Cannot resolve {kind}/{name}: {paths}")
        path = paths[0]
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    merged = {}
    parent = data.get("inherits")
    if parent:
        merged.update(load_profiles(root, kind, parent, (*stack, name)))
    includes = data.get("include", [])
    if isinstance(includes, str):
        includes = [includes]
    meta = {"name","type","from","setting_id","instantiation","inherits","include","version"}
    for item in includes:
        merged.update({k:v for k,v in load_profiles(root,kind,item,(*stack,name)).items() if k not in meta})
    merged.update({k:v for k,v in data.items() if k not in {"inherits","include","instantiation"}})
    return merged

def validate_project(path):
    with ZipFile(path) as z:
        if z.testzip() is not None:
            raise ValueError("Corrupt project archive")
        names = z.namelist()
        for required in ("3D/3dmodel.model","Metadata/project_settings.config","Metadata/model_settings.config"):
            if required not in names:
                raise ValueError(f"Missing Bambu project entry: {required}")
        settings=json.loads(z.read("Metadata/project_settings.config"))
        if "P2S" not in str(settings.get("printer_model","")):
            raise ValueError("Project is not configured for P2S")
        filament=settings.get("filament_type",[])
        if "PETG" not in str(filament):
            raise ValueError(f"Incorrect filament: {filament}")
        if abs(float(settings["layer_height"])-0.16)>0.0001:
            raise ValueError("Unexpected layer height")
        from xml.etree import ElementTree as ET
        tree=ET.fromstring(z.read("3D/3dmodel.model"))
        build=tree.find("{*}build")
        if build is None or len(build.findall("{*}item")) != 2:
            raise ValueError("Expected two independent build items")
        if not any(n.startswith("Metadata/plate_") and n.endswith(".gcode") for n in names):
            raise ValueError("Sliced plate gcode missing")
        print("Verified project configuration, ZIP CRC, two build items and sliced plate.")

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--design",default="001-A")
    ap.add_argument("--studio",required=True,type=Path)
    ap.add_argument("--profiles",required=True,type=Path,help="Official BBL profiles folder")
    args=ap.parse_args()
    _, folder, info = find(args.design)
    parts=info.get("print_3mf_parts",[])
    if parts!=["base","lid"]:
        raise ValueError("This first recipe is for independent base and lid only")
    stem=f"M{info['id']}-V{info['version']}"
    print_dir=folder/"print"
    inputs=[print_dir/f"{stem}-{p}.stl" for p in parts]
    for p in inputs:
        if not p.is_file() or p.stat().st_size<84:
            raise FileNotFoundError(p)
    output=print_dir/f"{stem}-P2S-PETG.3mf"
    with tempfile.TemporaryDirectory(prefix="bambu-project-") as td:
        tmp=Path(td)
        names={"machine":"Bambu Lab P2S 0.4 nozzle",
               "process":"0.16mm Standard @BBL P2S",
               "filament":"Generic PETG @BBL P2S"}
        for kind,name in names.items():
            config=load_profiles(args.profiles,kind,name)
            config["from"]="system"
            if kind=="process":
                config.update({"layer_height":"0.16","wall_loops":"3","sparse_infill_density":"15%"})
            (tmp/f"{kind}.json").write_text(json.dumps(config,ensure_ascii=False),encoding="utf-8")
        # Separate STL inputs preserve separate objects. No orient option: keep flat CAD print faces.
        command=[str(args.studio.resolve()),"--debug","2","--load-settings",
                 f"{tmp/'machine.json'};{tmp/'process.json'}","--load-filaments",str(tmp/"filament.json"),
                 "--curr-bed-type","Textured PEI Plate","--arrange","1",
                 "--slice","0","--outputdir",str(tmp),"--export-3mf",output.name,*map(str,inputs)]
        subprocess.run(command,check=True)
        result=tmp/output.name
        validate_project(result)
        import shutil
        shutil.copy2(result,output)
    print(output.relative_to(ROOT))

if __name__=="__main__":
    main()
