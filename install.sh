#!/bin/sh
# yumi-code installer: detects the platform, downloads the matching binary of the latest release, checks it against
# the release's SHA256SUMS, and installs it as yumi-code.
set -e

REPO="Yumi-Lab/Yumi-code-cli"
NAME="yumi-code"

OS=$(uname -s)
ARCH=$(uname -m)

case "$OS" in
  Linux)  os=linux ;;
  Darwin) os=darwin ;;
  MINGW*|MSYS*|CYGWIN*) os=windows ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

case "$ARCH" in
  x86_64|amd64)        arch=amd64 ;;
  aarch64|arm64)       arch=arm64 ;;
  armv7l|armv6l|armhf) arch=armhf ;;
  *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

if [ "$os" = "darwin" ] && [ "$arch" = "armhf" ]; then
  echo "Unsupported platform: $OS/$ARCH" >&2; exit 1
fi

asset="$NAME-$os-$arch"
if [ "$os" = "windows" ]; then
  if [ "$arch" != "amd64" ]; then echo "Unsupported platform: $OS/$ARCH" >&2; exit 1; fi
  asset="$NAME-windows-amd64.exe"
fi
base="https://github.com/$REPO/releases/latest/download"

tmp=$(mktemp)
sums=$(mktemp)
trap 'rm -f "$tmp" "$sums"' EXIT
echo "Downloading $asset ..."
curl -fsSL "$base/$asset" -o "$tmp"
curl -fsSL "$base/SHA256SUMS" -o "$sums"

want=$(awk -v a="$asset" '$2 == a { print $1 }' "$sums")
if command -v sha256sum >/dev/null 2>&1; then
  got=$(sha256sum "$tmp" | awk '{ print $1 }')
else
  got=$(shasum -a 256 "$tmp" | awk '{ print $1 }')
fi
if [ -z "$want" ] || [ "$want" != "$got" ]; then
  echo "Checksum mismatch for $asset (expected ${want:-none}, got $got): not installed." >&2
  exit 1
fi
chmod +x "$tmp"

dest="/usr/local/bin/$NAME"
if [ "$os" = "windows" ]; then
  dest="$HOME/bin/$NAME.exe"
  mkdir -p "$HOME/bin"
  mv "$tmp" "$dest"
  echo "Installed: $dest (experimental build - requires Git Bash or WSL)"
  "$dest" --version
  exit 0
fi
if [ -w "$(dirname "$dest")" ]; then
  mv "$tmp" "$dest"
elif [ -t 0 ] && command -v sudo >/dev/null 2>&1; then
  echo "Installing to $dest (sudo required)"
  sudo mv "$tmp" "$dest"
elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
  sudo mv "$tmp" "$dest"
else
  dest="$HOME/.local/bin/$NAME"
  mkdir -p "$(dirname "$dest")"
  mv "$tmp" "$dest"
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *)
      # The file the user's login shell reads, and the line that puts the folder on its PATH.
      line='export PATH="$HOME/.local/bin:$PATH"'
      case "${SHELL##*/}" in
        zsh) rc="$HOME/.zshrc" ;;
        bash) if [ "$os" = "darwin" ]; then rc="$HOME/.bash_profile"; else rc="$HOME/.bashrc"; fi ;;
        fish) rc="$HOME/.config/fish/config.fish"; line='fish_add_path $HOME/.local/bin' ;;
        *) rc="$HOME/.profile" ;;
      esac
      echo "$HOME/.local/bin is not in your PATH. Add it, then open a new terminal:"
      echo "  echo '$line' >> $rc"
      ;;
  esac
fi

echo "Installed: $dest"
"$dest" --version
