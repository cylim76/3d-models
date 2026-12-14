"""Verify registry identifiers, directory layout, and view references."""
import re
from registry import ROOT, read, inside, catalogue

def validate():
    root = read(ROOT / "models.json")
    ids, designs, model_dirs = set(), set(), set()
    for m in root["models"]:
        mid = m["id"]
        if not re.fullmatch(r"[0-9]{3,}", mid) or mid in ids or mid in root.get("retired_ids", []):
            raise ValueError(f"Invalid/duplicate model ID: {mid}")
        ids.add(mid)
        if m["directory"] != f"model-{mid}-{m['name']}":
            raise ValueError(f"Model directory mismatch: {mid}")
        model_dirs.add(m["directory"])
        mp = inside(ROOT, m["directory"])
        info = read(mp / "model.json")
        if info["id"] != mid:
            raise ValueError(f"Model ID mismatch: {mid}")
        expected = {d["directory"] for d in info["designs"]}
        actual = {p.name for p in mp.iterdir() if p.is_dir() and re.match(r"^[0-9]+-[a-z]+-", p.name)}
        if actual != expected:
            raise ValueError(f"Unregistered designs in {mp}: {actual ^ expected}")
    actual = {p.name for p in ROOT.glob("model-*") if p.is_dir()}
    if actual != model_dirs:
        raise ValueError(f"Unregistered models: {actual ^ model_dirs}")
    for m, info, p, d in catalogue():
        did = d["id"]
        if not re.fullmatch(re.escape(m["id"]) + r"-[A-Z]+", did) or did in designs or did in info.get("retired_design_ids", []):
            raise ValueError(f"Invalid/duplicate design: {did}")
        designs.add(did)
        if d["model_id"] != m["id"] or p.name != did.lower() + "-" + d["name"]:
            raise ValueError(f"Design path mismatch: {did}")
        if not re.fullmatch(r"[0-9]+\.[0-9]+", d["version"]):
            raise ValueError(f"Invalid version: {did}")
        if not (p / "README.md").is_file() or not (p / "CHANGELOG.md").is_file():
            raise ValueError(f"Missing design documentation: {did}")
        view_ids = set()
        for v in d["views"]:
            if not re.fullmatch(r"[a-z0-9-]+", v["id"]) or v["id"] in view_ids:
                raise ValueError(f"Invalid/duplicate view: {did}")
            view_ids.add(v["id"])
            if not inside(p, v["source"]).is_file():
                raise ValueError(f"Missing source: {did}/{v['source']}")
            image = inside(p, v["image"])
            if image.parent != p / "preview" or image.suffix != ".png":
                raise ValueError(f"Invalid preview image path: {image}")
            if "parameters" in v and not inside(p, v["parameters"]["file"]).is_file():
                raise ValueError(f"Missing parameters: {did}")
        dimensioned = d.get("dimension_views", [])
        if (not isinstance(dimensioned, list) or any(not isinstance(v, str) for v in dimensioned)
                or len(set(dimensioned)) != len(dimensioned) or not set(dimensioned) <= view_ids):
            raise ValueError(f"Invalid dimension_views: {did}")
        if source := d.get("dimension_source"):
            annotation = inside(p, source)
            if annotation.suffix != ".scad" or not annotation.is_file():
                raise ValueError(f"Invalid dimension_source: {did}")
        printable = d.get("print_views", [])
        if not isinstance(printable,list) or any(not isinstance(x,str) for x in printable):
            raise ValueError(f"Invalid print_views: {did}")
        if len(set(printable)) != len(printable) or not set(printable).issubset(view_ids) or set(printable) & {"assembled","exploded"}:
            raise ValueError(f"Invalid print view selection: {did}")
        for origin in d["derived_from"]:
            if not all(origin.get(k) for k in ("id", "version", "commit", "components")):
                raise ValueError(f"Incomplete provenance: {did}")
    print(f"Validated {len(ids)} model series and {len(designs)} designs.")

if __name__ == "__main__":
    validate()
