#!/bin/zsh
set -euo pipefail

project_dir="${0:A:h:h}"
app_dir="$project_dir/.build/Timing.app"
contents_dir="$app_dir/Contents"
macos_dir="$contents_dir/MacOS"

cd "$project_dir"
"$project_dir/scripts/swift-safe" build -c release

if [[ "$app_dir" != "$project_dir/.build/Timing.app" ]]; then
  print -u2 -- "Refusing unexpected app path: $app_dir"
  exit 1
fi

rm -rf "$app_dir"
mkdir -p "$macos_dir"
install -m 755 ".build/release/Timing" "$macos_dir/Timing"
install -m 644 "Resources/Info.plist" "$contents_dir/Info.plist"
codesign --force --sign - "$app_dir"

print -r -- "$app_dir"
