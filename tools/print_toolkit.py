"""Locate and install the pinned external print toolkit."""

from contextlib import contextmanager, nullcontext
import base64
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
    lock = json.loads(LOCK.read_text(encoding="utf-8"))
    if (not re.fullmatch(r"https://github\.com/[\w.-]+/[\w.-]+\.git", lock["repository"])
            or not re.fullmatch(r"[a-f0-9]{40}", lock["commit"])):
        raise ToolkitUnavailable("Toolkit 锁文件需要 GitHub HTTPS 仓库和完整提交 SHA。")
    return lock


def capture(args, **kwargs):
    return subprocess.run([str(a) for a in args], check=True, capture_output=True, **kwargs)


def git(root, *args):
    return capture(["git", "-C", root, *args]).stdout.decode("utf-8").strip()


def local_config():
    path = ROOT / ".printtoolkit.local.json"
    return json.loads(path.read_text(encoding="utf-8-sig")) if path.is_file() else {}


def configured_path(explicit, variable, setting):
    candidate = explicit or os.environ.get(variable) or local_config().get(setting)
    if not candidate and setting in {"studio", "profiles"}:
        locator = STATE / "studio.json"
        if locator.is_file():
            candidate = STATE / json.loads(locator.read_text(encoding="utf-8"))[setting]
    if not candidate:
        return None
    path = ROOT / Path(candidate).expanduser()
    return path.absolute() if setting == "studio" else path.resolve()


def process_env():
    environment = os.environ.copy()
    environment.pop("PRINTTOOLKIT_READ_TOKEN", None)
    return environment


def fetch_env(repository):
    environment = process_env() | {"GIT_TERMINAL_PROMPT": "0", "GCM_INTERACTIVE": "Never"}
    if token := os.environ.get("PRINTTOOLKIT_READ_TOKEN"):
        index = int(environment.get("GIT_CONFIG_COUNT", "0"))
        auth = base64.b64encode(("x-access-token:" + token).encode()).decode()
        environment.update({
            "GIT_CONFIG_COUNT": str(index + 1),
            f"GIT_CONFIG_KEY_{index}": f"http.{repository}.extraheader",
            f"GIT_CONFIG_VALUE_{index}": f"AUTHORIZATION: basic {auth}",
        })
    return environment


def repo_valid(path, lock):
    try:
        root = Path(git(path, "rev-parse", "--show-toplevel"))
        return (root.resolve() == path.resolve() and
                git(path, "rev-parse", "--verify", lock["commit"] + "^{commit}") == lock["commit"])
    except (OSError, subprocess.CalledProcessError):
        return False


def resolve_source(explicit=None, *, install=False, update=False):
    lock = pin()
    managed = STATE / "toolkit"
    chosen = configured_path(explicit, "PRINTTOOLKIT_ROOT", "toolkit")
    if chosen and not update:
        if repo_valid(chosen, lock):
            return chosen
        if not install:
            raise ToolkitUnavailable(f"指定的 Toolkit 没有锁定提交 {lock['commit']}。")
    if not update:
        for candidate in (managed, ROOT.parent / "3DPrintToolkit"):
            if repo_valid(candidate, lock):
                return candidate
    if not install:
        raise ToolkitUnavailable("未找到锁定版本的 Toolkit。请运行 init，或用 PRINTTOOLKIT_ROOT 指定。")
    STATE.mkdir(exist_ok=True)
    env = fetch_env(lock["repository"])
    try:
        if not managed.exists():
            capture(["git", "init", managed], env=process_env())
            capture(["git", "-C", managed, "remote", "add", "origin", lock["repository"]],
                    env=process_env())
        else:
            if (Path(git(managed, "rev-parse", "--show-toplevel")).resolve() != managed.resolve()
                    or git(managed, "remote", "get-url", "origin") != lock["repository"]):
                raise ToolkitUnavailable("本地托管目录与锁定的 Toolkit 仓库不一致。")
            if git(managed, "status", "--porcelain", "--untracked-files=no"):
                raise ToolkitUnavailable("本地托管 Toolkit 有未提交的改动，请保留或处理后再更新。")
        capture(["git", "-C", managed, "fetch", "--depth=1", "origin", lock["commit"]],
                env=env, timeout=120)
        capture(["git", "-C", managed, "checkout", "--detach", lock["commit"]], env=process_env())
    except (OSError, subprocess.SubprocessError) as e:
        raise ToolkitUnavailable("无法检出锁定的 Toolkit。请连接私有仓库或提供只读访问权限。") from e
    if not repo_valid(managed, lock) or git(managed, "rev-parse", "HEAD") != lock["commit"]:
        raise ToolkitUnavailable("未能校验托管 Toolkit 的提交。")
    return managed


