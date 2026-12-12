#!/usr/bin/env bash
set -euo pipefail
repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo"
if [[ "${1:-}" == "--system-deps" ]]; then
    . /etc/os-release
    case "$VERSION_ID" in
        24.04) gui=(libgtk-3-0t64 libwebkit2gtk-4.1-0) ;;
        22.04) gui=(libgtk-3-0 libwebkit2gtk-4.0-37) ;;
        *) echo 'Use Ubuntu 22.04 or 24.04 with --system-deps.' >&2; exit 2 ;;
    esac
    admin=()
    if [[ "$(id -u)" != 0 ]]; then admin=(sudo -n); fi
    "${admin[@]}" apt-get update
    "${admin[@]}" apt-get install -y git python3-venv openscad xvfb xauth libglu1-mesa libgl1 libnss3 "${gui[@]}"
    shift
fi
python3 tools/cloud_setup.py "$@"
