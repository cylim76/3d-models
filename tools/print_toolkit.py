"""Locate and install the pinned external print toolkit."""

from contextlib import contextmanager, nullcontext
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from registry import ROOT

STATE = ROOT / ".printtoolkit"
LOCK = ROOT / "tools/print-toolkit.lock.json"


class ToolkitUnavailable(RuntimeError):
    """External toolkit is missing or incompatible."""


def pin():
    return json.loads(LOCK.read_text(encoding="utf-8"))


def capture(args, **kwargs):
    return subprocess.run([str(a) for a in args], check=True, capture_output=True, **kwargs)


def git(root, *args):
    return capture(["git", "-C", root, *args]).stdout.decode("utf-8").strip()


def local_config():
    path = ROOT / ".printtoolkit.local.json"
    return json.loads(path.read_text(encoding="utf-8-sig")) if path.is_file() else {}


def configured_path(explicit, variable, setting):
    candidate = explicit or os.environ.get(variable) or local_config().get(setting)
    return (ROOT / Path(candidate).expanduser()).resolve() if candidate else None


def repo_valid(path, lock):
    try:
        root = Path(git(path, "rev-parse", "--show-toplevel"))
        return (root.resolve() == path.resolve() and
                git(path, "rev-parse", "HEAD") == lock["commit"])
    except (OSError, subprocess.CalledProcessError):
        return False


def resolve_source(explicit=None, *, install=False, update=False):
    lock = pin()
    managed = STATE / "toolkit"
    chosen = configured_path(explicit, "PRINTTOOLKIT_ROOT", "toolkit")
    if chosen and not update:
        if not repo_valid(chosen, lock):
            raise ToolkitUnavailable(f"指定的 Toolkit 必须检出锁定提交 {lock['commit']}。")
        return chosen
    if not update:
        for candidate in (managed, ROOT.parent / "3DPrintToolkit"):
            if repo_valid(candidate, lock):
                return candidate
    if not install:
        raise ToolkitUnavailable("未找到锁定版本的 Toolkit。请运行 init，或用 PRINTTOOLKIT_ROOT 指定。")
    STATE.mkdir(exist_ok=True)
    try:
        if not managed.exists():
            subprocess.run(["git", "clone", "--no-checkout", lock["repository"], str(managed)], check=True)
        else:
            if (Path(git(managed, "rev-parse", "--show-toplevel")).resolve() != managed.resolve()
                    or git(managed, "remote", "get-url", "origin") != lock["repository"]):
                raise ToolkitUnavailable("本地托管目录与锁定的 Toolkit 仓库不一致。")
            if git(managed, "status", "--porcelain", "--untracked-files=no"):
                raise ToolkitUnavailable("本地托管 Toolkit 有未提交的改动，请保留或处理后再更新。")
        if update:
            subprocess.run(["git", "-C", str(managed), "fetch", "origin", lock["commit"]], check=True)
        subprocess.run(["git", "-C", str(managed), "checkout", "--detach", lock["commit"]], check=True)
    except (OSError, subprocess.CalledProcessError) as e:
        raise ToolkitUnavailable(f"无法检出锁定的 Toolkit。检查 Git、网络和仓库权限。{e}") from e
    if not repo_valid(managed, lock):
        raise ToolkitUnavailable("未能校验托管 Toolkit 的提交。")
    return managed


def check_python(python, lock):
    try:
        version = capture([
            python, "-I", "-c",
            "from importlib.metadata import version; print(version('3dprinttoolkit'))",
        ]).stdout.decode().strip()
        help_text = capture([python, "-I", "-m", "printtoolkit", "--help"]).stdout.decode()
    except (OSError, subprocess.CalledProcessError) as e:
        raise ToolkitUnavailable("Toolkit Python 环境不可用，请运行 init。") from e
    required = ("doctor", "inspect", "prepare", "run", "validate", "reslice")
    if version != lock["version"] or any(not re.search(rf"\b{cmd}\b", help_text) for cmd in required):
        raise ToolkitUnavailable("Toolkit 版本或 CLI 接口与锁记录不兼容。")


@contextmanager
def installation_lock():
    STATE.mkdir(exist_ok=True)
    with (STATE / "install.lock").open("a+b") as stream:
        stream.seek(0)
        if os.name == "nt":
            import msvcrt

            msvcrt.locking(stream.fileno(), msvcrt.LK_LOCK, 1)
        else:
            import fcntl

            fcntl.flock(stream.fileno(), fcntl.LOCK_EX)
        yield


def interpreter(explicit=None, *, install=False, update=False):
    with installation_lock() if install else nullcontext():
        return initialize(explicit, install=install, update=update)


def initialize(explicit, *, install, update):
    source = resolve_source(explicit, install=install, update=update)
    lock = pin()
    env = STATE / ("venv-" + lock["commit"][:12])
    python = env / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
    marker = env / "print-toolkit.lock.json"
    try:
        if json.loads(marker.read_text(encoding="utf-8")) == lock:
            check_python(python, lock)
            return python, source
    except (OSError, ValueError, ToolkitUnavailable):
        pass
    if not install:
        raise ToolkitUnavailable("尚未初始化锁定版本的 Toolkit Python 环境。请运行 init。")
    STATE.mkdir(exist_ok=True)
    try:
        subprocess.run([sys.executable, "-m", "venv", str(env)], check=True)
        # Build from the pinned Git tree so installation never writes to the external checkout.
        with TemporaryDirectory(dir=STATE) as directory:
            scratch = Path(directory)
            archive = scratch / "source.zip"
            subprocess.run(["git", "-C", str(source), "archive", "--format=zip",
                            "-o", str(archive), lock["commit"]], check=True)
            with ZipFile(archive) as bundle:
                bundle.extractall(scratch / "source")
            subprocess.run([str(python), "-m", "pip", "install", "--force-reinstall",
                            str(scratch / "source")], check=True)
    except (OSError, subprocess.CalledProcessError) as e:
        raise ToolkitUnavailable(f"无法安装锁定的 Toolkit。{e}") from e
    check_python(python, lock)
    marker.write_text(json.dumps(lock, indent=2)+"\n", encoding="utf-8")
    return python, source
