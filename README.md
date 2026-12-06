# dotfiles — i3 · polybar · rofi · kitty · tmux · fish · zoxide

One theme (Catppuccin Mocha) across the whole desktop, for Ubuntu with i3 on X11.

## New machine — one command

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Adept-Rohan/dotfiles/main/bootstrap.sh)
```

This installs git, clones the repo to `~/.dotfiles`, and runs `install.sh`. Then log out and pick **i3** at the login screen.

## install.sh

| Command | What it does |
|---|---|
| `./install.sh` | apt packages, Nerd Font, tmux plugins, symlinks, fish as login shell |
| `./install.sh --links` | only re-create the symlinks (after adding a file to `config/`) |
| `./install.sh --no-apt` | everything except apt |

Every file in `config/` is symlinked to the same path under `~/.config/`. Anything already there goes to `~/.dotfiles-backup/<timestamp>/` first. Running the installer again is safe.

Because the files are symlinks, editing `~/.config/i3/config` edits the repo. Commit and push, then run `git pull` on the other machines.

## Keys (mod = Alt)

`Alt+F1` opens a searchable list of every binding. The main ones:

| Keys | Action |
|---|---|
| `Alt+Enter` / `` Alt+` `` | terminal / dropdown terminal |
| `Alt+Space` · `Alt+o` · `Alt+d` | apps · windows · run |
| `Alt+.` · `Alt+Shift+v` · `Alt+n` | emoji · clipboard · Wi-Fi |
| `Alt+Shift+n` · `Alt+Shift+a` | Bluetooth · sound output |
| `Alt+Esc` | power menu |
| `Alt+j k l ;` | focus (Shift = move) |
| `Alt+- ` / `Alt+Shift+-` | scratchpad show / send |
| `Alt+Shift+g` | gaps on/off |
| `Alt+Shift+s` / `Print` | screenshot |

tmux (prefix `Ctrl+a`): `o` picks a session or any zoxide directory, `S` jumps to the last session, `g` opens a popup shell, `|` and `-` split.

fish: `z <dir>` / `zi` (zoxide), `Ctrl+r` history, `Ctrl+t` files, `Alt+c` dirs (fzf). The first terminal after each login shows the welcome art; `ff` shows it again.

Bar: click Wi-Fi to pick a network (asks for the password), Bluetooth to connect devices, the power icon for lock / suspend / log out / reboot / shut down. Volume is on the keyboard keys (with an on-screen popup); `Alt+Shift+a` switches the output.

## Layout

```
bootstrap.sh     clone + run install.sh
install.sh       idempotent installer
packages.txt     apt packages
config/          mirrors ~/.config  (i3, polybar, rofi, kitty, tmux, fish, picom, dunst, gtk-3.0, starship.toml)
wallpapers/      default wallpaper (put your own in ~/Pictures/Wallpapers; a random one is picked)
```

Polybar detects battery, backlight and Wi-Fi when it starts. Those modules only appear on machines that have them.
