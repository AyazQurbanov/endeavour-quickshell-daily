#!/usr/bin/env bash
set -Eeuo pipefail

# endeavour-quickshell-daily — Dynamic multi-theme switcher across Hyprland, Quickshell,
# Hyprlock, Kitty, Fuzzel, slurp, and hyprpaper. Writes only gitignored *.local.* files.

err() { printf '[ERR] %s\n' "$*" >&2; }
trap 'err "set-theme.sh failed at line ${LINENO}: ${BASH_COMMAND}"' ERR

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || printf '%s' "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "${SCRIPT_PATH}")" && pwd)"
REPO_CONFIG="$(cd "${SCRIPT_DIR}/../.." && pwd)"
REPO_ROOT="$(cd "${REPO_CONFIG}/.." && pwd)"

THEMES_JSON="${REPO_CONFIG}/quickshell/themes.json"
BASE_CFG="${REPO_CONFIG}/quickshell/config.json"
LOCAL_CFG="${XDG_CONFIG_HOME:-${HOME}/.config}/quickshell/config.local.json"
ASSETS_WP_DIR="${XDG_DATA_HOME:-${HOME}/.local/share}/endeavour-quickshell-daily/assets/wallpapers"
CACHE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}/endeavour-quickshell-daily"

PYTHON_BIN=""
if command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then
    PYTHON_BIN="python3"
elif command -v python >/dev/null 2>&1 && python --version >/dev/null 2>&1; then
    PYTHON_BIN="python"
else
    err "python3 is required for set-theme.sh"
    exit 1
fi

usage() {
    cat <<'EOF'
Usage: set-theme.sh [THEME_ID] [OPTIONS]

Switch color themes across Quickshell, Hyprland, Hyprlock, Kitty, Fuzzel, and slurp.

Options:
  --next                       Cycle to the next theme in themes.json
  --prev                       Cycle to the previous theme in themes.json
  --menu                       Pick a theme interactively with fuzzel
  --restore                    Regenerate *.local.* and reapply saved theme/wallpaper
  --init-only                  Write gitignored *.local.* theme files without live reload
                               or modifying wallpaper/config.local.json
  --no-wallpaper               Do not change wallpaper for this invocation
  --sync-wallpaper [on|off|toggle]
                               With a theme action: force syncing the theme wallpaper.
                               Alone: persist themeSyncWallpaper in config.local.json.
  --list                       Print available theme IDs and descriptions
  -h, --help                   Show this help text
EOF
}

ACTION=""
TARGET_ID=""
INIT_ONLY=0
WP_MODE="config" # config | force-off | force-on
SYNC_TOGGLE_ARG=""
SYNC_FLAG_SEEN=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --next|--prev|--menu|--restore|--list)
            ACTION="${1#--}"
            shift
            ;;
        --init-only)
            INIT_ONLY=1
            shift
            ;;
        --no-wallpaper)
            WP_MODE="force-off"
            shift
            ;;
        --sync-wallpaper)
            SYNC_FLAG_SEEN=1
            WP_MODE="force-on"
            if [[ $# -ge 2 && "$2" =~ ^(on|off|toggle)$ ]]; then
                SYNC_TOGGLE_ARG="$2"
                shift 2
            else
                shift
            fi
            ;;
        --sync-wallpaper=*)
            SYNC_FLAG_SEEN=1
            WP_MODE="force-on"
            SYNC_TOGGLE_ARG="${1#*=}"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            err "Unknown option: $1"
            usage >&2
            exit 2
            ;;
        *)
            if [[ -n "${TARGET_ID}" ]]; then
                err "Unexpected extra argument: $1"
                exit 2
            fi
            TARGET_ID="$1"
            shift
            ;;
    esac
done

if [[ ! -f "${THEMES_JSON}" ]]; then
    err "Theme catalog not found: ${THEMES_JSON}"
    exit 1
fi

if [[ "${ACTION}" == "list" ]]; then
    "${PYTHON_BIN}" - "${THEMES_JSON}" <<'PY'
import json, sys
from pathlib import Path
data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
for t in data.get("themes", []):
    print(f"{t['id']}\t{t.get('name', t['id'])} — {t.get('description', '')}")
PY
    exit 0
fi

if [[ "${ACTION}" == "menu" ]]; then
    if ! command -v fuzzel >/dev/null 2>&1; then
        err "fuzzel is required for --menu"
        exit 1
    fi
    menu_input="$("${PYTHON_BIN}" - "${THEMES_JSON}" "${BASE_CFG}" "${LOCAL_CFG}" <<'PY'
