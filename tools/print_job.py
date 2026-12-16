"""Generate current CAD parts and delegate all print preparation to 3DPrintToolkit."""

import argparse
from contextlib import redirect_stdout
from datetime import datetime, timezone
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import sys
from tempfile import mkdtemp

from print_state import (RECORD, current_status, dependencies, digest, fingerprint, history,
                         matching, previous_success, published_stls, relative, repository_file,
                         task_id, write_json)
from print_toolkit import (STATE, ToolkitUnavailable, configured_path, file_lock, interpreter,
                           pin, process_env)
from registry import ROOT, catalogue, find, inside, read
from render import command as export_view

TEMPLATE = ROOT / "templates/print-job.json"
NON_PARTS = {"layout", "assembled", "assembly", "exploded"}
STANDARD_MATERIALS = {"Generic PLA": "PLA", "Generic PETG": "PETG"}


def part_views(info):
    registered = set(info.get("print_3mf_parts", [])) | set(info.get("print_views", []))
    return {v["id"]: v for v in info["views"] if v["id"] in registered - NON_PARTS}


def starter(info):
    job = read(TEMPLATE)
    names = list(part_views(info))
    if not names:
        raise ValueError(f"{info['id']} 尚未登记独立可打印视图。请在 design.json 登记零件。")
    job["project"] = f"M{info['id']}-V{info['version']}"
    sample = job["objects"][0]
    job["objects"] = [dict(sample, file=f"models/{name}.stl", name=name) for name in names]
    return job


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
        if suffix := STANDARD_MATERIALS.get(overrides["material"]):
            if not job["project"].endswith(f"-{suffix}"):
                job["project"] += f"-{suffix}"
    for assignment in overrides.get("color", []):
        slot, separator, value = assignment.partition("=")
        if not separator or not value or slot not in job.get("filaments", {}):
            raise ValueError(f"颜色参数应使用已定义的槽位=颜色，收到 {assignment!r}。")
        job["filaments"][slot]["color"] = value
    selected = {}
    external = {}
    views = part_views(info)
    for obj in job["objects"]:
        file = obj["file"]
        part = PurePosixPath(file).stem
        if re.fullmatch(r"[A-Za-z0-9_-]+", part) and file == f"models/{part}.stl" and part in views:
            if file in external:
                raise ValueError(f"STL 输入同名：{file}")
            selected[file] = views[part]
            continue
        if path is None or not file.lower().endswith(".stl") or PurePosixPath(file).is_absolute():
            raise ValueError(f"{file!r} 应引用已登记打印视图或当前设计内的 STL。")
        source = (path.parent / file).resolve()
        if not source.is_relative_to(folder.resolve()):
            raise ValueError(f"{file!r} 须位于当前设计目录。")
        bound = f"models/{source.name}"
        if bound in selected or (bound in external and external[bound] != source):
            raise ValueError(f"STL 输入同名：{bound}")
        external[bound] = source
        obj["file"] = bound
    if not selected and not external:
        raise ValueError("打印任务需要至少一个独立零件。")
    return job, selected, external


def snapshot(info, folder, plan, options, engine):
    job, views, external = resolve_job(info, folder, plan, options)
    geometry = {name: dependencies(folder, view) for name, view in views.items()}
    geometry.update({name: {"files": {relative(path): digest(path)}, "source": relative(path)}
                     for name, path in external.items()})
    signature = {
        "design": info["id"], "version": info["version"], "toolkit": pin(), "job": job,
        "select": options["select"], "compare": options["compare"], "engine": engine,
        "geometry": geometry, "published_stl": published_stls(folder, info, views),
    }
    return job, views, external, signature


def engine_args(args):
    flags = []
    for option, variable in (("studio", "PRINTTOOLKIT_STUDIO"), ("profiles", "PRINTTOOLKIT_PROFILES")):
        if path := configured_path(getattr(args, option), variable, option):
            flags.extend([f"--{option}", str(path)])
    return flags + ["--timeout", str(args.timeout)]


def invoke(python, *args, log=None, env=None):
    proc = subprocess.run([str(python), "-I", "-m", "printtoolkit", *map(str, args)],
                          capture_output=True, text=True, encoding="utf-8", errors="replace",
                          stdin=subprocess.DEVNULL, env=process_env() if env is None else env)
    if log:
        log.write_text(proc.stdout+proc.stderr, encoding="utf-8")
    return proc


def probe_studio(python, args, log=None):
    # Use the project volume for the probe's temporary inputs in containerized slicers.
    return invoke(python, "doctor", "--probe", *engine_args(args), log=log,
                  env=dict(process_env(), TMPDIR=str(STATE)))


