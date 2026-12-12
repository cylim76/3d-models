"""Generate current CAD parts and delegate all print preparation to 3DPrintToolkit."""

import argparse
from contextlib import redirect_stdout
from datetime import datetime, timezone
from hashlib import sha256
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
from tempfile import mkdtemp

from print_toolkit import STATE, ToolkitUnavailable, configured_path, interpreter, pin
from registry import ROOT, catalogue, find, inside, read
from render import command as export_view, fingerprint

TEMPLATE = ROOT / "templates/print-job.json"
NON_PARTS = {"layout", "assembled", "assembly", "exploded"}
RECORD = "integration.json"


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def part_views(info):
    registered = set(info.get("print_3mf_parts", [])) | set(info.get("print_views", []))
    return {v["id"]: v for v in info["views"] if v["id"] in registered - NON_PARTS}


def starter(info):
    job = read(TEMPLATE)
    names = list(part_views(info))
    if not names:
        raise ValueError(f"{info['id']} 尚未登记独立可打印视图。请在 design.json 登记零件。")
    job["project"] = f"M{info['id']}"
    sample = job["objects"][0]
    job["objects"] = [dict(sample, file=f"models/{name}.stl", name=name) for name in names]
    return job


def stored_path(path):
    return Path(os.path.relpath(path, ROOT)).as_posix() if path.is_relative_to(ROOT) else str(path)


def resolve_job(info, folder, path, overrides):
    if path is None:
        path = folder / "print/print-job.json"
        if not path.is_file():
            path = None
    job = json.loads(path.read_text(encoding="utf-8-sig")) if path else starter(info)
    job.setdefault("schema_version", pin()["job_schema"])
    if job["schema_version"] != pin()["job_schema"]:
        raise ValueError("打印任务的 schema_version 与锁定 Toolkit 不兼容。")
    job.setdefault("project", f"M{info['id']}")
    for name, value in (("printer", "Bambu Lab P2S"), ("nozzle", 0.4), ("process", "standard"),
                        ("print_sequence", "auto")):
        job.setdefault(name, value)
    if "layer_height" not in job.get("process_overrides", {}):
        job.setdefault("layer_height", 0.2)
    if overrides.get("material"):
        if not job.get("filaments") or any("filament" not in obj for obj in job["objects"]):
            raise ValueError("--material 需要任务使用命名的 filaments 槽位。")
        for filament in job["filaments"].values():
            if filament.get("preset") != overrides["material"]:
                filament["preset"] = overrides["material"]
                filament.pop("overrides", None)
                filament.pop("speed_cap_mm_s", None)
    for assignment in overrides.get("color", []):
        slot, separator, value = assignment.partition("=")
        if not separator or not value or slot not in job.get("filaments", {}):
            raise ValueError(f"颜色参数应使用已定义的槽位=颜色，收到 {assignment!r}。")
        job["filaments"][slot]["color"] = value
    selected = {}
    views = part_views(info)
    for obj in job["objects"]:
        file = obj["file"]
        part = PurePosixPath(file).stem
        if (not re.fullmatch(r"[A-Za-z0-9_-]+", part) or file != f"models/{part}.stl"
                or part not in views):
            raise ValueError(f"{file!r} 必须对应 models/<独立打印视图ID>.stl。")
        selected[file] = views[part]
    if not selected:
        raise ValueError("打印任务需要至少一个独立零件。")
    return job, selected


def job_fingerprint(info, folder, job, views, overrides):
    signature = {
        "design": info["id"], "version": info["version"], "toolkit": pin(), "job": job,
        "select": overrides.get("select", []), "compare": overrides.get("compare", False),
        "cad": {file: fingerprint(folder, view, "print-toolkit-v1") for file, view in views.items()},
    }
    return sha256(json.dumps(signature, sort_keys=True).encode()).hexdigest()


def engine_args(args):
    flags = []
    for option, variable in (("studio", "PRINTTOOLKIT_STUDIO"), ("profiles", "PRINTTOOLKIT_PROFILES")):
        if path := configured_path(getattr(args, option), variable, option):
            flags.extend([f"--{option}", str(path)])
    return flags + ["--timeout", str(args.timeout)]


def invoke(python, *args, log=None, env=None):
    proc = subprocess.run([str(python), "-I", "-m", "printtoolkit", *map(str, args)],
                          capture_output=True, text=True, encoding="utf-8", errors="replace",
                          stdin=subprocess.DEVNULL, env=env)
    if log:
        log.write_text(proc.stdout+proc.stderr, encoding="utf-8")
    return proc


