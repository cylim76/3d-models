"""Shared catalogue loader; only paths inside the checked-out repository."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def read(p):
    return json.loads(p.read_text(encoding="utf-8"))

def inside(base, relative):
    p = (base / relative).resolve()
    if not p.is_relative_to(base.resolve()):
        raise ValueError(f"Unsafe path: {relative}")
    return p

def catalogue():
    for m in read(ROOT / "models.json")["models"]:
        mp = inside(ROOT, m["directory"])
        info = read(mp / "model.json")
        for d in info["designs"]:
            dp = inside(mp, d["directory"])
            yield m, info, dp, read(dp / "design.json")

def find(design):
    matches = [(m, p, d) for m, _, p, d in catalogue() if d["id"] == design.upper()]
    if len(matches) != 1:
        raise ValueError(f"Unknown or duplicate design: {design}")
    return matches[0]
