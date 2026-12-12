"""Prepare the selected Codex Cloud checkout and test its real slicer."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

from print_job import invoke, normalized_version
from print_state import write_json
from print_toolkit import (STATE, ToolkitUnavailable, capture, configured_path, interpreter, pin,
                           process_env, resolve_source)


def setup(options):
    openscad = shutil.which(os.environ.get("OPENSCAD", "openscad"))
    details = {"toolkit": pin(), "openscad": None, "status": "pending_slice"}
    if openscad:
        cad = subprocess.run([openscad, "--version"], env=process_env(), check=True, timeout=30,
                             capture_output=True, text=True)
        details["openscad"] = (cad.stdout + cad.stderr).strip()
    try:
        source = resolve_source(install=True)
        python, _ = interpreter(source, install=True)
    except ToolkitUnavailable as error:
        return details | {"reason": str(error)}

    if options.prepare_only:
        return details | {"reason": "本环境配置为仅准备切片任务。"}

    studio = configured_path(None, "PRINTTOOLKIT_STUDIO", "studio")
    profiles = configured_path(None, "PRINTTOOLKIT_PROFILES", "profiles")
    if sys.platform == "linux" and not (studio and studio.is_file()):
        with TemporaryDirectory(dir=STATE) as temporary:
            scratch = Path(temporary)
            for name in ("install_studio_linux.py", "studio-linux.lock.json"):
                payload = capture(["git", "-C", source, "show", f"{pin()['commit']}:scripts/{name}"],
                                  env=process_env()).stdout
                (scratch / name).write_bytes(payload)
            install = subprocess.run(
                [sys.executable, str(scratch / "install_studio_linux.py"), "--root", str(STATE / "studio")],
                check=False, capture_output=True, text=True, encoding="utf-8", env=process_env(), timeout=420,
            )
        if install.returncode:
            return details | {"reason": f"官方 Linux Studio 安装失败。{install.stderr.strip()}"}
        actual = json.loads(install.stdout)
        studio, profiles = Path(actual["studio"]), Path(actual["profiles"])

    flags = []
    for value, option in ((studio, "--studio"), (profiles, "--profiles")):
        if value:
            flags.extend([option, value])
    result = invoke(python, "doctor", "--probe", *flags, env=dict(process_env(), TMPDIR=str(STATE)))
    if result.returncode:
        return details | {"reason": "Bambu Studio 探针未通过。", "probe": result.stdout + result.stderr}
    probe = json.loads(result.stdout)
    if (sys.platform == "linux" and normalized_version(probe["slicer_version"])
            != normalized_version(pin()["bambu_version"])):
        return details | {"reason": f"Linux 实际引擎版本与锁定版本不一致。{probe['slicer_version']}"}
    if studio and profiles and studio.is_relative_to(STATE) and profiles.is_relative_to(STATE):
        write_json(STATE / "studio.json", {"studio": studio.relative_to(STATE).as_posix(),
                                          "profiles": profiles.relative_to(STATE).as_posix()})
    return details | {"status": "ready" if openscad else "cad_unavailable",
                      "slicer_version": probe["slicer_version"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare-only", action="store_true", help="skip Linux Studio setup")
    args = parser.parse_args()
    try:
        state = setup(args)
    except (OSError, KeyError, ValueError, subprocess.SubprocessError) as error:
        state = {"status": "pending_slice", "reason": str(error)}
    write_json(STATE / "cloud-setup.json", state)
    print(json.dumps(state, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