def check_python(python, lock):
    try:
        version = capture([
            python, "-I", "-c",
            "from importlib.metadata import version; print(version('3dprinttoolkit'))",
        ], env=process_env()).stdout.decode().strip()
        help_text = capture([python, "-I", "-m", "printtoolkit", "--help"],
                            env=process_env()).stdout.decode()
    except (OSError, subprocess.CalledProcessError) as e:
        raise ToolkitUnavailable("Toolkit Python 环境不可用，请运行 init。") from e
    required = ("doctor", "inspect", "prepare", "run", "validate", "reslice")
    if version != lock["version"] or any(not re.search(rf"\b{cmd}\b", help_text) for cmd in required):
        raise ToolkitUnavailable("Toolkit 版本或 CLI 接口与锁记录不兼容。")


@contextmanager
def file_lock(path):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a+b") as stream:
        stream.seek(0)
        if os.name == "nt":
            import msvcrt

            msvcrt.locking(stream.fileno(), msvcrt.LK_LOCK, 1)
        else:
            import fcntl

            fcntl.flock(stream.fileno(), fcntl.LOCK_EX)
        yield


def interpreter(explicit=None, *, install=False, update=False):
    with file_lock(STATE / "install.lock") if install else nullcontext():
        return initialize(explicit, install=install, update=update)


def initialize(explicit, *, install, update):
    lock = pin()
    env = STATE / ("venv-" + lock["commit"][:12])
    python = env / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
    marker = env / "print-toolkit.lock.json"
    chosen = configured_path(explicit, "PRINTTOOLKIT_ROOT", "toolkit")
    source = resolve_source(chosen, install=install, update=True) if update else None
    try:
        if json.loads(marker.read_text(encoding="utf-8")) == lock:
            check_python(python, lock)
            return python, source or (chosen if chosen and repo_valid(chosen, lock) else env)
    except (OSError, ValueError, ToolkitUnavailable):
        pass
    if not install:
        raise ToolkitUnavailable("尚未初始化锁定版本的 Toolkit Python 环境。请运行 init。")
    source = source or resolve_source(chosen, install=True)
    STATE.mkdir(exist_ok=True)
    try:
        subprocess.run([sys.executable, "-m", "venv", str(env)], check=True, env=process_env())
        # Build from the pinned Git tree so installation never writes to the external checkout.
        with TemporaryDirectory(dir=STATE) as directory:
            scratch = Path(directory)
            archive = scratch / "source.zip"
            subprocess.run(["git", "-C", str(source), "archive", "--format=zip",
                            "-o", str(archive), lock["commit"]], check=True, env=process_env())
            with ZipFile(archive) as bundle:
                bundle.extractall(scratch / "source")
            subprocess.run([str(python), "-m", "pip", "install", "--force-reinstall",
                            str(scratch / "source")], check=True, env=process_env())
    except (OSError, subprocess.CalledProcessError) as e:
        raise ToolkitUnavailable(f"无法安装锁定的 Toolkit。{e}") from e
    check_python(python, lock)
    marker.write_text(json.dumps(lock, indent=2)+"\n", encoding="utf-8")
    return python, source
