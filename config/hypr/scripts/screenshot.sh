#!/usr/bin/env bash
set -Eeuo pipefail

mode="${1:-region}"
slurp_env="${XDG_CACHE_HOME:-${HOME}/.cache}/endeavour-quickshell-daily/theme-slurp.env"
SLURP_BG='#100c0d88'
SLURP_BORDER='#e07a6ccc'
if [[ -r "${slurp_env}" ]]; then
    # shellcheck disable=SC1090
    source "${slurp_env}"
fi
out_dir="${XDG_PICTURES_DIR:-${HOME}/Pictures}/Screenshots"
mkdir -p "${out_dir}"
file="${out_dir}/screenshot-$(date +'%Y%m%d-%H%M%S').png"

notify_saved() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -a "Screenshot" -i "${file}" "Screenshot saved" "$(basename "${file}") copied to clipboard" || true
    fi
}

case "${mode}" in
    region)
        geom="$(slurp -b "${SLURP_BG}" -c "${SLURP_BORDER}" -w 1)" || exit 0
        [[ -n "${geom}" ]] || exit 0
        grim -g "${geom}" "${file}"
        ;;
    full)
        grim "${file}"
        ;;
    window)
        geom="$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')"
        if [[ -z "${geom}" || "${geom}" == "null,null nullxnull" ]]; then
            grim "${file}"
        else
            grim -g "${geom}" "${file}"
        fi
        ;;
    *)
        printf 'Usage: %s [region|full|window]\n' "$0" >&2
        exit 2
        ;;
esac

wl-copy < "${file}"
notify_saved
