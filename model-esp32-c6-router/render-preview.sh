#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
mkdir -p output/pages
cp site/index.html site/viewer.js openscad/esp32-c6-devkitc-1-case.scad output/pages/
for view in layout assembled; do
  openscad --export-format binstl -D "part=\"$view\"" \
    -o "$PWD/output/pages/$view.stl" "$PWD/openscad/esp32-c6-devkitc-1-case.scad"
done
openscad --export-format binstl -p ../model-esp32-gateway/openscad/parameters.json -P Demo \
  -o output/pages/gateway.stl ../model-esp32-gateway/openscad/enclosure.scad
for part in head body; do
  openscad --export-format binstl -o "output/pages/xiaozhi-$part.stl" "../model-xiaozhi-robot/openscad/$part.scad"
done
version=${GITHUB_SHA:-local}
sed "s/BUILD_VERSION/$version/g" site/index.html > output/pages/index.html
printf '%s\n' "$version" > output/pages/revision.txt
