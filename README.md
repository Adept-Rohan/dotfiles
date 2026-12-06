<div align="center">

# ✦ dotfiles

**i3 · polybar · rofi · picom · dunst · kitty · tmux · fish**

A complete, keyboard-driven i3 desktop for Ubuntu in one theme ([Catppuccin Mocha](https://catppuccin.com)).<br>
One command sets up a fresh machine.

![desktop](docs/screenshots/desktop.jpg)

</div>

## Install

On a fresh Ubuntu machine:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Adept-Rohan/dotfiles/main/bootstrap.sh)
```

The command installs git, clones this repo to `~/.dotfiles` and runs `install.sh`. Log out, pick **i3** at the login screen, and you're done.

## Highlights

|  |  |
|---|---|
| **Top bar** | Workspaces, a 12-hour clock, Wi-Fi, Bluetooth, battery and power, on one surface with a coloured border. Modules for hardware the machine doesn't have are left out. |
| **Wi-Fi menu** | Click the network on the bar or press `Alt+n`. It shows signal, band and security, and asks for the password when needed. |
| **Battery** | Green animation while charging, a level-coloured ramp with the time left on battery, and a blinking warning when low. A notification appears when you plug in or unplug. |
| **Notifications** | Rounded, with a progress bar and an accent colour for each app (volume, brightness, Wi-Fi, Bluetooth, battery). |
| **Animations** | picom 12 animations: windows fade and scale in, menus and notifications slide in. |
| **Terminal** | kitty starts tmux automatically. Every new terminal shows the welcome screen. The prompt is starship; zoxide, fzf, eza and bat are set up. |
| **Lock screen** | A blurred snapshot of your screen. When you type, one `*` appears per character. Locks on idle and on suspend. |
| **Wallpaper** | A galaxy generated in the theme colours, with a script to make your own. |
| **Cheatsheet** | `Alt+F1` lists every keybinding and lets you search them. It's built from the i3 config, so it's always up to date. |

## Screenshots

<table>
  <tr>
    <td colspan="2"><img src="docs/screenshots/terminal.jpg" alt="terminal with welcome screen"><p align="center"><sub>Welcome screen: fastfetch with custom art inside tmux</sub></p></td>
  </tr>
  <tr>
    <td colspan="2"><img src="docs/screenshots/tiling.jpg" alt="tiled terminals and a notification"><p align="center"><sub>Tiling with gaps, plus a charging notification</sub></p></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/wifi.jpg" alt="wifi menu"><p align="center"><sub>Wi-Fi: <code>Alt+n</code> or click the bar</sub></p></td>
    <td width="50%"><img src="docs/screenshots/launcher.jpg" alt="app launcher"><p align="center"><sub>Launcher: <code>Alt+Space</code></sub></p></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/keybinds.jpg" alt="keybinding cheatsheet"><p align="center"><sub>Keybinding cheatsheet: <code>Alt+F1</code></sub></p></td>
    <td width="50%"><img src="docs/screenshots/powermenu.jpg" alt="power menu"><p align="center"><sub>Power menu: <code>Alt+Esc</code> or the bar's power icon</sub></p></td>
  </tr>
  <tr>
    <td colspan="2"><img src="docs/screenshots/lock.jpg" alt="lock screen"><p align="center"><sub>Lock screen: <code>Alt+Shift+x</code>, on idle, or on suspend</sub></p></td>
  </tr>
</table>

## Keys

`Alt` is the mod key. `Alt+F1` shows the full list; these are the main ones.

| Keys | Action |
|---|---|
| `Alt+Enter` · `` Alt+` `` | terminal · dropdown terminal |
| `Alt+Space` · `Alt+o` · `Alt+d` | apps · open windows · run a command |
| `Alt+n` · `Alt+Shift+n` · `Alt+Shift+a` | Wi-Fi · Bluetooth · sound output |
| `Alt+.` · `Alt+Shift+v` | emoji picker · clipboard history |
| `Alt+Esc` · `Alt+Shift+x` | power menu · lock |
| `Alt+j k l ;` | move focus (add `Shift` to move the window) |
| `Alt+1…9` | switch workspace (add `Shift` to send the window there) |
| `Alt+-` · `Alt+Shift+-` | scratchpad: show · send |
| `Alt+Shift+g` | gaps on/off |
| `Alt+Shift+s` · `Print` | screenshot |

**tmux** (prefix `Ctrl+a`)

| Keys | Action |
|---|---|
| `o` | pick a session or any zoxide directory |
| `S` | jump to the last session |
| `g` | popup shell |
| `\|` · `-` | split side by side · split top and bottom |

**fish**

| Keys | Action |
|---|---|
| `z <dir>` · `zi` | jump to a directory · pick one from a list |
| `Ctrl+r` · `Ctrl+t` · `Alt+c` | fzf: history · files · directories |
| `ff` | show the welcome screen again |
| `dots` | cd into this repo |

## How it works

```
bootstrap.sh     clone (or pull) the repo, then run install.sh
install.sh       idempotent installer
packages.txt     apt packages, one per line
config/          mirrors ~/.config: i3, polybar, rofi, kitty, tmux, fish, picom,
                 dunst, fastfetch, gtk-3.0, starship.toml
wallpapers/      the bundled wallpaper
tools/           make-wallpaper.py
docs/            README screenshots
```

Each file in `config/` is **symlinked** to the same path under `~/.config/`. Anything already at that path is moved to `~/.dotfiles-backup/<timestamp>/` first. Because they are links, editing `~/.config/i3/config` edits the repo. Commit, push, and run `git pull` on your other machines.

| Command | What it does |
|---|---|
| `./install.sh` | apt packages, Nerd Font, tmux plugins, symlinks, fish as the login shell |
| `./install.sh --links` | only re-create the symlinks (after adding a file to `config/`) |
| `./install.sh --no-apt` | everything except apt |

The installer is safe to run again: packages that are already installed and links that already exist are skipped.

## Customise

- **Wallpaper:** put images in `~/Pictures/Wallpapers` and a random one is used at each login. To generate a new galaxy, pass any seed:
  ```bash
  python3 tools/make-wallpaper.py wallpapers/galaxy.jpg 7
  ```
- **Colours:** the palette is defined at the top of `config/polybar/config.ini`, `config/rofi/theme.rasi`, `config/dunst/dunstrc` and `config/kitty/theme.conf`.
- **Welcome art:** edit `config/fastfetch/logo.txt`.
- **Bar modules:** `config/polybar/launch.sh` picks the right-hand modules. It detects the battery, backlight and Wi-Fi interface on each machine.

## Troubleshooting

<details>
<summary><b>apt update fails during install</b></summary>

A broken third-party PPA makes `apt update` fail. The installer warns and carries on. Remove the PPA from `/etc/apt/sources.list.d/` and run `./install.sh` again.
</details>

<details>
<summary><b>Lock screen uses plain i3lock</b></summary>

The styled lock screen needs XSecureLock: `sudo apt install xsecurelock mpv`. Without it, `lock.sh` falls back to i3lock.
</details>

<details>
<summary><b>Icons show as boxes</b></summary>

The JetBrainsMono Nerd Font didn't install. Run `./install.sh --no-apt` and then `fc-cache -f`.
</details>

<details>
<summary><b>Changes don't show up</b></summary>

`Alt+Shift+r` restarts i3, which also restarts the bar and wallpaper. For picom or dunst, run `pkill picom; picom -b` or `pkill dunst` (dunst starts again on the next notification).
</details>

## Credits

[Catppuccin](https://catppuccin.com) for the palette · [Nerd Fonts](https://www.nerdfonts.com) for JetBrainsMono · [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) icons · [catppuccin/tmux](https://github.com/catppuccin/tmux) · [XSecureLock](https://github.com/google/xsecurelock)