def require_ok(proc, operation):
    if proc.returncode:
        raise RuntimeError(f"{operation} 失败。{proc.stderr.strip() or proc.stdout.strip()}")


def overrides_for(args):
    settings = {k: getattr(args, k, default) for k, default in (
        ("material", None), ("color", []), ("select", []), ("compare", False)
    )}
    settings["select"] = sorted(set(settings["select"]))
    return settings


def job_variants(info, folder, plan, options):
    if options["material"]:
        return [options]
    job = resolve_job(info, folder, plan, options)[0]
    presets = {filament.get("preset") for filament in job.get("filaments", {}).values()}
    if (len(presets) == 1 and presets <= STANDARD_MATERIALS.keys()
            and all("filament" in item for item in job["objects"])):
        return [dict(options, material=preset) for preset in STANDARD_MATERIALS]
    return [options]


def normalized_version(version):
    if version and re.fullmatch(r"\d+(?:\.\d+){3}", version):
        return ".".join(str(int(part)) for part in version.split("."))
    return version


class Runtime:
    def __init__(self, args):
        self.args = args
        self.python = None
        self.available = False
        self.reason = None
        self.identity = {"version": normalized_version(pin().get("bambu_version"))}
        self.install_attempted = False
        self.detection = {}
        self.detect(False)

    def detect(self, install):
        if self.python or (install and self.install_attempted):
            return
        self.install_attempted |= install
        try:
            self.python, _ = interpreter(self.args.toolkit, install=install)
        except ToolkitUnavailable as error:
            self.reason = str(error)
            return
        result = invoke(self.python, "doctor", *engine_args(self.args))
        if result.returncode:
            try:
                self.reason = json.loads(result.stdout).get("error") or "Bambu Studio 不可用。"
            except (ValueError, AttributeError):
                self.reason = "Bambu Studio 不可用。"
            return
        self.detection = json.loads(result.stdout)
        version = self.detection.get("installed_version")
        if version:
            self.identity = {"version": normalized_version(version)}
        else:
            self.identity = {"version": None, "launcher_sha256": digest(Path(self.detection["studio"]))}
        self.available = True
        self.reason = None

    def probe(self, run):
        if not self.available:
            return
        executable = Path(self.detection["studio"])
        key = fingerprint({
            "identity": self.identity, "toolkit": pin()["commit"],
            "studio": str(executable), "mtime_ns": executable.stat().st_mtime_ns,
            "profiles": self.detection["profiles"], "display": os.environ.get("DISPLAY"),
        })
        receipt = STATE / "probes" / f"{key}.json"
        if receipt.is_file():
            return
        result = probe_studio(self.python, self.args, log=run / "doctor.log")
        if result.returncode:
            self.available = False
            self.reason = "Bambu Studio 探针未通过。详见 doctor.log。"
            return
        actual = normalized_version(json.loads(result.stdout)["slicer_version"])
        expected = self.identity.get("version")
        if expected is not None and actual != expected:
            self.available = False
            self.reason = f"切片引擎版本与环境记录不符。实际 {actual}，记录 {expected}。"
            return
        write_json(receipt, {"version": actual})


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


def copy_cached(target, name, geometry, runs):
    for path, record in runs:
        expected = record.get("inputs", {}).get(f"input/{name}")
        if not expected or record.get("dependencies", {}).get("geometry", {}).get(name) != geometry:
            continue
        source = inside(path, f"input/{name}")
        if source.is_file() and digest(source) == expected:
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
            if digest(target) == expected:
                return True
    return False


def task_plan(folder, plan):
    if plan is None:
        return None
    plan = repository_file(plan)
    return None if plan == (folder / "print/print-job.json").resolve() else plan


def generate(args, runtime, folder, info, plan, options):
    plan_ref = relative(plan) if plan else None
    variant = task_id(plan_ref, options)
    with file_lock(STATE / "locks" / f"{info['id']}.lock"):
        return refresh_job(args, runtime, folder, info, plan, plan_ref, options, variant)


