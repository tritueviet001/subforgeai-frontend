#!/usr/bin/env bash
set -euo pipefail

has_command() {
  command -v "$1" >/dev/null 2>&1
}

if ! has_command uvx; then
  if has_command brew; then
    echo "Installing uv with Homebrew..."
    brew install uv
  else
    echo "Installing uv with the official installer..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
  fi
fi

if ! has_command ffmpeg; then
  if has_command brew; then
    echo "Installing ffmpeg with Homebrew..."
    brew install ffmpeg
  else
    echo "Homebrew is required to install ffmpeg automatically on macOS."
    echo "Install Homebrew from https://brew.sh, then rerun this script."
    exit 1
  fi
fi

echo "Checking yt-dlp through uvx..."
uvx yt-dlp --version
echo "Checking ffmpeg..."
ffmpeg -version | head -n 1
echo "URL import tools are ready."
