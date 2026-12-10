"""Print the next available model/design identifier; no files are modified."""
import argparse
from registry import ROOT, read, inside
if __name__ == "__main__":
    p = argparse.ArgumentParser(description="Inspect next permanent ID before creating a model/design and updating registries.")
    p.add_argument("--model", help="Existing model ID, e.g. 001")
    a = p.parse_args()
    data = read(ROOT / "models.json")
    if not a.model:
        print(data["next_model_id"])
    else:
        m = next((m for m in data["models"] if m["id"] == a.model), None)
        if m is None:
            p.error("Unknown model ID")
        print(read(inside(ROOT,m["directory"]) / "model.json")["next_design_id"])
