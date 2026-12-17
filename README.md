<div align="center">

<h1>endeavour-quickshell-daily</h1>

<p>Smoky charcoal-plum &amp; coral-rose <strong>Hyprland</strong> + <strong>Quickshell</strong> desktop setup for <strong>EndeavourOS</strong>.</p>

<p>
  <img src="https://img.shields.io/badge/EndeavourOS-rolling-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="EndeavourOS" />
  <img src="https://img.shields.io/badge/Hyprland-0.53%2B-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="Hyprland 0.53+" />
  <img src="https://img.shields.io/badge/Quickshell-Qt6-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="Quickshell Qt6" />
  <img src="https://img.shields.io/badge/Wayland-native-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="Wayland" />
</p>

<p>
  <a href="#previews">Previews</a> &nbsp;&middot;&nbsp;
  <a href="#features">Features</a> &nbsp;&middot;&nbsp;
  <a href="#quick-install">Install</a> &nbsp;&middot;&nbsp;
  <a href="#customization">Customization</a> &nbsp;&middot;&nbsp;
  <a href="#keybindings">Keybindings</a> &nbsp;&middot;&nbsp;
  <a href="#troubleshooting">Troubleshooting</a>
</p>

<br />

<img src="docs/previews/dashboard.png" alt="Desktop and Quickshell Dashboard preview" width="100%" />

<sub><em>UI previews rendered from the repository's exact <code>Theme.qml</code> tokens, SVG icons, and bundled assets prior to live EndeavourOS capture.</em></sub>

</div>

<br />

## Previews

| Cascading Tray Menu | Kitty &amp; Fuzzel |
| :---: | :---: |
| <img src="docs/previews/tray-menu.png" alt="Custom dark cascading tray context menu" /> | <img src="docs/previews/workspace.png" alt="Kitty terminal and Fuzzel launcher" /> |
| **Hyprlock** | **Bundled Wallpaper** |
| <img src="docs/previews/lockscreen.png" alt="Hyprlock lock screen" /> | <img src="assets/wallpapers/crimson-fissure.png" alt="Crimson fissure bundled wallpaper" /> |

## Features

- **Top Bar (`PanelWindow`)** — Left dashboard launcher with EndeavourOS emblem, rotating chevron, and live active window title (defaults to `"totally not hyprland"` on an empty desktop). Centered Roman numeral workspaces (`I`–`VI` plus dynamic overflow) with click and scroll switching. Right MPRIS indicator (`Artist - Title`, click to play/pause, right/middle-click or scroll to skip), CPU/RAM usage read from `/proc`, and `dd.MM.yyyy HH:mm` clock.
- **Dashboard (`PopupWindow` + `HyprlandFocusGrab`)** —
  - *Profile card*: circular avatar, `$USER`, OS name from `/etc/os-release`, live uptime, quick config button, and an expandable power strip (`Lock`, `Sleep`, `Exit`, `Reboot`, `Power`) with two-click confirmation on destructive actions.
  - *Now Playing card*: right-aligned album art blended smoothly into the card surface, coral track title, compact controls, and bottom progress bar.
  - *Quick toggles (2×2)*: **Night Light** (`hyprsunset`), **Do Not Disturb** (state file + optional `dunstctl`/`makoctl`/`swaync-client`), **Caffeine** (`systemd-inhibit` idle lock), and **Audio Mute** (`wpctl`).
  - *Weather card*: Open-Meteo (geocoding + IP fallback) with `wttr.in` fallback, disk caching, click-to-refresh, and 9 custom multi-tone SVG weather illustrations (default city: `Baku`).
  - *System Tray*: custom dark cascading QML context menu (`QsMenuOpener` + `QsMenuEntry`, up to 3 submenu levels, icons, separators, checkboxes, and radio buttons).
- **Lyrics Overlay** — Click-through (`mask: Region {}`) bottom-center synced lyrics bar powered by LRCLIB with local disk cache and smooth fade-out when paused or unavailable.
- **Hyprland 0.53+ Environment** — Modular `config/hypr/conf.d/*` using unified block `windowrule` / `layerrule` syntax (including `blur_popups = on`), `hyprpaper` 0.8+ block config, Hyprland splash/logo disabled by default, plus matching `hyprlock`, `hypridle`, `kitty`, and `fuzzel` configs.

## Stack &amp; Palette

