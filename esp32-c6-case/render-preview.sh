#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
mkdir -p output/pages
cp site/index.html site/viewer.js esp32-c6-devkitc-1-case.scad output/pages/
for view in layout assembled; do
  openscad --export-format binstl -D "part=\"$view\"" \
    -o "$PWD/output/pages/$view.stl" "$PWD/esp32-c6-devkitc-1-case.scad"
done
openscad --export-format binstl -p ../esp32-gateway/parameters.json -P Demo \
  -o output/pages/gateway.stl ../esp32-gateway/enclosure.scad
for part in head body; do
  openscad --export-format binstl -o "output/pages/xiaozhi-$part.stl" "../xiaozhi-robot/$part.scad"
done
version=${GITHUB_SHA:-local}
sed "s/BUILD_VERSION/$version/g" site/index.html > output/pages/index.html
printf '%s\n' "$version" > output/pages/revision.txt
