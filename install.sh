#!/usr/bin/env bash
# install.sh — set up this i3 desktop on Ubuntu. Safe to run again at any time.
#
#   ./install.sh              everything: packages, fonts, plugins, links
#   ./install.sh --links      only (re)create the config symlinks
#   ./install.sh --no-apt     skip apt (e.g. no sudo)
#
# Existing configs that would be replaced are moved to ~/.dotfiles-backup/<timestamp>/.

set -euo pipefail

DOTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
DO_APT=1 DO_EXTRAS=1
for arg in "$@"; do
  case "$arg" in
    --links)  DO_APT=0; DO_EXTRAS=0 ;;
    --no-apt) DO_APT=0 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done

c_mauve=$'\e[38;2;203;166;247m' c_green=$'\e[38;2;166;227;161m' c_yellow=$'\e[38;2;249;226;175m' c_off=$'\e[0m'
step() { printf '\n%s==>%s %s\n' "$c_mauve" "$c_off" "$*"; }
ok()   { printf '  %s✓%s %s\n' "$c_green" "$c_off" "$*"; }
warn() { printf '  %s!%s %s\n' "$c_yellow" "$c_off" "$*"; }

# ── 1. apt packages ───────────────────────────────────────────────
if [ "$DO_APT" = 1 ]; then
  step "Installing apt packages"
  # a single broken third-party repo (old PPA) must not stop the whole install
  if ! sudo apt-get update -qq; then
    warn "apt update reported errors (usually an outdated PPA, see above); continuing"
    warn "list them with: grep -l . /etc/apt/sources.list.d/*"
  fi
  sudo apt-get install -y -qq software-properties-common >/dev/null
  sudo add-apt-repository -y universe >/dev/null 2>&1 || true
  mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$DOTS/packages.txt")
  # install what exists in this Ubuntu release; report anything missing instead of failing
  available=() missing=()
  for p in "${pkgs[@]}"; do
    if apt-cache show "$p" >/dev/null 2>&1; then available+=("$p"); else missing+=("$p"); fi
  done
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${available[@]}"
  ok "${#available[@]} packages installed"
  if [ "${#missing[@]}" -gt 0 ]; then warn "not in this release's repos: ${missing[*]}"; fi
fi

# ── 2. fonts, plugins, small fixes ────────────────────────────────
if [ "$DO_EXTRAS" = 1 ]; then
  step "Fonts"
  if fc-list | grep -qi 'JetBrainsMono Nerd Font'; then
    ok "JetBrainsMono Nerd Font already installed"
  else
    fontdir="$HOME/.local/share/fonts/JetBrainsMonoNerd"
    mkdir -p "$fontdir"
    curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz |
      tar -xJ -C "$fontdir"
    fc-cache -f >/dev/null
    ok "JetBrainsMono Nerd Font installed"
  fi

  step "tmux plugins"
  if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
    git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  fi
  if [ ! -d "$HOME/.config/tmux/plugins/catppuccin/tmux" ]; then
    mkdir -p "$HOME/.config/tmux/plugins/catppuccin"
    git clone -q --depth 1 https://github.com/catppuccin/tmux "$HOME/.config/tmux/plugins/catppuccin/tmux"
  fi
  ok "tpm + catppuccin present"

  step "Ubuntu name fixes"
  mkdir -p "$HOME/.local/bin"
  if command -v batcat >/dev/null; then ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"; fi
  if command -v fdfind >/dev/null; then ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"; fi
  ok "bat / fd available under their usual names"
fi

# ── 3. symlinks ───────────────────────────────────────────────────
step "Linking configs"
link() {  # link <source in repo> <target path>
  local src="$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
    mv "$dst" "$BACKUP/${dst#$HOME/}"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  ok "${dst/#"$HOME"/\~}"
}

# each file under config/ is linked individually, so apps can keep writing
# their own state files (fish_variables, plugins, ...) next to them
while IFS= read -r -d '' f; do
  link "$f" "$HOME/.config/${f#$DOTS/config/}"
done < <(find "$DOTS/config" -type f -print0)

link "$DOTS/wallpapers" "$HOME/.local/share/wallpapers"

# ~/.tmux.conf takes priority over ~/.config/tmux/tmux.conf, so move an old one away
if [ -e "$HOME/.tmux.conf" ] && [ ! -L "$HOME/.tmux.conf" ]; then
  mkdir -p "$BACKUP"; mv "$HOME/.tmux.conf" "$BACKUP/.tmux.conf"; ok "old ~/.tmux.conf moved to backup"
fi

find "$DOTS/config" -name '*.sh' -exec chmod +x {} +
if [ -d "$BACKUP" ]; then warn "previous configs saved in ${BACKUP/#"$HOME"/\~}"; fi

# ── 4. finishing touches ──────────────────────────────────────────
if [ "$DO_EXTRAS" = 1 ]; then
  step "Finishing"
  if [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; then
    tmux start-server \; source-file "$HOME/.config/tmux/tmux.conf" 2>/dev/null || true
    "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null 2>&1 && ok "tmux plugins installed" || warn "run prefix + I inside tmux to install plugins"
  fi
  if command -v gsettings >/dev/null; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' 2>/dev/null || true
  fi
  fish_path="$(command -v fish || true)"
  if [ -n "$fish_path" ] && [ "$(getent passwd "$USER" | cut -d: -f7)" != "$fish_path" ]; then
    chsh -s "$fish_path" && ok "login shell set to fish" || warn "could not change shell; run: chsh -s $fish_path"
  fi
  if pgrep -x i3 >/dev/null; then i3-msg -q reload && ok "i3 reloaded" || true; fi
fi

step "Done"
echo "  Log out and choose the i3 session at the login screen (gear icon), if you aren't in it already."
echo "  Inside i3: Alt+F1 shows every keybinding."
