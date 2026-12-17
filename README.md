<div align="center">

<h1>endeavour-quickshell-daily</h1>

<p>Multi-theme smoky dark-glass <strong>Hyprland</strong> + <strong>Quickshell</strong> desktop setup for <strong>EndeavourOS</strong> &mdash; 7 curated palettes with live system-wide sync and unique wallpapers.</p>

<p>
  <img src="https://img.shields.io/badge/EndeavourOS-rolling-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="EndeavourOS" />
  <img src="https://img.shields.io/badge/Hyprland-0.53%2B-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="Hyprland 0.53+" />
  <img src="https://img.shields.io/badge/Quickshell-Qt6-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="Quickshell Qt6" />
  <img src="https://img.shields.io/badge/Themes-7_palettes-1a1214?style=flat-square&labelColor=281d1f&color=e07a6c" alt="7 Themes" />
</p>

<p>
  <a href="#themes">Themes</a> &nbsp;&middot;&nbsp;
  <a href="#previews">Previews</a> &nbsp;&middot;&nbsp;
  <a href="#features">Features</a> &nbsp;&middot;&nbsp;
  <a href="#quick-install">Install</a> &nbsp;&middot;&nbsp;
  <a href="#customization">Customization</a> &nbsp;&middot;&nbsp;
  <a href="#keybindings">Keybindings</a>
</p>

<br />

<img src="docs/previews/dashboard.png" alt="Desktop and Quickshell Dashboard with Theme Switcher" width="100%" />

<sub><em>UI previews rendered from the repository's exact <code>themes.json</code> &amp; <code>Theme.qml</code> tokens, SVG icons, and bundled wallpapers prior to live EndeavourOS capture.</em></sub>

</div>

<br />

## Themes

All 7 themes live in a single source of truth ([`config/quickshell/themes.json`](config/quickshell/themes.json)) and switch **live** without dirtying `git status`. Switching a theme cross-fades Quickshell colors, applies Hyprland borders/shadows via `hyprctl`, updates Hyprlock, reloads Kitty via `SIGUSR1`, regenerates Fuzzel colors &amp; `slurp` screenshot tints, and optionally swaps the wallpaper (`Sync WP: On/Off`).

<p align="center">
  <img src="docs/previews/themes.png" alt="All 7 themes with unique wallpapers" width="100%" />
</p>

