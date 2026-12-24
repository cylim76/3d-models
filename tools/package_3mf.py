"""Package registered individual binary STLs as a standard multi-object 3MF."""
import argparse
import json
import math
import re
import struct
import shutil
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
from xml.etree import ElementTree as ET
from registry import ROOT, catalogue

NS = "http://schemas.microsoft.com/3dmanufacturing/core/2015/02"
TYPES = '''<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>'''
RELS = '''<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>'''
ET.register_namespace("", NS)
def tag(name):
    return "{" + NS + "}" + name

def stl(path):
    raw = path.read_bytes()
    if len(raw) < 84:
        raise ValueError(f"Invalid STL: {path}")
    count = struct.unpack_from("<I", raw, 80)[0]
    if not count or len(raw) != 84 + count * 50:
        raise ValueError(f"Invalid binary STL: {path}")
    vertices, faces, index = [], [], {}
    for i in range(count):
        coords = struct.unpack_from("<9f", raw, 84 + i*50 + 12)
        face = []
        for j in range(0, 9, 3):
            point = coords[j:j+3]
            if not all(math.isfinite(v) for v in point):
                raise ValueError(f"Nonfinite vertex: {path}")
            if point not in index:
                index[point] = len(vertices)
                vertices.append(point)
            face.append(index[point])
        if len(set(face)) != 3:
            raise ValueError(f"Degenerate triangle: {path}")
        faces.append(face)
    low = [min(p[j] for p in vertices) for j in range(3)]
    high = [max(p[j] for p in vertices) for j in range(3)]
    return vertices, faces, low, high

def fmt(x):
    return f"{x:.8f}".rstrip("0").rstrip(".") or "0"

def package(print_dir, design):
    ids = design.get("print_3mf_parts", [])
    if not ids:
        return None
    if (not isinstance(ids, list) or not all(isinstance(i, str) for i in ids)
        or len(set(ids)) != len(ids) or not set(ids) <= set(design.get("print_views", []))
        or set(ids) & {"layout","assembled","exploded"}):
        raise ValueError(f"Invalid 3MF parts: {design['id']}")
    stem = f"M{design['id']}-V{design['version']}"
    root = ET.Element(tag("model"), {"unit":"millimeter","xml:lang":"en-US"})
    ET.SubElement(root,tag("metadata"),{"name":"Title"}).text = stem
    resources = ET.SubElement(root, tag("resources"))
    build = ET.SubElement(root, tag("build"))
    x = 20.0
    for i, part in enumerate(ids, 1):
        vertices, faces, low, high = stl(print_dir / f"{stem}-{part}.stl")
        obj = ET.SubElement(resources,tag("object"),{"id":str(i),"type":"model","name":part.upper()})
        mesh = ET.SubElement(obj,tag("mesh"))
        verts = ET.SubElement(mesh,tag("vertices"))
        for p in vertices:
            ET.SubElement(verts,tag("vertex"),dict(zip("xyz",[fmt(p[j]-low[j]) for j in range(3)])))
        triangles = ET.SubElement(mesh,tag("triangles"))
        for face in faces:
            ET.SubElement(triangles,tag("triangle"),dict(zip(("v1","v2","v3"),map(str,face))))
        ET.SubElement(build,tag("item"),{"objectid":str(i),"transform":f"1 0 0 0 1 0 0 0 1 {fmt(x)} 20 0"})
        x += high[0]-low[0]+6
        print(f"{stem}: {part} {len(vertices)} vertices, {len(faces)} triangles")
    path = print_dir / f"{stem}.3mf"
    tmp = path.with_suffix(".tmp.3mf")
    try:
        with ZipFile(tmp,"w") as z:
            for name,data in (("[Content_Types].xml",TYPES),("_rels/.rels",RELS),("3D/3dmodel.model",ET.tostring(root,encoding="utf-8",xml_declaration=True))):
                entry = ZipInfo(name,(1980,1,1,0,0,0))
                entry.compress_type = ZIP_DEFLATED
                z.writestr(entry,data)
        with ZipFile(tmp) as z:
            assert z.testzip() is None
            check = ET.fromstring(z.read("3D/3dmodel.model"))
            objects = check.findall("./"+tag("resources")+"/"+tag("object"))
            items = check.findall("./"+tag("build")+"/"+tag("item"))
            assert len(objects) == len(items) == len(ids)
            assert [o.attrib["id"] for o in objects] == [o.attrib["objectid"] for o in items]
            assert [o.attrib["name"] for o in objects] == [p.upper() for p in ids]
        if not path.exists() or tmp.read_bytes() != path.read_bytes():
            tmp.replace(path)
    finally:
        tmp.unlink(missing_ok=True)
    for old in print_dir.glob(f"M{design['id']}-V*.3mf"):
        if old != path and re.fullmatch(r"M"+re.escape(design["id"])+r"-V\d+\.\d+\.3mf",old.name):
            old.unlink()
    return path

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--design")
    ap.add_argument("--site",action="store_true")
    ap.add_argument("--use-restored", action="store_true", help="Use verified CI packages for this checkout")
    args=ap.parse_args()
    if args.design and args.site:
        ap.error("--site packages all designs")
    site=ROOT/"website"/"output"/"pages"
    manifest=site/"catalogue.json"
    data=json.loads(manifest.read_text(encoding="utf-8")) if args.site else None
    selected=False
    for _,_,folder,info in catalogue():
        if args.design and info["id"] != args.design.upper():
            continue
        selected=True
        cached = site.parent / "packages" / (info["id"] + ".3mf")
        if args.site and args.use_restored and cached.is_file() and info.get("print_3mf_parts"):
            path = folder / "print" / f"M{info['id']}-V{info['version']}.3mf"
            shutil.copy2(cached, path)
        else:
            path=package(folder/"print",info)
        if path and args.site:
            out=site/"views"/info["id"]/path.name
            out.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(path,out)
            item=next(d for d in data["designs"] if d["id"]==info["id"])
            item["print_files"].append({"id":"3mf","title":"通用3MF（独立零件）","filename":path.name,
                "url":out.relative_to(site).as_posix(),"repository_path":path.relative_to(ROOT).as_posix()})
    if not selected:
        ap.error("Unknown design")
    if data is not None:
        manifest.write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding="utf-8")
if __name__=="__main__":
    main()