import json, sys
from pathlib import Path

def load_json(p):
    try:
        d = json.loads(Path(p).read_text(encoding="utf-8"))
        return d if isinstance(d, dict) else {}
    except Exception:
        return {}

cat = load_json(sys.argv[1])
base = load_json(sys.argv[2])
loc = load_json(sys.argv[3])
current = loc.get("theme") or base.get("theme") or cat.get("defaultTheme") or "crimson-fissure"
for t in cat.get("themes", []):
    mark = "● " if t["id"] == current else "  "
    print(f"{mark}{t.get('name', t['id'])}  —  {t.get('description', '')}  [{t['id']}]")
PY
)"
    chosen="$(printf '%s\n' "${menu_input}" | fuzzel --dmenu --prompt "Theme  ")" || exit 0
    [[ -n "${chosen}" ]] || exit 0
    if [[ "${chosen}" =~ \[([a-zA-Z0-9_-]+)\]$ ]]; then
        TARGET_ID="${BASH_REMATCH[1]}"
        ACTION="set"
    else
        err "Could not parse selected theme: ${chosen}"
        exit 1
    fi
fi

# Determine whether --sync-wallpaper was invoked standalone to toggle persistent setting
SYNC_ONLY=0
if [[ ${SYNC_FLAG_SEEN} -eq 1 && -z "${ACTION}" && -z "${TARGET_ID}" ]]; then
    SYNC_ONLY=1
    ACTION="sync-only"
elif [[ -n "${TARGET_ID}" && -z "${ACTION}" ]]; then
    ACTION="set"
elif [[ -z "${ACTION}" ]]; then
    ACTION="restore"
fi

# Resolve theme, update config.local.json (unless --init-only), and render all *.local.* files
result="$("${PYTHON_BIN}" - "${THEMES_JSON}" "${BASE_CFG}" "${LOCAL_CFG}" "${REPO_CONFIG}" "${CACHE_DIR}" "${ASSETS_WP_DIR}" "${REPO_ROOT}/assets/wallpapers" "${ACTION}" "${TARGET_ID}" "${INIT_ONLY}" "${WP_MODE}" "${SYNC_TOGGLE_ARG}" <<'PY'
import json
import os
import sys
import tempfile
from pathlib import Path

(
    themes_path,
    base_cfg_path,
    local_cfg_path,
    repo_config_str,
    cache_dir_str,
    assets_wp_dir_str,
    repo_wp_dir_str,
    action,
    target_id,
    init_only_str,
    wp_mode,
    sync_toggle_arg,
) = sys.argv[1:]

init_only = init_only_str == "1"
repo_config = Path(repo_config_str)
cache_dir = Path(cache_dir_str)
local_cfg = Path(local_cfg_path)

def load_dict(p: str) -> dict:
    try:
        d = json.loads(Path(p).read_text(encoding="utf-8"))
        return d if isinstance(d, dict) else {}
    except Exception:
        return {}

def write_atomic(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=".tmp-", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(content)
        os.replace(tmp, path)
    except Exception:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise

def hex_clean(h: str) -> str:
    return h.lstrip("#").lower()

def hex_rgb(h: str) -> tuple[int, int, int]:
    c = hex_clean(h)
    return int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16)

def rgba_css(h: str, alpha: float) -> str:
    r, g, b = hex_rgb(h)
    return f"rgba({r}, {g}, {b}, {alpha:.2f})"

def darken_hex(h: str, factor: float = 0.5) -> str:
    r, g, b = hex_rgb(h)
    return f"{int(r * factor):02x}{int(g * factor):02x}{int(b * factor):02x}"

catalog = load_dict(themes_path)
themes = catalog.get("themes", [])
if not themes:
    print("ERR:themes.json contains no themes", file=sys.stderr)
    sys.exit(1)

by_id = {t["id"]: (idx, t) for idx, t in enumerate(themes) if isinstance(t, dict) and "id" in t}
default_id = catalog.get("defaultTheme") or themes[0]["id"]
if default_id not in by_id:
    default_id = themes[0]["id"]

base_cfg = load_dict(base_cfg_path)
loc_cfg = load_dict(local_cfg_path)

current_id = loc_cfg.get("theme") or base_cfg.get("theme") or default_id
if current_id not in by_id:
    current_id = default_id

saved_sync = loc_cfg.get("themeSyncWallpaper")
if saved_sync is None:
    saved_sync = base_cfg.get("themeSyncWallpaper", True)
saved_sync = bool(saved_sync)