def refresh_job(args, runtime, folder, info, plan, plan_ref, options, variant):
    runs = list(history(folder))
    active = matching(runs, variant)
    _, _, _, data = snapshot(info, folder, plan, options, runtime.identity)
    status = current_status(active, fingerprint(data))
    if args.stale_only and status["status"] == "not_generated":
        return status | {"action": "skipped"}
    if status["status"] == "sliced_verified" and not (args.force or args.prepare):
        return status | {"action": "skipped"}
    if not (args.no_init or args.prepare):
        runtime.detect(True)
    job, views, external, data = snapshot(info, folder, plan, options, runtime.identity)
    signature = fingerprint(data)
    if (active and current_status(active, signature)["status"] == "pending_slice"
            and not args.force and (args.prepare or not runtime.available)):
        return current_status(active, signature) | {"action": "skipped"}

    parent = folder / "output/print-toolkit"
    parent.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    run = Path(mkdtemp(prefix=f"{stamp}-{variant[:12]}-", dir=parent))
    default_plan = folder / "print/print-job.json"
    config_source = plan or (default_plan if default_plan.is_file() else TEMPLATE)
    record = {
        "schema_version": 2, "design": info["id"], "version": info["version"],
        "plan": plan_ref, "task_id": variant, "overrides": options,
        "fingerprint": signature, "dependencies": data, "toolkit": pin(), "status": "failed",
        "config_file": {"path": relative(config_source), "sha256": digest(config_source)},
        "previous_verified": previous_success(active, signature),
        "rendered": [], "reused": [],
    }
    print(f"打印任务目录 {run}", flush=True)
    try:
        with (run / "render.log").open("w", encoding="utf-8") as log, redirect_stdout(log):
            for file, view in views.items():
                target = inside(run / "input", file)
                if copy_cached(target, file, data["geometry"][file], runs):
                    record["reused"].append(file)
                else:
                    export_view(folder, view, target, args.openscad)
                    record["rendered"].append(file)
            for file, source in external.items():
                target = inside(run / "input", file)
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(source, target)
        job_path = run / "input/job.json"
        write_json(job_path, job)
        record["inputs"] = {f"input/{file}": digest(run / "input" / file)
                            for file in views | external}
        record["inputs"]["input/job.json"] = digest(job_path)
        if not args.prepare:
            runtime.probe(run)
        selection = [flag for part in args.select for flag in ("--select", part)]
        prepare = args.prepare or not runtime.available
        expected = "pending_slice" if prepare else "sliced_verified"
        if runtime.python:
            call = ["prepare" if prepare else "run", job_path, "-o", run / "result", *selection]
            if not prepare:
                call += engine_args(args)
                if args.compare:
                    call.append("--compare")
            require_ok(invoke(runtime.python, *call, log=run / "toolkit.log"), "Toolkit 打印任务")
            report = read(run / "result/report.json")
            if report.get("status") != expected:
                raise ValueError(f"Toolkit 状态不符，预期 {expected}。")
            record["artifacts"] = intake(run, report, runtime.python)
            record["slicer_version"] = report.get("slicer_version")
            if not prepare and runtime.identity.get("version"):
                if normalized_version(record["slicer_version"]) != runtime.identity["version"]:
                    raise ValueError("切片时实际引擎版本发生变化。")
        _, current_folder, latest_info = find(info["id"])
        current = snapshot(latest_info, current_folder, plan, options, runtime.identity)[-1]
        if fingerprint(current) != signature:
            raise ValueError("生成期间依赖已修改。请按当前设计重新生成。")
        if prepare:
            record["reason"] = "已按要求准备待切片任务。" if args.prepare else runtime.reason
            record["handoff"] = "result/job.json" if runtime.python else "input/job.json"
            write_json(run / "handoff.json", {
                "job": record["handoff"], "select": [] if runtime.python else args.select,
                "compare": args.compare, "toolkit": pin(), "status": "pending_slice",
            })
            print(f"待切片 · {run / 'handoff.json'} · {record['reason']}")
        else:
            print(f"切片已验证 · {run / 'result/report.md'}")
        record["status"] = expected
    except (OSError, RuntimeError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as error:
        record["reason"] = str(error)
        print(f"{info['id']} failed · {error}", file=sys.stderr)
    finally:
        write_json(run / RECORD, record)
    return current_status([(run, record), *active], signature) | {
        "action": "generated" if record["status"] != "failed" else "failed",
        "rendered": record["rendered"], "reused": record["reused"],
    }


def plans(folder, info, args):
    if args.plan:
        return [args.plan]
    if args.select:
        return [None] if part_views(info) or (folder / "print/print-job.json").is_file() else []
    plans_found = sorted((folder / "print").glob("print-job-*.json"))
    if part_views(info) or (folder / "print/print-job.json").is_file():
        return [None, *plans_found]
    return plans_found


def batch(args, build):
    if args.design:
        design = find(args.design)
        entries = [design[1:]]
    else:
        entries = [(folder, info) for _, _, folder, info in catalogue()]
    runtime = Runtime(args)
    results = []
    options = overrides_for(args)
    for folder, info in entries:
        available_plans = plans(folder, info, args)
        if not available_plans:
            results.append({"design": info["id"], "status": "not_configured",
                            "reason": "尚未登记独立可打印零件或专用打印任务。"})
        for plan in available_plans:
            try:
                plan = task_plan(folder, plan)
                variants = job_variants(info, folder, plan, options)
            except (OSError, RuntimeError, ValueError, KeyError, TypeError) as error:
                results.append({"design": info["id"], "status": "failed", "reason": str(error)})
                continue
            for variant in variants:
                result = run_variant(args, runtime, folder, info, plan, variant, build)
                results.append({"design": info["id"], "plan": relative(plan) if plan else None,
                                "material": variant["material"], **result})
    if args.summary:
        write_json(args.summary, {"engine": runtime.identity, "results": results})
    for item in results:
        if args.command != "pending" or item["status"] != "sliced_verified":
            print(f"{item['design']} {item.get('material') or '原任务'} {item['status']} {item.get('action', '')} "
                  f"{item.get('run', '')} {item.get('reason', '')}".strip())
            if previous := item.get("previous_verified"):
                print(f"  上次已验证（历史） {previous['run']} · {previous['design_version']}")
    if build:
        return int(any(item["status"] == "failed" for item in results))
    if args.command == "check":
        return int(any(item["status"] not in {"sliced_verified", "not_configured"} for item in results))
    return 0


def run_variant(args, runtime, folder, info, plan, options, build):
    try:
        if build:
            return generate(args, runtime, folder, info, plan, options)
        selected = task_id(relative(plan) if plan else None, options)
        active = matching(list(history(folder)), selected)
        data = snapshot(info, folder, plan, options, runtime.identity)[-1]
        return current_status(active, fingerprint(data))
    except (OSError, RuntimeError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as error:
        return {"status": "failed", "reason": str(error)}


def cli():
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")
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
    for name in ("generate", "regenerate", "check", "pending"):
        command = sub.add_parser(name, help={
            "generate": "generate current print files",
            "regenerate": "refresh changed or unfinished print jobs",
            "check": "verify current print dependencies and artifacts",
            "pending": "list jobs without current verified files",
        }[name])
        command.add_argument("design", nargs="?")
        command.add_argument("--plan", type=Path)
        command.add_argument("--material", help="replace the preset in each named filament slot")
        command.add_argument("--color", action="append", default=[], metavar="SLOT=COLOR")
        command.add_argument("--select", action="append", default=[], metavar="PART")
        command.add_argument("--compare", action="store_true")
        command.add_argument("--summary", type=Path, help="write a machine-readable status summary")
        if name in {"generate", "regenerate"}:
            command.add_argument("--all", action="store_true", help="visit every registered design")
            command.add_argument("--stale-only", action="store_true", help="refresh existing invalid jobs")
            command.add_argument("--force", action="store_true", help="slice again even when unchanged")
            command.add_argument("--prepare", action="store_true", help="prepare a handoff without slicing")
            command.add_argument("--no-init", action="store_true", help="use only already available dependencies")
            command.add_argument("--openscad", default=os.environ.get("OPENSCAD", "openscad"))
    reslice = sub.add_parser("reslice", help="reopen and slice an existing Toolkit project")
    reslice.add_argument("project", type=Path)
    reslice.add_argument("-o", "--out", type=Path, required=True)
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    if args.command in {"generate", "regenerate", "check", "pending"}:
        if args.plan and not args.design:
            parser.error("--plan requires a design ID")
    if args.command in {"generate", "regenerate"}:
        if not (args.design or args.all or args.stale_only) or (args.design and args.all):
            parser.error("choose one design ID, --all, or --stale-only")
        if args.force and args.stale_only:
            parser.error("--force and --stale-only express different regeneration modes")
        if executable := shutil.which(args.openscad):
            args.openscad = str(Path(executable).resolve())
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
        elif args.command in {"check", "pending"}:
            return batch(args, build=False)
        elif args.command == "reslice":
            python, _ = interpreter(args.toolkit)
            result = invoke(python, "reslice", args.project.resolve(), "-o", args.out.resolve(), *engine_args(args))
            require_ok(result, "Toolkit 重新切片")
            print(result.stdout.strip())
        else:
            return batch(args, build=True)
    except (OSError, ValueError, RuntimeError, KeyError, TypeError, subprocess.SubprocessError) as error:
        print(str(error), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(cli())
