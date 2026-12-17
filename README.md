# endeavour-quickshell-daily

A smoky charcoal-plum and warm coral-rose **Hyprland + Quickshell** desktop setup built for **EndeavourOS (Arch Linux)**.

## Highlights

- **Top Bar (`Quickshell` `PanelWindow`)**:
  - Left dashboard toggle with EndeavourOS emblem, animated chevron, and live active window title (defaults to `"totally not hyprland"` on an empty desktop).
  - Centered Roman numeral workspaces (`I II III IV V VI` plus dynamic overflow) with click and scroll switching.
  - Right live MPRIS playback indicator (`Artist - Title`, click to play/pause, right/middle-click or scroll to skip), CPU/RAM usage sampled from `/proc`, and `dd.MM.yyyy HH:mm` clock.
- **Dashboard / Control Center (`PopupWindow` + `HyprlandFocusGrab`)**:
  - Profile card with circular avatar, `$USER`, OS name from `/etc/os-release`, live uptime, config button, and expandable power strip (`Lock`, `Sleep`, `Exit`, `Reboot`, `Power`) with two-click confirmation for destructive actions.
  - Now Playing card with right-aligned album art fading smoothly into the card surface, coral track title, compact controls, and bottom progress bar.
  - 2×2 quick toggles: **Night Light** (`hyprsunset`), **Do Not Disturb** (state file + optional `dunstctl`/`makoctl`/`swaync-client`), **Caffeine** (`systemd-inhibit` idle lock), and **Audio Mute** (`wpctl`).
  - Weather card with Open-Meteo (geocoding + IP fallback) and `wttr.in` fallback, disk caching, click-to-refresh, and custom multi-tone SVG illustrations (default city: `Baku`).
  - System Tray bar with a **custom dark cascading QML context menu** (`QsMenuOpener` + `QsMenuEntry`, up to 3 submenu levels, icons, separators, checkboxes, and radio buttons).
- **Lyrics Overlay**:
  - Subtle, click-through (`mask: Region {}`) bottom-center synced lyrics bar powered by LRCLIB with local caching and smooth fade-out when paused or unavailable.
- **Complete Hyprland 0.53+ Environment**:
  - Modular `config/hypr/conf.d/*` using modern `windowrule { ... }` / `layerrule { ... }` blocks and `hyprpaper` 0.8+ block syntax.
  - Matching `hyprlock`, `hypridle`, `kitty`, and `fuzzel` configs plus bundled `crimson-fissure.png` wallpaper and `avatar.png`.

## Quick Install (EndeavourOS)

```bash
git clone https://github.com/AyazQurbanov/endeavour-quickshell-daily.git
cd endeavour-quickshell-daily
./install.sh
./scripts/doctor.sh
```

Then select **Hyprland** from your display manager (or launch `start-hyprland` from a TTY).

### Installer Options

| Flag | Description |
| --- | --- |
| `--dry-run` | Print planned actions without modifying the system |
| `-y`, `--yes` | Run non-interactively (passes `--noconfirm` to `pacman`/`yay`) |
| `--skip-packages` | Deploy symlinks and assets only |
| `--git-quickshell` | Install `quickshell-git` from AUR instead of `extra/quickshell` |
| `--city <name>` | Override weather city in `~/.config/quickshell/config.local.json` (`auto` for IP lookup) |
| `--uninstall` | Remove symlinks created by this repo and restore the latest backup |

Existing configs under `~/.config/{hypr,quickshell,kitty,fuzzel}` are automatically backed up to `~/.local/share/vaxry-rice-backups/<timestamp>/`.

## Customization

Edit `~/.config/quickshell/config.local.json` (gitignored, hot-reloaded live via `FileView`) to override any key from `config/quickshell/config.json`:

```json
{
  "city": "Baku",
  "temperatureUnit": "C",
  "idleTitle": "totally not hyprland",
  "nightLightTemperature": 4500,
  "lyrics": {
    "enabled": true,
    "aboveWindows": false
  }
}
```

- **Switch wallpaper**: `~/.config/hypr/scripts/set-wallpaper.sh /path/to/image.png`
- **Reload Quickshell**: `Super + Shift + R` (or `~/.config/hypr/scripts/reload-shell.sh`)
- **Keyboard layout**: `us,ru` toggled with `Alt + Shift` (edit `config/hypr/conf.d/input.conf`)

## Keybindings

| Shortcut | Action |
| --- | --- |
| `Super + Return` / `Super + Q` | Open `kitty` terminal |
| `Super + D` / `Super + Space` | Open `fuzzel` app launcher |
| `Super + V` | Clipboard history (`cliphist` + `fuzzel`) |
| `Super + L` | Lock screen (`hyprlock`) |
| `Super + C` / `Super + Shift + Q` | Close active window |
| `Super + F` / `Super + T` | Fullscreen / Toggle floating |
| `Super + 1..0` | Switch workspace |
| `Super + Shift + 1..0` | Move window to workspace |
| `Print` / `Super + Shift + S` | Screenshot region (saved + copied) |
| `Shift + Print` / `Ctrl + Print` | Screenshot full screen / active window |
| `Super + Shift + R` | Restart Quickshell |
| `Super + Shift + E` | Exit Hyprland |

## Troubleshooting

- **Missing cursor in a VM (QEMU/VirtualBox/VMware)**: add `cursor { no_hardware_cursors = true }` to `config/hypr/conf.d/appearance.conf`.
- **Higher-resolution 4K wallpaper**: the bundled `assets/wallpapers/crimson-fissure.png` is `1344×756`; swap in any higher-resolution wallpaper with `set-wallpaper.sh`.
- **Hyprland verification**: run `Hyprland --verify-config` and `./scripts/doctor.sh` on EndeavourOS after installation.
