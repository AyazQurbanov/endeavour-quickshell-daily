#!/usr/bin/env bash
set -Eeuo pipefail

# endeavour-quickshell-daily — Runtime diagnostics script for EndeavourOS

CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
ASSETS_DIR="${DATA_HOME}/endeavour-quickshell-daily/assets"

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

if [[ -t 1 ]]; then
    C_RESET=$'\033[0m'
    C_OK=$'\033[38;2;140;184;138m'
    C_WARN=$'\033[38;2;229;184;105m'
    C_FAIL=$'\033[38;2;224;97;92m'
    C_HEAD=$'\033[1;38;2;224;122;108m'
else
    C_RESET="" C_OK="" C_WARN="" C_FAIL="" C_HEAD=""
fi

ok()   { PASS_COUNT=$((PASS_COUNT + 1)); printf '%s[OK]%s   %s\n' "${C_OK}" "${C_RESET}" "$*"; }
warn() { WARN_COUNT=$((WARN_COUNT + 1)); printf '%s[WARN]%s %s\n' "${C_WARN}" "${C_RESET}" "$*"; }
fail() { FAIL_COUNT=$((FAIL_COUNT + 1)); printf '%s[FAIL]%s %s\n' "${C_FAIL}" "${C_RESET}" "$*"; }
section() { printf '\n%s== %s ==%s\n' "${C_HEAD}" "$*" "${C_RESET}"; }

section "System & OS"
if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    ok "OS: ${PRETTY_NAME:-${NAME:-unknown}} (${ID:-unknown})"
else
    warn "/etc/os-release not readable"
fi

if ls /dev/dri/card* >/dev/null 2>&1; then
    ok "DRM GPU node(s) detected: $(ls /dev/dri/card* | tr '\n' ' ')"
else
    warn "No /dev/dri/card* devices found (expected in containers/headless hosts)"
fi

section "Deployed Configs & Assets"
for dir in hypr quickshell kitty fuzzel; do
    path="${CONFIG_HOME}/${dir}"
    if [[ -e "${path}" ]]; then
        if [[ -L "${path}" ]]; then
            ok "${path} -> $(readlink "${path}")"
        else
            warn "${path} exists as a regular directory (not a symlink)"
        fi
    else
        fail "Missing ${path} (run ./install.sh)"
    fi
done

for asset in "${ASSETS_DIR}/wallpapers/crimson-fissure.png" "${ASSETS_DIR}/avatar.png"; do
    if [[ -f "${asset}" ]]; then
        ok "Asset found: ${asset}"
    else
        fail "Missing asset: ${asset}"
    fi
done

for cfg in "${CONFIG_HOME}/quickshell/config.json" "${CONFIG_HOME}/quickshell/config.local.json"; do
    if [[ -f "${cfg}" ]]; then
        if command -v python3 >/dev/null 2>&1 && python3 -m json.tool "${cfg}" >/dev/null 2>&1; then
            ok "Valid JSON: ${cfg}"
        else
            fail "Invalid JSON (or python3 missing): ${cfg}"
        fi
    fi
done

section "Themes & Wallpapers"
themes_file="${CONFIG_HOME}/quickshell/themes.json"
if [[ -f "${themes_file}" ]] && command -v python3 >/dev/null 2>&1; then
    if python3 - "${themes_file}" "${ASSETS_DIR}/wallpapers" <<'PY'
import hashlib, json, re, sys
from pathlib import Path

cat = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
wp_dir = Path(sys.argv[2])
themes = cat.get("themes", [])
if not themes:
    print("themes.json has no themes", file=sys.stderr)
    sys.exit(1)

req = (
    "base", "popup", "menu", "card", "cardSolid", "cardHover", "tile",
    "tileHover", "tray", "lyrics", "tint", "accent", "accentHover",
    "accentAlt", "onAccent", "danger", "textPrimary", "textSecondary",
    "textMuted", "textDim",
)
hex_re = re.compile(r"^#[0-9a-fA-F]{6}$")
seen_names = set()
seen_hashes = {}
problems = []

for t in themes:
    tid = t.get("id", "<unknown>")
    for k in req:
        v = t.get(k, "")
        if not isinstance(v, str) or not hex_re.match(v):
            problems.append(f"{tid}: invalid hex for {k}: {v!r}")
    ansi = t.get("ansi", [])
    if not isinstance(ansi, list) or len(ansi) != 16 or any(not isinstance(c, str) or not hex_re.match(c) for c in ansi):
        problems.append(f"{tid}: ansi must contain 16 #RRGGBB colors")
    wp = t.get("wallpaper", "")
    if not wp:
        problems.append(f"{tid}: missing wallpaper field")
    elif wp in seen_names:
        problems.append(f"{tid}: duplicate wallpaper filename {wp}")
    else:
        seen_names.add(wp)
        p = wp_dir / wp
        if not p.is_file():
            problems.append(f"{tid}: missing wallpaper file {p}")
        else:
            digest = hashlib.sha256(p.read_bytes()).hexdigest()
            if digest in seen_hashes:
                problems.append(f"{tid}: wallpaper {wp} is byte-identical to {seen_hashes[digest]}")
            else:
                seen_hashes[digest] = wp

if problems:
    print("\n".join(problems), file=sys.stderr)
    sys.exit(1)
print(f"{len(themes)} themes validated with distinct wallpapers")
PY
    then
        ok "Theme catalog valid (all hex colors, ANSI palettes & distinct wallpapers)"
    else
        fail "Theme catalog validation failed (see errors above)"
    fi
else
    fail "Missing ${themes_file} (or python3 unavailable)"
fi

