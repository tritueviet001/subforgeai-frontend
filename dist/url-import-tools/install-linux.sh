#!/usr/bin/env bash
set -euo pipefail

has_command() {
  command -v "$1" >/dev/null 2>&1
}

if ! has_command uvx; then
  echo "Installing uv with the official installer..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

if ! has_command ffmpeg; then
  if has_command apt-get; then
    sudo apt-get update
    sudo apt-get install -y ffmpeg
  elif has_command dnf; then
    sudo dnf install -y ffmpeg
  elif has_command pacman; then
    sudo pacman -Sy --noconfirm ffmpeg
  elif has_command zypper; then
    sudo zypper install -y ffmpeg
  elif has_command apk; then
    sudo apk add ffmpeg
  else
    echo "Could not find a supported package manager for ffmpeg."
    echo "Install ffmpeg manually, then rerun this script."
    exit 1
  fi
fi

echo "Checking yt-dlp through uvx..."
uvx yt-dlp --version
echo "Checking ffmpeg..."
ffmpeg -version | head -n 1
echo "URL import tools are ready."
