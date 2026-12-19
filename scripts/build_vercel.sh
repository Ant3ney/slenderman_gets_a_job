#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

version=4.7.2
template_dir="godot/export_templates/$version.stable"
if ! installed_version="$(godot --version 2>/dev/null)" ||
   [[ "$installed_version" != "$version.stable."* ||
      ! -s "${XDG_DATA_HOME:-$HOME/.local/share}/$template_dir/web_nothreads_release.zip" ]]; then
  if [[ "$(uname -s)/$(uname -m)" != Linux/x86_64 ]]; then
    printf 'Use the local Web export steps in README.md with Godot %s and its Web template.\n' "$version" >&2
    exit 1
  fi

  release="$version-stable"
  package="Godot_v$release"
  downloads="https://github.com/godotengine/godot-builds/releases/download/$release"
  mkdir -p .godot
  toolchain="$(mktemp -d "$PWD/.godot/vercel-tools.XXXXXXXX")"
  trap 'rm -rf -- "$toolchain"' EXIT
  export XDG_DATA_HOME="$toolchain/data"
  export PATH="$toolchain/bin:$PATH"
  mkdir -p "$toolchain/bin" "$XDG_DATA_HOME/$template_dir"

  download_release_asset() {
    local filename="$1" digest="$2"
    curl --fail --silent --show-error --location --retry 3 \
      --output "$toolchain/$filename" "$downloads/$filename"
    printf '%s  %s\n' "$digest" "$toolchain/$filename" | sha256sum --check
  }

  download_release_asset "${package}_linux.x86_64.zip" \
    cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4
  unzip -p "$toolchain/${package}_linux.x86_64.zip" "${package}_linux.x86_64" > "$toolchain/bin/godot"
  chmod +x "$toolchain/bin/godot"

  download_release_asset "${package}_export_templates.tpz" \
    f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011
  unzip -p "$toolchain/${package}_export_templates.tpz" templates/web_nothreads_release.zip \
    > "$XDG_DATA_HOME/$template_dir/web_nothreads_release.zip"
fi

public_host="${VERCEL_PROJECT_PRODUCTION_URL:-${VERCEL_URL:-}}"
if [[ -n "$public_host" ]]; then
  python3 scripts/export_web.py "https://$public_host/"
else
  godot --headless --path . --import
  mkdir -p builds/web
  godot --headless --path . --export-release Web "$PWD/builds/web/index.html"
fi

for artifact in index.html index.js index.pck index.wasm; do
  if [[ ! -s "builds/web/$artifact" ]]; then
    printf 'The Web export is missing %s.\n' "$artifact" >&2
    exit 1
  fi
done
