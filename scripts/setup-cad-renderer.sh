#!/usr/bin/env bash
set -euo pipefail

directory="${1:?Pass the renderer installation directory}"
tag=openscad-2026.11-RC1
asset=OpenSCAD-2026.11-RC1-x86_64.AppImage
checksum=da0af79fc39b76f6e754c91b9a361d2b91658ea5af4d938e23e060368ec929e3
mkdir -p "$directory/bin"
cd "$directory"
curl --fail --silent --show-error --location --retry 3 \
    "https://github.com/openscad/openscad/releases/download/$tag/$asset" -o "$asset"
printf '%s  %s\n' "$checksum" "$asset" | sha256sum --check
chmod +x "$asset"
./"$asset" --appimage-extract >/dev/null

cat > bin/openscad <<'SH'
#!/usr/bin/env bash
set -euo pipefail
directory="$(cd -- "$(dirname -- "$0")/.." && pwd)"
if [[ "${1:-}" == --version ]]; then
    /usr/bin/openscad --version
    "$directory/squashfs-root/AppRun" --backend Manifold --version
    exit
fi
source_file="${!#}"
case "/$source_file" in
    */model-004-rk3566-gateball/*|*/model-005-blender-gear/005-b-disc/*|*/model-006-forklift/*|*/model-007-reach-stacker/*|*.csg)
        exec "$directory/squashfs-root/AppRun" --backend Manifold "$@"
        ;;
    */model-003-xiaozhi-robot/003-a-standard/openscad/retro-desktop.scad)
        # CGAL 2021.01 emits degenerate facets on the lid grille after the
        # locating holes shrink. The lid's Manifold STL passes strict validation.
        for arg in "$@"; do
            if [[ "$arg" == 'part="lid"' ]]; then
                exec "$directory/squashfs-root/AppRun" --backend Manifold "$@"
            fi
        done
        ;;
esac
exec /usr/bin/openscad "$@"
SH
chmod +x bin/openscad
