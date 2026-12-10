"""Export an explicitly registered view to a design's output folder."""
import argparse
from registry import find
from render import command
def main():
    p = argparse.ArgumentParser()
    p.add_argument("design")
    p.add_argument("--view", required=True)
    p.add_argument("--openscad", default="openscad")
    a = p.parse_args()
    _, folder, d = find(a.design)
    view = next((v for v in d["views"] if v["id"] == a.view), None)
    if view is None:
        p.error("Unknown view; see design.json")
    out = folder / "output" / f"M{d['id']}-V{d['version']}-{a.view}.stl"
    command(folder, view, out, a.openscad)
    print(out)
if __name__ == "__main__":
    main()
