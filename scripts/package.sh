#!/bin/bash
# Builds dist/sharefit.zip for Apple silicon and Intel Macs, with its checksum.
set -euo pipefail
cd "$(dirname "$0")/.."
build=(swift build -c release --arch arm64 --arch x86_64)
"${build[@]}"
mkdir -p dist
rm -f dist/sharefit dist/sharefit.zip dist/sharefit.zip.sha256
cp "$("${build[@]}" --show-bin-path)/sharefit" dist/
cd dist
strip -x sharefit
codesign --force --sign - --identifier io.github.pmpfl.sharefit sharefit
for arch in arm64 x86_64; do
  [[ " $(lipo -archs sharefit) " == *" $arch "* ]] || { echo "missing $arch" >&2; exit 1; }
done
zip -q sharefit.zip sharefit
shasum -a 256 sharefit.zip > sharefit.zip.sha256
echo "dist/sharefit.zip: version $(./sharefit --version), $(lipo -archs sharefit)"