new_sync = saved_sync
if action == "sync-only":
    arg = sync_toggle_arg.lower() if sync_toggle_arg else "toggle"
    if arg == "on":
        new_sync = True
    elif arg == "off":
        new_sync = False
    else:
        new_sync = not saved_sync
    chosen_id = current_id
elif action == "next":
    idx = by_id[current_id][0]
    chosen_id = themes[(idx + 1) % len(themes)]["id"]
elif action == "prev":
    idx = by_id[current_id][0]
    chosen_id = themes[(idx - 1) % len(themes)]["id"]
elif action == "set":
    if target_id not in by_id:
        valid = ", ".join(by_id.keys())
        print(f"ERR:Unknown theme '{target_id}'. Available: {valid}", file=sys.stderr)
        sys.exit(2)
    chosen_id = target_id
else:  # restore
    chosen_id = target_id if (target_id and target_id in by_id) else current_id

theme = by_id[chosen_id][1]
wp_name = theme.get("wallpaper", "crimson-fissure.png")

if wp_mode == "force-off":
    should_sync_wp = False
elif wp_mode == "force-on":
    should_sync_wp = True if action != "sync-only" else new_sync
else:
    should_sync_wp = new_sync

# Resolve wallpaper paths for hyprpaper and hyprlock
installed_wp = Path(assets_wp_dir_str) / wp_name
repo_wp = Path(repo_wp_dir_str) / wp_name
theme_wp_real = str(installed_wp if installed_wp.is_file() else repo_wp) if (installed_wp.is_file() or repo_wp.is_file()) else ""
theme_wp_tilde = f"~/.local/share/endeavour-quickshell-daily/assets/wallpapers/{wp_name}"

saved_custom_wp = loc_cfg.get("wallpaperPath") if isinstance(loc_cfg.get("wallpaperPath"), str) else ""
lock_wp = theme_wp_tilde if should_sync_wp else (saved_custom_wp.strip() or theme_wp_tilde)

# Persist config.local.json unless --init-only
if not init_only:
    changed = False
    if action in ("set", "next", "prev") or loc_cfg.get("theme") != chosen_id:
        if action != "restore" or "theme" in loc_cfg:
            loc_cfg["theme"] = chosen_id
            changed = True
    if action == "sync-only" or (sync_toggle_arg in ("on", "off")):
        loc_cfg["themeSyncWallpaper"] = new_sync
        changed = True
    if changed or not local_cfg.is_file():
        write_atomic(local_cfg, json.dumps(loc_cfg, indent=2, ensure_ascii=False) + "\n")

acc = hex_clean(theme["accent"])
acc_hover = hex_clean(theme["accentHover"])
acc_alt = hex_clean(theme["accentAlt"])
on_acc = hex_clean(theme["onAccent"])
tint = hex_clean(theme["tint"])
base = hex_clean(theme["base"])
popup = hex_clean(theme["popup"])
card = hex_clean(theme["card"])
danger = hex_clean(theme["danger"])
txt1 = hex_clean(theme["textPrimary"])
txt2 = hex_clean(theme["textSecondary"])
muted = hex_clean(theme["textMuted"])
shadow = darken_hex(theme["base"], 0.45)

# 1. Hyprland theme.local.conf
hypr_conf = f"""# Auto-generated by set-theme.sh (theme: {chosen_id}) — gitignored
general {{
    col.active_border = rgba({acc}cc) rgba({acc_alt}99) 45deg
    col.inactive_border = rgba({tint}1f)
}}

decoration {{
    shadow {{
        color = rgba({shadow}aa)
    }}
}}
"""
write_atomic(repo_config / "hypr/conf.d/theme.local.conf", hypr_conf)

# 2. Hyprlock hyprlock-theme.local.conf
lock_conf = f"""# Auto-generated by set-theme.sh (theme: {chosen_id}) — gitignored
$theme_bg = {rgba_css(theme["base"], 1.0)}
$theme_text = {rgba_css(theme["textPrimary"], 0.96)}
$theme_text_soft = {rgba_css(theme["textPrimary"], 0.92)}
$theme_text_2 = {rgba_css(theme["textSecondary"], 0.85)}
$theme_accent = {rgba_css(theme["accent"], 0.90)}
$theme_accent_ring = {rgba_css(theme["accent"], 0.55)}
$theme_danger = {rgba_css(theme["danger"], 0.95)}
$theme_border = {rgba_css(theme["tint"], 0.22)}
$theme_input_bg = {rgba_css(theme["popup"], 0.86)}
$theme_muted_hex = {muted}
$theme_danger_hex = {danger}
$theme_wallpaper = {lock_wp}
"""
write_atomic(repo_config / "hypr/hyprlock-theme.local.conf", lock_conf)

