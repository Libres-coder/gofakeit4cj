#!/usr/bin/env bash
# Download, verify (sha256) and extract a Cangjie SDK into ~/.local/cangjie-<channel>-<version>.
#
# Usage: bash scripts/install_sdk.sh [lts|sts]     (default: lts)
#   lts -> Cangjie 1.0.5 (LTS)
#   sts -> Cangjie 1.2.0 (STS)
#
# Supported hosts: Linux x86_64, Windows x86_64 (Git Bash / MSYS2).
# After installation activate the environment with:
#   source ~/.local/cangjie-<channel>-<version>/envsetup.sh
set -euo pipefail

DL_URL_TMPL="https://cangjie-lang.cn/v1/files/auth/downLoad?nsId=142267&fileName=%s&objectKey=%s"

LTS_VERSION="1.0.5"
STS_VERSION="1.2.0"
# Rows: <platform>|<archive>|<objectKey>|<sha256>
LTS_ROWS=(
  "linux-x64|cangjie-sdk-linux-x64-1.0.5.tar.gz|698acf46bd66ae22b62330b0|bacad84df8e0281c5395bab4c40e481e3ea6cc712eed5c953903b0d561a14562"
  "windows-x64|cangjie-sdk-windows-x64-1.0.5.zip|698acebfbd66ae22b62330af|08c6c1dd0de73396f63ac85085d635e79ce84fef98d330cb00869b4fc8f1cb2e"
)
STS_ROWS=(
  "linux-x64|cangjie-sdk-linux-x64-1.2.0.tar.gz|6ab1e26eece1f87ff5befa73|8c5fd944cd9cc51ee63d4a240e3ecc4f540345dae1468e8b47c927ecf2ba998f"
  "windows-x64|cangjie-sdk-windows-x64-1.2.0.zip|6ab1eafae4bd101f57762f5e|7bd5088ad56fb03c1214e73ea076de5ac08580cc419a8cbd46a524ee1ca250bf"
)

channel="${1:-lts}"
case "$channel" in
  lts|lt)  channel="lts"; version="$LTS_VERSION"; rows=("${LTS_ROWS[@]}") ;;
  sts|st)  channel="sts"; version="$STS_VERSION"; rows=("${STS_ROWS[@]}") ;;
  *) echo "usage: $0 [lts|sts]" >&2; exit 2 ;;
esac

case "$(uname -s)/$(uname -m)" in
  Linux/x86_64|Linux/amd64) platform="linux-x64" ;;
  MINGW*/*|MSYS*/*|CYGWIN*/*) platform="windows-x64" ;;
  *) echo "[error] unsupported platform: $(uname -s)/$(uname -m)" >&2; exit 1 ;;
esac

row=""
for r in "${rows[@]}"; do
  [ "${r%%|*}" = "$platform" ] && row="$r"
done
[ -n "$row" ] || { echo "[error] no $channel package for $platform" >&2; exit 1; }
IFS='|' read -r _ archive objkey sha <<< "$row"

dest="$HOME/.local/cangjie-$channel-$version"
if [ -f "$dest/envsetup.sh" ] || [ -x "$dest/tools/bin/cjpm" ] || [ -x "$dest/tools/bin/cjpm.exe" ]; then
  echo "[skip] $dest already installed"
  exit 0
fi

url="$(printf "$DL_URL_TMPL" "$archive" "$objkey")"
mkdir -p "$HOME/.local"
work="$(mktemp -d)"
tb="$work/$archive"
echo "[download] $channel $version ($platform): $archive"
curl -fL --retry 3 --connect-timeout 30 -o "$tb" "$url"

if command -v sha256sum >/dev/null 2>&1; then
  got="$(sha256sum "$tb" | awk '{print tolower($1)}')"
elif command -v shasum >/dev/null 2>&1; then
  got="$(shasum -a 256 "$tb" | awk '{print tolower($1)}')"
else
  echo "[error] no sha256sum/shasum available" >&2; exit 1
fi
if [ "$got" != "$sha" ]; then
  echo "[error] sha256 mismatch for $archive" >&2
  echo "  want: $sha" >&2
  echo "  got : $got" >&2
  exit 1
fi
echo "[verify] sha256 ok"

case "$archive" in
  *.tar.gz) tar -xzf "$tb" -C "$work" ;;
  *.zip)
    if command -v unzip >/dev/null 2>&1; then
      unzip -q "$tb" -d "$work"
    elif [ -x /c/Windows/System32/tar.exe ]; then
      /c/Windows/System32/tar.exe -xf "$tb" -C "$work"
    else
      echo "[error] unzip (or System32 tar.exe) is required to extract $archive" >&2; exit 1
    fi
    ;;
esac
rm -f "$tb"
top="$(find "$work" -mindepth 1 -maxdepth 1 -type d | head -1)"
[ -n "$top" ] || { echo "[error] archive has no top-level directory" >&2; exit 1; }
rm -rf "$dest"
mv "$top" "$dest"
rm -rf "$work"
echo "[ok] $channel $version -> $dest"
