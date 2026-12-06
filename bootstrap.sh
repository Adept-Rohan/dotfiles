#!/usr/bin/env bash
# bootstrap.sh — the one command for a fresh Ubuntu machine:
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/Adept-Rohan/dotfiles/main/bootstrap.sh)
#
# Clones (or updates) the repo into ~/.dotfiles and runs install.sh.
set -euo pipefail

REPO="${DOTFILES_REPO:-https://github.com/Adept-Rohan/dotfiles.git}"
DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

command -v git >/dev/null || { sudo apt-get update -qq && sudo apt-get install -y -qq git; }

if [ -d "$DIR/.git" ]; then
  git -C "$DIR" pull --ff-only
else
  git clone --depth 1 "$REPO" "$DIR"
fi

exec "$DIR/install.sh" "$@"
