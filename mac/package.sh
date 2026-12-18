#!/bin/bash
# Maintainer build on macOS with Command Line Tools installed.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Library/Developer/CommandLineTools}"
export PATH="$DEVELOPER_DIR/usr/bin:/usr/bin:/bin"
dest="$PWD/dist"
app="$out/OpenCoreLab.app"
res="$app/Contents/Resources"
mkdir -p "$dest" "$res" "$app/Contents/MacOS" "$out/Logo.iconset"
for arch in x86_64 arm64; do
  swiftc -swift-version 5 -sdk "$(xcrun --sdk macosx --show-sdk-path)" -target "$arch-apple-macos12" -O mac/main.swift -o "$out/$arch"
done
lipo -create "$out/x86_64" "$out/arm64" -output "$app/Contents/MacOS/OpenCoreLab"
cp mac/Info.plist "$app/Contents/"
for n in 16 32 128 256 512; do
  for scale in 1 2; do
    suffix=""; if [ "$scale" = 2 ]; then suffix="@2x"; fi
    size=$((n*scale))
    sips -s format png -z "$size" "$size" docs/mark.svg --out "$out/Logo.iconset/icon_${n}x${n}${suffix}.png" >/dev/null
  done
done
iconutil -c icns "$out/Logo.iconset" -o "$res/Logo.icns"
cp kit/sources.json "$res/"
# The two rebuilt AMLs retain the reference payloads but have new headers.
grep -vE '  OC/ACPI/SSDT-(GPI0|dGPU-Off)\.aml$' kit/reference.sha256 > "$res/reference.sha256"
(cd kit/EFI && shasum -a 256 OC/ACPI/SSDT-GPI0.aml OC/ACPI/SSDT-dGPU-Off.aml) >> "$res/reference.sha256"
(cd kit && find EFI -type f ! -name '*.dsl' ! -name '.*' | LC_ALL=C sort | zip -Xq "$res/template.zip" -@)
codesign --force --sign - --timestamp=none "$app"
codesign --verify --deep --strict "$app"
mkdir "$out/Release"
mv "$app" "$out/Release/"
cp kit/*LICENSE.txt kit/RIGHTS.md mac/Guide.txt "$out/Release/"
cd "$dest"
file=OpenCoreLab-Victus-1.2.zip
ditto -c -k --norsrc --noextattr --noqtn "$out/Release" "$file"
shasum -a 256 "$file" > "$file.sha256"
