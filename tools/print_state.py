"""Dependency snapshots and verified print job history."""

from hashlib import sha256
import json
from pathlib import Path
import re
from tempfile import NamedTemporaryFile

from registry import ROOT, inside, read

RECORD = "integration.json"
INCLUDE = re.compile(r"(?m)^\s*(?:include|use)\s*<([^>\n]+)>")
IMPORT = re.compile(r'\b(?:import|surface)\s*\(\s*(?:file\s*=\s*)?"([^"\n]+)"')


def digest(path):
    value = sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(block)
    return value.hexdigest()


def fingerprint(data):
    return sha256(json.dumps(data, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


def write_json(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    payload = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    with NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        temporary = Path(stream.name)
        stream.write(payload.encode("utf-8"))
    try:
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def relative(path):
    return path.resolve().relative_to(ROOT).as_posix()


def repository_file(path):
    path = path.resolve()
    if not path.is_relative_to(ROOT):
        raise ValueError(f"依赖文件须位于模型仓库内。{path}")
    return path


def dependencies(design, view):
    """Capture the selected view's CAD, parameters and transitive local inputs."""
    source = inside(design, view["source"])
    pending = [source, ROOT / "tools/render.py"]
    if parameters := view.get("parameters"):
        pending.append(inside(design, parameters["file"]))
    pending.extend(inside(design, entry) for entry in view.get("dependencies", []))
    files = {}
    while pending:
        path = repository_file(pending.pop())
        name = relative(path)
        if name in files:
            continue
        if path.suffix.lower() in {".scad", ".py", ".json"}:
            # Git checks out text with different line endings on some Windows hosts.
            files[name] = sha256(path.read_bytes().replace(b"\r\n", b"\n")).hexdigest()
        else:
            files[name] = digest(path)
        if path.suffix.lower() == ".scad":
            text = path.read_text(encoding="utf-8-sig")
            text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
            for linked in [*INCLUDE.findall(text), *IMPORT.findall(text)]:
                pending.append(path.parent / linked)
    return {
        "files": files,
        "source": relative(source),
        "defines": view.get("defines", {}),
        "parameters": view.get("parameters"),
    }


def published_stls(folder, info, views):
    files = {}
    for view in views.values():
        path = folder / "print" / f"M{info['id']}-V{info['version']}-{view['id']}.stl"
        if path.is_file():
            files[relative(path)] = digest(path)
    return files


def task_id(plan, overrides):
    return fingerprint({"plan": plan, "overrides": overrides})


def history(folder):
    directory = folder / "output/print-toolkit"
    for path in sorted(directory.glob(f"*/{RECORD}"), reverse=True):
        try:
            record = read(path)
            if isinstance(record, dict):
                yield path.parent, record
                continue
        except (OSError, ValueError):
            pass
        yield path.parent, {"status": "failed", "reason": "无法读取运行记录。"}


def matching(runs, variant):
    return [
        (path, record) for path, record in runs
        if (record.get("task_id") or task_id(record.get("plan"), record.get("overrides", {}))) == variant
        or f"-{variant[:12]}-" in path.name
    ]


def files_match(path, entries):
    try:
        return bool(entries) and all(digest(inside(path, name)) == value for name, value in entries.items())
    except (OSError, ValueError, TypeError, AttributeError):
        return False


def previous_success(runs, signature):
    for path, item in runs:
        if item.get("status") == "sliced_verified" and files_match(path, item.get("artifacts", {})):
            return {
                "run": relative(path), "design_version": item["version"],
                "slicer_version": item.get("slicer_version"),
                "toolkit_version": item.get("toolkit", {}).get("version"),
                "status": "historical" if item.get("fingerprint") == signature else "stale",
            }
    return None


def current_status(runs, signature):
    result = {}
    if not runs:
        return {"status": "not_generated"}
    path, item = runs[0]
    result["run"] = relative(path)
    if item.get("fingerprint") != signature:
        status = "stale"
        result["reason"] = "设计、STL、任务配置、Toolkit 或切片引擎依赖已变化。"
    elif item.get("status") in {"sliced_verified", "pending_slice"}:
        inputs = item.get("inputs", {})
        artifacts = item.get("artifacts", {})
        if files_match(path, inputs | artifacts) and (artifacts or item["status"] == "pending_slice"):
            status = item["status"]
            if item.get("reason"):
                result["reason"] = item["reason"]
            if item.get("handoff"):
                result["handoff"] = relative(inside(path, item["handoff"]))
        else:
            status = "stale"
            result["reason"] = "产物或输入缺失，或存在哈希不一致。"
    else:
        status = "failed"
        result["reason"] = item.get("reason", "切片没有完成。")
    if status != "sliced_verified":
        if previous := previous_success(runs, signature):
            result["previous_verified"] = previous
    result.update(status=status, slicer_version=item.get("slicer_version"))
    return result