# 3. Kitty theme.local.conf
ansi = theme.get("ansi", [])
ansi_lines = "\n".join(f"color{i} {c}" for i, c in enumerate(ansi[:16]))
kitty_conf = f"""# Auto-generated by set-theme.sh (theme: {chosen_id}) — gitignored
active_tab_foreground   #{on_acc}
active_tab_background   #{acc}
inactive_tab_foreground #{txt2}
inactive_tab_background #{card}
tab_bar_background      #{base}

foreground              #{txt1}
background              #{base}
selection_foreground    #{on_acc}
selection_background    #{acc}
cursor                  #{acc}
cursor_text_color       #{on_acc}
url_color               #{acc_hover}

{ansi_lines}
"""
write_atomic(repo_config / "kitty/theme.local.conf", kitty_conf)

# 4. Fuzzel theme.local.ini
fuzzel_ini = f"""# Auto-generated by set-theme.sh (theme: {chosen_id}) — gitignored
[colors]
background={popup}e8
text={txt2}ff
prompt={acc}ff
placeholder={muted}ff
input={txt1}ff
match={acc}ff
selection={acc}33
selection-text={txt1}ff
selection-match={acc_hover}ff
counter={muted}ff
border={tint}24
"""
write_atomic(repo_config / "fuzzel/theme.local.ini", fuzzel_ini)

# 5. slurp colors env
slurp_env = f"""# Auto-generated by set-theme.sh (theme: {chosen_id})
SLURP_BG='#{base}88'
SLURP_BORDER='#{acc}cc'
"""
write_atomic(cache_dir / "theme-slurp.env", slurp_env)

# Determine wallpaper path to apply live
live_wp = ""
if not init_only:
    if should_sync_wp:
        live_wp = theme_wp_real
    elif action == "restore" and saved_custom_wp.strip():
        expanded = os.path.expanduser(saved_custom_wp.strip())
        if Path(expanded).is_file():
            live_wp = expanded

print(json.dumps({
    "id": chosen_id,
    "name": theme.get("name", chosen_id),
    "acc": acc,
    "alt": acc_alt,
    "tint": tint,
    "shadow": shadow,
    "liveWp": live_wp,
    "syncOnly": action == "sync-only",
    "newSync": new_sync,
}))
PY
)"

if [[ ${INIT_ONLY} -eq 1 ]]; then
    exit 0
fi

# Extract shell-safe fields from result JSON
read -r r_id r_acc r_alt r_tint r_shadow r_sync_only r_new_sync <<<"$("${PYTHON_BIN}" -c 'import json,sys; d=json.loads(sys.argv[1]); print(d["id"], d["acc"], d["alt"], d["tint"], d["shadow"], int(d["syncOnly"]), int(d["newSync"]))' "${result}")"
r_name="$("${PYTHON_BIN}" -c 'import json,sys; print(json.loads(sys.argv[1])["name"])' "${result}")"
r_wp="$("${PYTHON_BIN}" -c 'import json,sys; print(json.loads(sys.argv[1])["liveWp"])' "${result}")"

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v hyprctl >/dev/null 2>&1; then
    hyprctl --batch "keyword general:col.active_border rgba(${r_acc}cc) rgba(${r_alt}99) 45deg ; keyword general:col.inactive_border rgba(${r_tint}1f) ; keyword decoration:shadow:color rgba(${r_shadow}aa)" >/dev/null 2>&1 || true
fi

if command -v pkill >/dev/null 2>&1; then
    pkill -SIGUSR1 -x kitty >/dev/null 2>&1 || true
fi

if [[ -n "${r_wp}" && -f "${r_wp}" && -f "${SCRIPT_DIR}/set-wallpaper.sh" ]]; then
    bash "${SCRIPT_DIR}/set-wallpaper.sh" --quiet --no-save "${r_wp}" >/dev/null 2>&1 || true
fi

if [[ "${ACTION}" != "restore" ]] && command -v notify-send >/dev/null 2>&1; then
    if [[ "${r_sync_only}" == "1" ]]; then
        state_lbl="On"
        [[ "${r_new_sync}" == "0" ]] && state_lbl="Off"
        notify-send -a "Theme" "Wallpaper Sync: ${state_lbl}" "Active theme: ${r_name}" || true
    else
        notify-send -a "Theme" "Theme switched" "${r_name} (${r_id})" || true
    fi
fi
