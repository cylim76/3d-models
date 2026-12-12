"""Exercise refresh with OpenSCAD and the real locked Bambu Studio on a copy."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
ROUTER = Path("model-001-esp32-c6-router/001-a-standard")
SOURCE = ROUTER / "openscad/esp32-c6-devkitc-1-case.scad"
PLAN = ROUTER / "print/print-job.json"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", required=True, type=Path, help="new test directory")
    parser.add_argument("--toolkit", required=True, type=Path)
    parser.add_argument("--openscad", default="openscad")
    parser.add_argument("--studio", type=Path)
    parser.add_argument("--profiles", type=Path)
    parser.add_argument("--resume-after-cad", action="store_true",
                        help="continue a test directory that passed the first four CAD scenarios")
    args = parser.parse_args()
    work = args.work.resolve()
    if args.resume_after_cad:
        evidence = json.loads((work / "acceptance.json").read_text(encoding="utf-8"))
        assert evidence["04-source-refresh"]["results"][0]["status"] == "sliced_verified"
        shutil.copytree(ROOT / "tools", work / "tools", dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns("__pycache__"))
    else:
        work.mkdir(parents=True)
        shutil.copy2(ROOT / "models.json", work)
        for name in ("tools", "templates", "libraries", *[p.name for p in ROOT.glob("model-*") if p.is_dir()]):
            shutil.copytree(ROOT / name, work / name, ignore=shutil.ignore_patterns("output", "__pycache__"))
        evidence = {}
    openscad = Path(args.openscad)
    env = os.environ | {"OPENSCAD": str(openscad.resolve()) if openscad.is_file() else args.openscad}
    if args.studio:
        env["PRINTTOOLKIT_STUDIO"] = str(args.studio.resolve())
    if args.profiles:
        env["PRINTTOOLKIT_PROFILES"] = str(args.profiles.resolve())
    base = [sys.executable, "tools/print_job.py", "--toolkit", str(args.toolkit.resolve())]

    def call(name, *arguments, failure=False, studio=None):
        flags = ["--studio", str(studio)] if studio else []
        summary = work / (name + ".json")
        command = [*base, *flags, *arguments, "--summary", str(summary)]
        result = subprocess.run(command, cwd=work, env=env, check=False, text=True,
                                encoding="utf-8", errors="replace", capture_output=True, timeout=1000)
        (work / (name + ".log")).write_text(result.stdout + result.stderr, encoding="utf-8")
        if result.returncode != int(failure):
            raise AssertionError(f"{name}: exit {result.returncode}. See {work / (name + '.log')}")
        payload = json.loads(summary.read_text(encoding="utf-8"))
        evidence[name] = payload
        (work / "acceptance.json").write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + "\n",
                                             encoding="utf-8")
        print(name + " " + " ".join(f"{x['design']}={x['status']}/{x.get('action', '-')}"
                                     for x in payload["results"]), flush=True)
        return {record["design"]: record for record in payload["results"]}

    original_source = (ROOT / SOURCE).read_bytes()
    original_plan = (ROOT / PLAN).read_bytes()
    if args.resume_after_cad:
        rebuilt = {item["design"]: item for item in evidence["04-source-refresh"]["results"]}
    else:
        first = call("01-batch", "regenerate", "--all")
        for key in ("001-A", "004-A"):
            assert first[key]["status"] == "sliced_verified" and len(first[key]["rendered"]) == 2
        assert all(first[key]["status"] == "not_configured" for key in ("002-A", "003-A"))
        unchanged = call("02-unchanged", "regenerate", "--all")
        for key in ("001-A", "004-A"):
            assert unchanged[key]["action"] == "skipped" and unchanged[key]["run"] == first[key]["run"]

        source = work / SOURCE
        text = source.read_text(encoding="utf-8")
        assert text.count("wall=2.2;") == 1
        source.write_text(text.replace("wall=2.2;", "wall=2.25;"), encoding="utf-8")
        changed = call("03-source-status", "check", failure=True)
        assert changed["001-A"]["status"] == "stale" and changed["004-A"]["status"] == "sliced_verified"
        rebuilt = call("04-source-refresh", "regenerate", "--stale-only")
        assert rebuilt["001-A"]["status"] == "sliced_verified" and len(rebuilt["001-A"]["rendered"]) == 2
        assert rebuilt["004-A"]["action"] == "skipped"
        assert ((work / first["001-A"]["run"] / "input/models/base.stl").read_bytes()
                != (work / rebuilt["001-A"]["run"] / "input/models/base.stl").read_bytes())

    plan = work / PLAN
    data = json.loads(original_plan)
    data["filaments"]["lid"]["color"] = "#3380DD"
    plan.write_text(json.dumps(data), encoding="utf-8")
    color = call("05-color", "regenerate", "001-A")["001-A"]
    assert color["status"] == "sliced_verified" and color["rendered"] == [] and len(color["reused"]) == 2
    report = json.loads((work / color["run"] / "result/report.json").read_text(encoding="utf-8"))
    assert "#3380DD" in {item["color"] for item in report["filaments"]}
    assert color["run"] != rebuilt["001-A"]["run"]

    data["process"] = "invalid-acceptance-process"
    plan.write_text(json.dumps(data), encoding="utf-8")
    failed = call("06-failed", "regenerate", "001-A", failure=True)["001-A"]
    assert failed["status"] == "failed" and failed["previous_verified"]["run"] == color["run"]
    assert not list((work / failed["run"]).glob("result/*.gcode.3mf"))

    data["process"] = "standard"
    data["filaments"]["lid"]["color"] = "red"
    plan.write_text(json.dumps(data), encoding="utf-8")
    pending = call("07-no-engine", "regenerate", "001-A", studio=work / "missing.exe")["001-A"]
    assert pending["status"] == "pending_slice" and pending["previous_verified"]["run"] == color["run"]
    assert (work / pending["handoff"]).is_file()
    assert not list((work / pending["run"]).glob("result/*.gcode.3mf"))
    listed = call("08-pending", "pending", "001-A", studio=work / "missing.exe")
    assert listed["001-A"]["run"] == pending["run"]
    resumed = call("09-resumed", "regenerate", "001-A")["001-A"]
    assert resumed["status"] == "sliced_verified" and resumed["rendered"] == []
    forced = call("10-forced", "regenerate", "001-A", "--force")["001-A"]
    assert forced["status"] == "sliced_verified" and forced["run"] != resumed["run"]

    assert (ROOT / SOURCE).read_bytes() == original_source
    assert (ROOT / PLAN).read_bytes() == original_plan
    print("Real refresh acceptance passed without editing the source checkout.", flush=True)


if __name__ == "__main__":
    main()
