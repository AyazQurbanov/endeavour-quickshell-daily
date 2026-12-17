#!/usr/bin/env bash
set -Eeuo pipefail

local_cfg="${XDG_CONFIG_HOME:-${HOME}/.config}/quickshell/config.local.json"
quiet=0
no_save=0
restore=0
target_arg=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --quiet)
            quiet=1
            shift
            ;;
        --no-save)
            no_save=1
            shift
            ;;
        --restore)
            restore=1
            shift
            ;;
        -*)
            printf 'Unknown option: %s\n' "$1" >&2
            exit 2
            ;;
        *)
            target_arg="$1"
            shift
            ;;
    esac
done

apply_wallpaper() {
    local target="$1"
    if command -v hyprctl >/dev/null 2>&1 && pgrep -x hyprpaper >/dev/null 2>&1; then
        hyprctl hyprpaper wallpaper ", ${target}, cover" >/dev/null 2>&1 || true
    fi
}

if [[ ${restore} -eq 1 ]]; then
    [[ -f "${local_cfg}" ]] || exit 0
    saved="$(python3 - "${local_cfg}" <<'PY'
import json
import os
import sys
from pathlib import Path

try:
    data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    val = data.get("wallpaperPath", "") if isinstance(data, dict) else ""
    if isinstance(val, str) and val.strip():
        print(os.path.expanduser(val.strip()))
except Exception:
    pass
PY
)"
    if [[ -n "${saved}" && -f "${saved}" ]]; then
        apply_wallpaper "${saved}"
    fi
    exit 0
fi

if [[ -z "${target_arg}" ]]; then
    printf 'Usage: %s [--quiet] [--no-save] <image-path> | --restore\n' "$0" >&2
    exit 2
fi

target="$(realpath -e "${target_arg}")"
apply_wallpaper "${target}"

if [[ ${no_save} -eq 0 ]]; then
    mkdir -p "$(dirname "${local_cfg}")"
    python3 - "${local_cfg}" "${target}" <<'PY'
import json
import sys
from pathlib import Path

cfg_path = Path(sys.argv[1])
wp_path = sys.argv[2]
data = {}
if cfg_path.is_file():
    try:
        loaded = json.loads(cfg_path.read_text(encoding="utf-8"))
        if isinstance(loaded, dict):
            data = loaded
    except Exception:
        data = {}
data["wallpaperPath"] = wp_path
cfg_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY
fi

if [[ ${quiet} -eq 0 ]] && command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Wallpaper" "Wallpaper updated" "$(basename "${target}")" || true
fi