for tlocal in \
    "${CONFIG_HOME}/hypr/conf.d/theme.local.conf" \
    "${CONFIG_HOME}/hypr/hyprlock-theme.local.conf" \
    "${CONFIG_HOME}/kitty/theme.local.conf" \
    "${CONFIG_HOME}/fuzzel/theme.local.ini"; do
    if [[ -f "${tlocal}" ]]; then
        ok "Generated theme file: ${tlocal}"
    else
        warn "Missing ${tlocal} (run ~/.config/hypr/scripts/set-theme.sh --init-only)"
    fi
done

if [[ -x "${CONFIG_HOME}/hypr/scripts/set-theme.sh" ]]; then
    ok "Executable: ${CONFIG_HOME}/hypr/scripts/set-theme.sh"
else
    warn "Not executable or missing: ${CONFIG_HOME}/hypr/scripts/set-theme.sh"
fi

section "Core Binaries"
for bin in quickshell hyprpaper hyprlock hypridle hyprsunset kitty fuzzel grim slurp wl-copy cliphist playerctl wpctl jq curl python3 systemd-inhibit; do
    if command -v "${bin}" >/dev/null 2>&1; then
        ok "${bin}: $(command -v "${bin}")"
    else
        fail "Missing binary: ${bin}"
    fi
done

if command -v start-hyprland >/dev/null 2>&1 || command -v Hyprland >/dev/null 2>&1 || command -v hyprland >/dev/null 2>&1; then
    ok "Hyprland compositor installed"
else
    fail "Missing Hyprland binary (install extra/hyprland)"
fi

for opt in brightnessctl notify-send socat; do
    if command -v "${opt}" >/dev/null 2>&1; then
        ok "Optional tool: ${opt}"
    else
        warn "Optional tool missing: ${opt}"
    fi
done

if [[ -x /usr/lib/hyprpolkitagent ]] || command -v hyprpolkitagent >/dev/null 2>&1; then
    ok "hyprpolkitagent available"
else
    warn "hyprpolkitagent not found"
fi

section "Qt6 Packages & Fonts"
if command -v pacman >/dev/null 2>&1; then
    for pkg in qt6-wayland qt6-declarative qt6-svg qt6-imageformats xdg-desktop-portal-hyprland xdg-desktop-portal-gtk papirus-icon-theme; do
        if pacman -Q "${pkg}" >/dev/null 2>&1; then
            ok "Package installed: ${pkg}"
        else
            fail "Missing package: ${pkg}"
        fi
    done
else
    warn "pacman unavailable; skipping package DB checks"
fi

if command -v fc-list >/dev/null 2>&1; then
    if fc-list : family | grep -qi '^Inter$'; then
        ok "Font available: Inter"
    else
        warn "Font missing: Inter (install inter-font)"
    fi
    if fc-list : family | grep -qi 'JetBrainsMono Nerd Font'; then
        ok "Font available: JetBrainsMono Nerd Font"
    else
        warn "Font missing: JetBrainsMono Nerd Font (install ttf-jetbrains-mono-nerd)"
    fi
else
    warn "fc-list unavailable; skipping font checks"
fi

section "Wayland Session, Audio & Config Syntax"
if [[ -f /usr/share/wayland-sessions/hyprland.desktop ]]; then
    ok "Session entry: /usr/share/wayland-sessions/hyprland.desktop"
else
    warn "Missing /usr/share/wayland-sessions/hyprland.desktop"
fi

if command -v Hyprland >/dev/null 2>&1 && Hyprland --help 2>&1 | grep -q -- '--verify-config'; then
    if Hyprland --verify-config >/dev/null 2>&1; then
        ok "Hyprland --verify-config passed"
    else
        fail "Hyprland --verify-config reported errors (run 'Hyprland --verify-config' for details)"
    fi
else
    warn "Hyprland --verify-config not available in this build/environment"
fi

if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    ok "Active Wayland display: ${WAYLAND_DISPLAY}"
    pgrep -x quickshell >/dev/null 2>&1 && ok "quickshell is running" || warn "quickshell is not currently running"
    pgrep -x hyprpaper >/dev/null 2>&1 && ok "hyprpaper is running" || warn "hyprpaper is not currently running"
else
    warn "No active Wayland session (run doctor inside Hyprland for live process checks)"
fi

if command -v wpctl >/dev/null 2>&1 && wpctl get-volume @DEFAULT_AUDIO_SINK@ >/dev/null 2>&1; then
    ok "PipeWire audio sink ready ($(wpctl get-volume @DEFAULT_AUDIO_SINK@))"
else
    warn "PipeWire audio sink unavailable (normal outside an active user session)"
fi

section "Network Endpoints (Weather & Lyrics)"
if command -v curl >/dev/null 2>&1; then
    if curl -fsS --max-time 4 "https://api.open-meteo.com/v1/forecast?latitude=40.4093&longitude=49.8671&current=temperature_2m" >/dev/null 2>&1; then
        ok "Open-Meteo API reachable"
    else
        warn "Open-Meteo API unreachable (weather will use wttr.in fallback or cache)"
    fi
    if curl -fsSI --max-time 4 "https://lrclib.net" >/dev/null 2>&1; then
        ok "LRCLIB API reachable"
    else
        warn "LRCLIB API unreachable (lyrics overlay will stay hidden or use cache)"
    fi
fi

printf '\nSummary: %s%d ok%s, %s%d warning(s)%s, %s%d failure(s)%s\n' \
    "${C_OK}" "${PASS_COUNT}" "${C_RESET}" \
    "${C_WARN}" "${WARN_COUNT}" "${C_RESET}" \
    "${C_FAIL}" "${FAIL_COUNT}" "${C_RESET}"

[[ ${FAIL_COUNT} -eq 0 ]]
