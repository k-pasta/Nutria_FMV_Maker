#!/usr/bin/env bash
# Sets up Ubuntu 24.04 (WSL2 or a real machine) to build and run Nutria FMV for Linux.
#
# usage, from inside Ubuntu:
#   sudo bash linux_dev_setup.sh packages   # the build tools and the libraries the apps use
#   bash linux_dev_setup.sh                 # Flutter, and the Maker and Player cloned in ~/nutria
#
# The repositories are cloned from the Windows checkouts (NUTRIA_WINDOWS, by default
# /mnt/c/dev/nutria) rather than built in place: a `flutter pub get` from Linux would
# rewrite .dart_tool with Linux paths and break the Windows side, and building on
# Linux's own disk is much faster. `git pull` in ~/nutria/<repo> brings in what was
# committed on Windows.
set -euo pipefail

FLUTTER_VERSION=3.50.0 # the same as the GitHub workflows
NUTRIA_WINDOWS="${NUTRIA_WINDOWS:-/mnt/c/dev/nutria}"

if [ "${1:-}" = packages ]; then
  if [ "$(id -u)" -ne 0 ]; then
    echo "Run it with sudo: sudo bash $0 packages" >&2
    exit 1
  fi
  apt-get update
  # As the Release workflow's Linux job, plus what Flutter itself needs.
  apt-get install -y \
    git curl unzip xz-utils zip \
    clang g++ cmake ninja-build pkg-config libgtk-3-dev libstdc++-14-dev \
    libmpv-dev libepoxy-dev libjpeg-dev \
    libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libtag1-dev \
    fonts-noto-core
  exit 0
fi

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this part as yourself, not with sudo." >&2
  exit 1
fi

if [ ! -d "$HOME/flutter" ]; then
  git clone --depth 1 -b "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$HOME/flutter"
fi
if ! grep -q 'flutter/bin' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/flutter/bin:$PATH"' >> "$HOME/.bashrc"
fi
export PATH="$HOME/flutter/bin:$PATH"
flutter config --no-analytics --enable-linux-desktop >/dev/null
flutter precache --linux

mkdir -p "$HOME/nutria"
for repo in maker player; do
  if [ ! -d "$HOME/nutria/$repo" ]; then
    # The Windows checkout belongs to another user as far as Linux's git can tell.
    git config --global --add safe.directory "$NUTRIA_WINDOWS/$repo/.git"
    git config --global --add safe.directory "$NUTRIA_WINDOWS/$repo"
    git clone "$NUTRIA_WINDOWS/$repo" "$HOME/nutria/$repo"
  fi
done

echo
echo "Ready. Build and run, for example:"
echo "  cd ~/nutria/maker/nutria_fmv_maker && flutter build linux --release && build/linux/x64/release/bundle/nutria_fmv_maker"
echo "  cd ~/nutria/player && flutter build linux --release && build/linux/x64/release/bundle/nutria_fmv_player"
