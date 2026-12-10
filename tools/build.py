"""Export a SCAD source to its project's output directory."""
import argparse
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source")
    parser.add_argument("--openscad", default="openscad")
    args = parser.parse_args()
    source = (ROOT / args.source).resolve()
    if ROOT not in source.parents or source.suffix.lower() != ".scad" or not source.is_file():
        parser.error("Expected an existing .scad file inside the repository")
    relative = source.relative_to(ROOT)
    project = ROOT / relative.parts[0]
    output_dir = project / "output" if project.name.startswith("model-") else source.parent / "output"
    output = output_dir / (source.stem + ".stl")
    output.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([args.openscad, "-o", str(output), str(source)], check=True)
    if not output.is_file() or output.stat().st_size == 0:
        raise RuntimeError("Missing or empty STL")
    print(output)

if __name__ == "__main__":
    main()