def probe_studio(python, args, log=None):
    # Use the project volume for the probe's temporary inputs in containerized slicers.
    return invoke(python, "doctor", "--probe", *engine_args(args), log=log,
                  env=dict(os.environ, TMPDIR=str(STATE)))


def require_ok(proc, operation):
    if proc.returncode:
        raise RuntimeError(f"{operation} 失败。{proc.stderr.strip() or proc.stdout.strip()}")


def overrides_for(args):
    return {k: getattr(args, k) for k in ("material", "color", "select", "compare")}


def intake(run, report, python):
    result = run / "result"
    files = ["report.json", "report.md"]
    if report["status"] == "sliced_verified":
        if not report["variants"]:
            raise ValueError("Toolkit 报告缺少已验证的切片方案。")
        for variant in report["variants"]:
            for key, suffix in (("project_file", ".project.3mf"), ("sliced_file", ".gcode.3mf")):
                name = variant[key]
                if name != Path(name).name or not name.endswith(suffix):
                    raise ValueError(f"Toolkit 返回的产物名称无效：{name}")
                args = ["validate", inside(result, name)]
                if key == "sliced_file":
                    args.append("--sliced")
                require_ok(invoke(python, *args, log=run / f"validate-{name}.log"),
                           f"校验 {name}")
                files.append(name)
    elif report["status"] == "pending_slice":
        if not (result / "job.json").is_file():
            raise ValueError("Toolkit 未生成可移交的 job.json。")
        for file in sorted((result / "models").glob("*.stl")):
            files.append(file.relative_to(result).as_posix())
        files.append("job.json")
    else:
        raise ValueError(f"Toolkit 产物状态无效：{report['status']}")
    return {f"result/{file}": digest(inside(result, file)) for file in files}


