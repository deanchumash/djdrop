#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bin_dir="$root/src-tauri/binaries"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT
mkdir -p "$bin_dir"

github_asset() {
  local repo="$1" pattern="$2"
  curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" |
    jq -r --arg pattern "$pattern" '.assets[] | select(.name | test($pattern; "i")) | .browser_download_url' |
    head -n 1
}

download() {
  local url="$1" destination="$2"
  test -n "$url" || { echo "No release asset matched for $destination" >&2; exit 1; }
  curl -fL --retry 3 "$url" -o "$destination"
}

echo "[1/5] Downloading yt-dlp..."
download "$(github_asset yt-dlp/yt-dlp '^yt-dlp_macos$')" "$bin_dir/yt-dlp"
chmod +x "$bin_dir/yt-dlp"

echo "[2/5] Installing arm64 ffmpeg + ffprobe..."
brew install ffmpeg
cp "$(brew --prefix ffmpeg)/bin/ffmpeg" "$bin_dir/ffmpeg"
cp "$(brew --prefix ffmpeg)/bin/ffprobe" "$bin_dir/ffprobe"
chmod +x "$bin_dir/ffmpeg" "$bin_dir/ffprobe"

echo "[3/5] Building arm64 spotDL..."
python3 -m venv "$tmp_dir/venv"
"$tmp_dir/venv/bin/python" -m pip install --quiet --upgrade pip
"$tmp_dir/venv/bin/python" -m pip install --quiet spotdl 'yt-dlp[default]' 'pyinstaller>=6.11.1,<7'
"$tmp_dir/venv/bin/python" -m PyInstaller --clean --onefile --name spotdl \
  --collect-all spotdl "$tmp_dir/venv/bin/spotdl"
cp "$root/dist/spotdl" "$bin_dir/spotdl"
rm -rf "$root/build" "$root/dist" "$root/spotdl.spec"
chmod +x "$bin_dir/spotdl"

echo "[4/5] Downloading arm64 Deno..."
download "$(github_asset denoland/deno '^deno-aarch64-apple-darwin\\.zip$')" "$tmp_dir/deno.zip"
unzip -oq "$tmp_dir/deno.zip" -d "$bin_dir"
chmod +x "$bin_dir/deno"

echo "[5/5] Downloading arm64 slskd..."
download "$(github_asset slskd/slskd 'osx-arm64\\.zip$')" "$tmp_dir/slskd.zip"
unzip -oq "$tmp_dir/slskd.zip" -d "$tmp_dir/slskd"
cp "$tmp_dir/slskd/slskd" "$bin_dir/slskd"
chmod +x "$bin_dir/slskd"

echo "Binaries written to $bin_dir"