| Component | Package / Tool | Role | Color |
| --- | --- | --- | --- |
| Compositor | `hyprland` (0.53+) | Bar / Base | `#100c0d` |
| Desktop Shell | `quickshell` (Qt6) | Popup Glass | `#1a1214` |
| Wallpaper | `hyprpaper` (0.8+) | Card / Tile | `#281d1f` |
| Lock / Idle | `hyprlock`, `hypridle` | Accent (Coral) | `#e07a6c` |
| Night Light | `hyprsunset` | Primary Text | `#f2e9e7` |
| Terminal | `kitty` | Secondary Text | `#cfc3c1` |
| Launcher | `fuzzel` | Muted Text | `#8f8180` |
| Clipboard / Shot | `cliphist`, `grim`, `slurp` | Danger | `#e0615c` |
| Fonts | `Inter`, `JetBrainsMono Nerd Font` | Terminal BG | `#120e0f` |

## Quick Install

```bash
git clone https://github.com/AyazQurbanov/endeavour-quickshell-daily.git
cd endeavour-quickshell-daily
./install.sh
./scripts/doctor.sh
```

Select **Hyprland** from your display manager (or launch `start-hyprland` from a TTY).

> [!NOTE]
> Existing directories under `~/.config/{hypr,quickshell,kitty,fuzzel}` are automatically backed up to `~/.local/share/vaxry-rice-backups/<timestamp>/` before symlinks are created. Run `./install.sh --uninstall` at any time to restore the latest backup.

### Installer Options

| Flag | Description |
| --- | --- |
| `--dry-run` | Print every planned action without modifying the system |
| `-y`, `--yes` | Run non-interactively (passes `--noconfirm` to `pacman`/`yay`) |
| `--skip-packages` | Deploy symlinks and assets only |
| `--git-quickshell` | Install `quickshell-git` from AUR instead of `extra/quickshell` |
| `--city <name>` | Override weather city in `~/.config/quickshell/config.local.json` (`auto` for IP lookup) |
| `--uninstall` | Remove symlinks created by this repo and restore the latest backup |

## Customization

Edit `~/.config/quickshell/config.local.json` (gitignored, hot-reloaded live via `FileView`) to override any setting from `config/quickshell/config.json`:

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

- **Change wallpaper**: `~/.config/hypr/scripts/set-wallpaper.sh /path/to/image.png`
- **Reload Quickshell**: `Super + Shift + R` (or `~/.config/hypr/scripts/reload-shell.sh`)
- **Keyboard layout**: `us,ru` toggled with `Alt + Shift` (configured in `config/hypr/conf.d/input.conf`)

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

<details>
<summary><strong>Repository layout</strong></summary>

```text
.
├── assets/
│   ├── avatar.png
│   └── wallpapers/crimson-fissure.png
├── config/
│   ├── fuzzel/fuzzel.ini
│   ├── hypr/
│   │   ├── conf.d/          # env, exec, input, appearance, animations, keybinds, windowrules
│   │   ├── scripts/         # screenshot.sh, set-wallpaper.sh, reload-shell.sh
│   │   ├── hypridle.conf
│   │   ├── hyprland.conf
│   │   ├── hyprlock.conf
│   │   └── hyprpaper.conf
│   ├── kitty/kitty.conf
│   └── quickshell/
│       ├── bar/             # Bar, LeftLauncherPill, Workspaces, MediaPill, StatsGroup, ClockWidget
│       ├── components/      # SvgIcon (QtQuick.Effects.MultiEffect)
│       ├── dashboard/       # DashboardPopup, ProfileCard, NowPlayingCard, QuickToggles, WeatherCard, TrayBar, TrayMenuPopup
│       ├── icons/           # 23 monochrome UI SVGs + 9 weather SVGs
│       ├── lyrics/          # LyricsOverlay
│       ├── scripts/         # fetch-weather.py, fetch-lyrics.py
│       ├── singletons/      # qmldir + Theme, Config, HyprlandState, MediaState, SystemStats, WeatherState, LyricsState, ToggleState
│       ├── config.json
│       └── shell.qml
├── docs/previews/           # Rendered UI preview images
├── scripts/doctor.sh
└── install.sh
```

</details>

## Troubleshooting

- **Missing cursor in a VM (QEMU / VirtualBox / VMware)**: add `cursor { no_hardware_cursors = true }` to `config/hypr/conf.d/appearance.conf`.
- **Higher-resolution 4K wallpaper**: the bundled `assets/wallpapers/crimson-fissure.png` is `1344×756`; swap in a higher-resolution image with `set-wallpaper.sh`.
- **Config verification**: run `Hyprland --verify-config` and `./scripts/doctor.sh` on EndeavourOS after installation.