def generate(args):
    _, folder, info = find(args.design)
    plan = args.plan.resolve() if args.plan else None
    options = overrides_for(args)
    job, views = resolve_job(info, folder, plan, options)
    signature = job_fingerprint(info, folder, job, views, options)
    parent = folder / "output/print-toolkit"
    parent.mkdir(parents=True, exist_ok=True)
    run = Path(mkdtemp(prefix=datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ-"), dir=parent))
    record = {
        "schema_version": 1, "design": info["id"], "version": info["version"],
        "plan": stored_path(plan) if plan else None, "overrides": options,
        "fingerprint": signature, "toolkit": pin(), "status": "failed",
    }
    print(f"打印任务目录 {run}", flush=True)
    try:
        with (run / "render.log").open("w", encoding="utf-8") as log, redirect_stdout(log):
            for file, view in views.items():
                export_view(folder, view, inside(run / "input", file), args.openscad)
        job_path = run / "input/job.json"
        write_json(job_path, job)
        record["inputs"] = {f"input/{file}": digest(run / "input" / file) for file in views}
        record["inputs"]["input/job.json"] = digest(job_path)
        try:
            python, _ = interpreter(args.toolkit, install=not args.no_init)
        except ToolkitUnavailable as error:
            record.update(status="pending_slice", reason=str(error), handoff="input/job.json")
            flags = [item for part in args.select for item in ("--select", part)]
            if args.compare:
                flags.append("--compare")
            command = " ".join(["python -m printtoolkit run input/job.json -o result", *flags])
            (run / "handoff.md").write_text(
                f"# {info['id']} {info['version']} 待切片\n\n{error}\n\n"
                "复制 `input/` 整个目录到有 Toolkit 和 Bambu Studio 的电脑，再运行\n\n"
                f"`{command}`\n",
                encoding="utf-8",
            )
            print(f"待切片。{error}", file=sys.stderr)
            return
        selection = [flag for part in args.select for flag in ("--select", part)]
        prepare = args.prepare
        if not prepare:
            probe = probe_studio(python, args, log=run / "doctor.log")
            if probe.returncode:
                prepare = True
                record["reason"] = "Bambu Studio 探针未通过，见 doctor.log。"
        call = ["prepare" if prepare else "run", job_path, "-o", run / "result", *selection]
        if not prepare:
            call += engine_args(args)
            if args.compare:
                call.append("--compare")
        require_ok(invoke(python, *call, log=run / "toolkit.log"), "Toolkit 打印任务")
        report = read(run / "result/report.json")
        expected = "pending_slice" if prepare else "sliced_verified"
        if report.get("status") != expected:
            raise ValueError(f"Toolkit 状态不符，预期 {expected}。")
        record["artifacts"] = intake(run, report, python)
        record.update(status=expected, slicer_version=report.get("slicer_version"))
        if prepare:
            record["handoff"] = "result/job.json"
        print(f"{record['status']} · {run / 'result/report.md'}")
    except (OSError, RuntimeError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as error:
        record["reason"] = str(error)
        raise
    finally:
        write_json(run / RECORD, record)


def check(args):
    stale = False
    selected = find(args.design)[2]["id"] if args.design else None
    for _, _, folder, info in catalogue():
        if selected and info["id"] != selected:
            continue
        records = sorted((folder / "output/print-toolkit").glob(f"*/{RECORD}"))
        if not records:
            print(f"{info['id']} not_generated")
        for path in records:
            try:
                item = read(path)
                plan = (ROOT / item["plan"]).resolve() if item["plan"] else None
                job, views = resolve_job(info, folder, plan, item["overrides"])
                sig = job_fingerprint(info, folder, job, views, item["overrides"])
                safe = (item["fingerprint"] == sig and item["design"] == info["id"]
                        and all(digest(inside(path.parent, p)) == value
                                for p, value in (item.get("inputs", {}) | item.get("artifacts", {})).items()))
            except (OSError, KeyError, ValueError, TypeError):
                safe = False
            status = item.get("status", "failed") if safe else "stale"
            stale |= status == "stale"
            print(f"{info['id']} {path.parent.name} {status}")
    return int(stale)


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--toolkit", type=Path, help="path to pinned 3DPrintToolkit checkout")
    parser.add_argument("--studio", type=Path)
    parser.add_argument("--profiles", type=Path)
    parser.add_argument("--timeout", type=int, default=300, help="per slicer invocation in seconds")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("init", help="find or clone and install the pinned external toolkit")
    sub.add_parser("update", help="sync the managed checkout to the reviewed lock revision")
    doctor = sub.add_parser("doctor", help="check the external CLI and Bambu Studio")
    doctor.add_argument("--probe", action="store_true")
    plan = sub.add_parser("plan", help="create a native print task for a design")
    plan.add_argument("design")
    for name in ("generate", "regenerate"):
        build = sub.add_parser(name, help="export current CAD parts and generate fresh print files")
        build.add_argument("design")
        build.add_argument("--plan", type=Path)
        build.add_argument("--material", help="replace the preset in each named filament slot")
        build.add_argument("--color", action="append", default=[], metavar="SLOT=COLOR")
        build.add_argument("--select", action="append", default=[], metavar="PART")
        build.add_argument("--compare", action="store_true")
        build.add_argument("--prepare", action="store_true", help="prepare the job without slicing")
        build.add_argument("--no-init", action="store_true", help="use only already available dependencies")
        build.add_argument("--openscad", default="openscad")
    checker = sub.add_parser("check", help="identify stale generated jobs")
    checker.add_argument("design", nargs="?")
    reslice = sub.add_parser("reslice", help="reopen and slice an existing Toolkit project")
    reslice.add_argument("project", type=Path)
    reslice.add_argument("-o", "--out", type=Path, required=True)
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    try:
        if args.command in ("init", "update"):
            python, source = interpreter(args.toolkit, install=True, update=args.command == "update")
            lock = pin()
            print(f"3DPrintToolkit {lock['version']} {lock['commit']} · {source} · {python}")
        elif args.command == "doctor":
            python, source = interpreter(args.toolkit)
            print(f"Toolkit {pin()['version']} {pin()['commit']} · {source}", flush=True)
            if args.probe:
                result = probe_studio(python, args)
            else:
                result = invoke(python, "doctor", *engine_args(args))
            sys.stdout.write(result.stdout)
            sys.stderr.write(result.stderr)
            return result.returncode
        elif args.command == "plan":
            _, folder, info = find(args.design)
            path = folder / "print/print-job.json"
            if path.exists():
                raise ValueError(f"打印任务已存在：{path.relative_to(ROOT)}")
            write_json(path, starter(info))
            print(path.relative_to(ROOT))
        elif args.command == "check":
            return check(args)
        elif args.command == "reslice":
            python, _ = interpreter(args.toolkit)
            result = invoke(python, "reslice", args.project.resolve(), "-o", args.out.resolve(), *engine_args(args))
            require_ok(result, "Toolkit 重新切片")
            print(result.stdout.strip())
        else:
            generate(args)
    except (OSError, ValueError, RuntimeError, KeyError, TypeError, subprocess.SubprocessError) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(cli())