| Theme | ID | Mood | Base | Card | Accent | Text | Wallpaper Source |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Crimson Fissure** *(default)* | `crimson-fissure` | Smoky plum &amp; coral glow | `#100c0d` | `#281d1f` | `#e07a6c` | `#f2e9e7` | Bundled (`1344×756`) |
| **Abyssal Cobalt** | `abyssal-cobalt` | Wet basalt &amp; sapphire shafts | `#0a0f16` | `#1b2535` | `#68a8e8` | `#e7eef5` | [Wallhaven `zm33xo`](https://wallhaven.cc/w/zm33xo) |
| **Jade Monolith** | `jade-monolith` | Misty forest &amp; emerald glow | `#09100d` | `#192922` | `#5ec29b` | `#e6f2ec` | [Wallhaven `0q1gkq`](https://wallhaven.cc/w/0q1gkq) |
| **Amber Noir** | `amber-noir` | Desert ruins &amp; molten dusk | `#110d09` | `#2a2017` | `#e2a052` | `#f4ece3` | [Wallhaven `g7jg63`](https://wallhaven.cc/w/g7jg63) |
| **Violet Eclipse** | `violet-eclipse` | Obsidian ridge &amp; amethyst rift | `#0f0c16` | `#241d35` | `#b589e8` | `#efeaf6` | [Wallhaven `42kykx`](https://wallhaven.cc/w/42kykx) |
| **Glacier Cyan** | `glacier-cyan` | Arctic fjord &amp; frost aurora | `#091114` | `#182b32` | `#62c8d8` | `#e6f2f4` | [Wallhaven `p8v5kj`](https://wallhaven.cc/w/p8v5kj) |
| **Sakura Sumi** | `sakura-sumi` | Midnight street &amp; sakura glow | `#120d11` | `#2b1f28` | `#e592ad` | `#f4eaf0` | [Wallhaven `l85gz2`](https://wallhaven.cc/w/l85gz2) |

<sub><em>Switch from the Dashboard palette drawer, press <code>Super + Shift + T</code> (<code>fuzzel</code> picker), or press <code>Super + Alt + T</code> to cycle themes.</em></sub>

## Previews

| Cascading Tray Menu | Kitty &amp; Fuzzel |
| :---: | :---: |
| <img src="docs/previews/tray-menu.png" alt="Custom dark cascading tray context menu" /> | <img src="docs/previews/workspace.png" alt="Kitty terminal and Fuzzel launcher" /> |
| **Hyprlock** | **Default Wallpaper** |
| <img src="docs/previews/lockscreen.png" alt="Hyprlock lock screen" /> | <img src="assets/wallpapers/crimson-fissure.png" alt="Crimson fissure default wallpaper" /> |

## Features

- **Top Bar (`PanelWindow`)** — Left dashboard launcher with EndeavourOS emblem, rotating chevron, and live active window title (defaults to `"totally not hyprland"` on an empty desktop). Centered Roman numeral workspaces (`I`–`VI` plus dynamic overflow) with click and scroll switching. Right MPRIS indicator (`Artist - Title`, click to play/pause, right/middle-click or scroll to skip), CPU/RAM usage read from `/proc`, and `dd.MM.yyyy HH:mm` clock.
- **Dashboard (`PopupWindow` + `HyprlandFocusGrab`)** —
  - *Profile card*: circular avatar, `$USER`, OS name from `/etc/os-release`, live uptime, collapsible **Theme Switcher** drawer (7 clickable swatch discs, live hover preview, `Sync WP: On/Off` toggle), config button, and expandable power strip (`Lock`, `Sleep`, `Exit`, `Reboot`, `Power`) with two-click confirmation on destructive actions.
  - *Now Playing card*: right-aligned album art blended smoothly into the card surface, accented track title, compact controls, and bottom progress bar.
  - *Quick toggles (2×2)*: **Night Light** (`hyprsunset`), **Do Not Disturb** (state file + optional `dunstctl`/`makoctl`/`swaync-client`), **Caffeine** (`systemd-inhibit` idle lock), and **Audio Mute** (`wpctl`).
  - *Weather card*: Open-Meteo (geocoding + IP fallback) with `wttr.in` fallback, disk caching, click-to-refresh, and 9 custom multi-tone SVG weather illustrations (default city: `Baku`).
  - *System Tray*: custom dark cascading QML context menu (`QsMenuOpener` + `QsMenuEntry`, up to 3 submenu levels, icons, separators, checkboxes, and radio buttons).
- **Lyrics Overlay** — Click-through (`mask: Region {}`) bottom-center synced lyrics bar powered by LRCLIB with local disk cache and smooth fade-out when paused or unavailable.
- **System-Wide Dynamic Theming** — `config/hypr/scripts/set-theme.sh` renders gitignored `*.local.*` overrides (`theme.local.conf`, `hyprlock-theme.local.conf`, `kitty/theme.local.conf`, `fuzzel/theme.local.ini`, and `~/.cache/endeavour-quickshell-daily/theme-slurp.env`). Zero hardcoded RGB values inside Quickshell bar/dashboard/lyrics QML components.
- **Hyprland 0.53+ Environment** — Modular `config/hypr/conf.d/*` using unified block `windowrule` / `layerrule` syntax (including `blur_popups = on`), `hyprpaper` 0.8+ block config, Hyprland splash/logo disabled by default, plus matching `hyprlock`, `hypridle`, `kitty`, and `fuzzel` configs.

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
| `--theme <id>` | Pre-seed active theme ID from `themes.json` (default: `crimson-fissure`) |
| `--uninstall` | Remove symlinks created by this repo and restore the latest backup |

## Customization

Edit `~/.config/quickshell/config.local.json` (gitignored, hot-reloaded live via `FileView`) to override any setting from `config/quickshell/config.json`:

```json
{
  "theme": "crimson-fissure",
  "themeSyncWallpaper": true,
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

- **Switch theme via CLI**: `~/.config/hypr/scripts/set-theme.sh <id>` (`--next`, `--prev`, `--menu`, `--no-wallpaper`, `--sync-wallpaper [on|off|toggle]`, `--list`, `--restore`, `--init-only`)
- **Change custom wallpaper**: `~/.config/hypr/scripts/set-wallpaper.sh /path/to/image.png`
- **Reload Quickshell**: `Super + Shift + R` (or `~/.config/hypr/scripts/reload-shell.sh`)
- **Keyboard layout**: `us,ru` toggled with `Alt + Shift` (configured in `config/hypr/conf.d/input.conf`)

## Keybindings

| Shortcut | Action |
| --- | --- |
| `Super + Return` / `Super + Q` | Open `kitty` terminal |
| `Super + D` / `Super + Space` | Open `fuzzel` app launcher |
| `Super + Shift + T` | Open theme picker (`fuzzel`) |
| `Super + Alt + T` | Cycle to next theme |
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
│   └── wallpapers/          # 7 unique 16:9 PNG wallpapers (one per theme)
├── config/
│   ├── fuzzel/fuzzel.ini
│   ├── hypr/
│   │   ├── conf.d/          # env, exec, input, appearance, animations, keybinds, windowrules (+ gitignored theme.local.conf)
│   │   ├── scripts/         # set-theme.sh, set-wallpaper.sh, screenshot.sh, reload-shell.sh
│   │   ├── hypridle.conf
│   │   ├── hyprland.conf
│   │   ├── hyprlock.conf
│   │   └── hyprpaper.conf
│   ├── kitty/kitty.conf
│   └── quickshell/
│       ├── bar/             # Bar, LeftLauncherPill, Workspaces, MediaPill, StatsGroup, ClockWidget
│       ├── components/      # SvgIcon (QtQuick.Effects.MultiEffect)
│       ├── dashboard/       # DashboardPopup, ProfileCard (with Theme Switcher), NowPlayingCard, QuickToggles, WeatherCard, TrayBar, TrayMenuPopup
│       ├── icons/           # 24 monochrome UI SVGs + 9 weather SVGs
│       ├── lyrics/          # LyricsOverlay
│       ├── scripts/         # fetch-weather.py, fetch-lyrics.py
│       ├── singletons/      # qmldir + Theme, Config, HyprlandState, MediaState, SystemStats, WeatherState, LyricsState, ToggleState
│       ├── config.json
│       ├── themes.json
│       └── shell.qml
├── docs/previews/           # Rendered UI preview images (dashboard, themes, tray-menu, workspace, lockscreen)
├── scripts/doctor.sh
└── install.sh
```

</details>

## Troubleshooting

- **Missing cursor in a VM (QEMU / VirtualBox / VMware)**: add `cursor { no_hardware_cursors = true }` to `config/hypr/conf.d/appearance.conf`.
- **Higher-resolution 4K wallpaper**: the bundled `crimson-fissure.png` is `1344×756` (and the 6 additional Wallhaven wallpapers are `1920×1080`); swap in any image with `set-wallpaper.sh` or set `Sync WP: Off` in the Dashboard drawer.
- **Missing local theme files**: run `~/.config/hypr/scripts/set-theme.sh --init-only` (executed automatically by `install.sh` and `exec.conf`).
- **Config verification**: run `Hyprland --verify-config` and `./scripts/doctor.sh` on EndeavourOS after installation.
