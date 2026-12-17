#!/usr/bin/env bash
set -Eeuo pipefail

# endeavour-quickshell-daily — Idempotent installer for EndeavourOS (Arch Linux)

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="endeavour-quickshell-daily"
CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
BACKUP_ROOT="${DATA_HOME}/vaxry-rice-backups"
ASSETS_LINK="${DATA_HOME}/${APP_NAME}/assets"
TARGETS=(hypr quickshell kitty fuzzel)

DRY_RUN=0
ASSUME_YES=0
SKIP_PACKAGES=0
GIT_QUICKSHELL=0
UNINSTALL=0
CITY_OVERRIDE=""
THEME_OVERRIDE=""
BACKUP_DIR=""

if [[ -t 1 ]]; then
    C_RESET=$'\033[0m'
    C_INFO=$'\033[38;2;224;122;108m'
    C_OK=$'\033[38;2;140;184;138m'
    C_WARN=$'\033[38;2;229;184;105m'
    C_ERR=$'\033[38;2;224;97;92m'
    C_DIM=$'\033[38;2;143;129;128m'
else
    C_RESET="" C_INFO="" C_OK="" C_WARN="" C_ERR="" C_DIM=""
fi

info() { printf '%s[INFO]%s %s\n' "${C_INFO}" "${C_RESET}" "$*"; }
ok()   { printf '%s[OK]%s   %s\n' "${C_OK}" "${C_RESET}" "$*"; }
warn() { printf '%s[WARN]%s %s\n' "${C_WARN}" "${C_RESET}" "$*"; }
err()  { printf '%s[ERR]%s  %s\n' "${C_ERR}" "${C_RESET}" "$*" >&2; }

on_error() {
    local line="$1"
    local cmd="$2"
    err "Installer failed at line ${line}: ${cmd}"
    exit 1
}
trap 'on_error "${LINENO}" "${BASH_COMMAND}"' ERR

run_cmd() {
    if [[ ${DRY_RUN} -eq 1 ]]; then
        printf '%s[DRY]%s  %s\n' "${C_DIM}" "${C_RESET}" "$*"
    else
        "$@"
    fi
}

usage() {
    cat <<EOF
Usage: ./install.sh [OPTIONS]

Idempotent installer for ${APP_NAME} (EndeavourOS + Hyprland + Quickshell).

Options:
  --dry-run          Print every planned action without modifying the system
  -y, --yes          Skip interactive confirmation prompts
  --skip-packages    Deploy configs, symlinks, and assets without pacman/AUR installs
  --git-quickshell   Install quickshell-git from AUR instead of official extra/quickshell
  --city <name>      Pre-seed weather city in ~/.config/quickshell/config.local.json
                     (default from config.json is "Baku"; use "auto" for IP detection)
  --theme <id>       Pre-seed active theme ID from config/quickshell/themes.json
                     (default: "crimson-fissure")
  --uninstall        Remove symlinks created by this repo and restore the latest backup
  -h, --help         Show this help message and exit
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run)
                DRY_RUN=1
                shift
                ;;
            -y|--yes)
                ASSUME_YES=1
                shift
                ;;
            --skip-packages)
                SKIP_PACKAGES=1
                shift
                ;;
            --git-quickshell)
                GIT_QUICKSHELL=1
                shift
                ;;
            --city)
                if [[ $# -lt 2 || -z "$2" ]]; then
                    err "--city requires a non-empty value."
                    exit 2
                fi
                CITY_OVERRIDE="$2"
                shift 2
                ;;
            --city=*)
                CITY_OVERRIDE="${1#*=}"
                if [[ -z "${CITY_OVERRIDE}" ]]; then
                    err "--city requires a non-empty value."
                    exit 2
                fi
                shift
                ;;
            --theme)
                if [[ $# -lt 2 || -z "$2" ]]; then
                    err "--theme requires a theme ID."
                    exit 2
                fi
                THEME_OVERRIDE="$2"
                shift 2
                ;;
            --theme=*)
                THEME_OVERRIDE="${1#*=}"
                if [[ -z "${THEME_OVERRIDE}" ]]; then
                    err "--theme requires a theme ID."
                    exit 2
                fi
                shift
                ;;
            --uninstall)
                UNINSTALL=1
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                err "Unknown option: $1"
                usage >&2
                exit 2
                ;;
        esac
    done
}

confirm() {
    local prompt="$1"
    if [[ ${ASSUME_YES} -eq 1 || ${DRY_RUN} -eq 1 ]]; then
        return 0
    fi
    local reply
    read -r -p "${prompt} [y/N] " reply || return 1
    [[ "${reply}" =~ ^[Yy]([Ee][Ss])?$ ]]
}

check_not_root() {
    if [[ ${EUID} -eq 0 ]]; then
        err "Do not run install.sh as root or with sudo."
        err "AUR helpers (yay/paru/makepkg) refuse root, and configs must target your user home."
        exit 1
    fi
}

check_distro() {
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        if [[ "${ID:-}" != "endeavouros" && "${ID:-}" != "arch" && "${ID_LIKE:-}" != *arch* ]]; then
            warn "Detected '${PRETTY_NAME:-unknown}'. This installer targets EndeavourOS / Arch Linux."
        fi
    fi
}

ensure_backup_dir() {
    if [[ -z "${BACKUP_DIR}" ]]; then
        BACKUP_DIR="${BACKUP_ROOT}/$(date +'%Y%m%d-%H%M%S')"
        run_cmd mkdir -p "${BACKUP_DIR}"
    fi
}

is_same_link() {
    local link_path="$1"
    local expected="$2"
    if [[ -L "${link_path}" ]]; then
        local current
        current="$(readlink -f "${link_path}" 2>/dev/null || readlink "${link_path}")"
        local target
        target="$(readlink -f "${expected}" 2>/dev/null || printf '%s' "${expected}")"
        [[ "${current}" == "${target}" ]]
        return
    fi
    return 1
}

deploy_link() {
    local src="$1"
    local dst="$2"
    local backup_name="$3"

    if is_same_link "${dst}" "${src}"; then
        ok "Already linked: ${dst} -> ${src}"
        return 0
    fi

    if [[ -e "${dst}" || -L "${dst}" ]]; then
        ensure_backup_dir
        info "Backing up ${dst} -> ${BACKUP_DIR}/${backup_name}"
        run_cmd mv "${dst}" "${BACKUP_DIR}/${backup_name}"
    fi

    run_cmd mkdir -p "$(dirname "${dst}")"
    info "Linking ${dst} -> ${src}"
    run_cmd ln -sfn "${src}" "${dst}"
}

install_packages() {
    if [[ ${SKIP_PACKAGES} -eq 1 ]]; then
        info "Skipping package installation (--skip-packages)."
        return 0
    fi

    local -a official_pkgs=(
        hyprland
        hyprpaper
        hyprlock
        hypridle
        hyprsunset
        hyprpolkitagent
        qt6-wayland
        qt6-declarative
        qt6-svg
        qt6-imageformats
        qt6-multimedia
        qt6-5compat
        xdg-desktop-portal-hyprland
        xdg-desktop-portal-gtk
        pipewire
        wireplumber
        pipewire-pulse
        playerctl
        brightnessctl
        bluez
        bluez-utils
        networkmanager
        kitty
        fuzzel
        grim
        slurp
        wl-clipboard
        cliphist
        jq
        curl
        socat
        python
        libnotify
        inter-font
        ttf-jetbrains-mono-nerd
        noto-fonts
        noto-fonts-emoji
        papirus-icon-theme
    )

    if [[ ${GIT_QUICKSHELL} -eq 0 ]]; then
        official_pkgs=(hyprland quickshell "${official_pkgs[@]:1}")
    fi

    if ! command -v pacman >/dev/null 2>&1; then
        if [[ ${DRY_RUN} -eq 1 ]]; then
            warn "pacman not found in PATH (showing dry-run command anyway)."
        else
            err "pacman not found. Use --skip-packages on non-Arch hosts."
            exit 1
        fi
    fi

    local -a pacman_flags=(-Syu --needed)
    if [[ ${ASSUME_YES} -eq 1 ]]; then
        pacman_flags+=(--noconfirm)
    fi

    info "Installing official EndeavourOS / Arch packages (${#official_pkgs[@]})..."
    run_cmd sudo pacman "${pacman_flags[@]}" "${official_pkgs[@]}"

    if [[ ${GIT_QUICKSHELL} -eq 1 ]]; then
        install_aur_quickshell
    fi
}

install_aur_quickshell() {
    local helper=""
    if command -v yay >/dev/null 2>&1; then
        helper="yay"
    elif command -v paru >/dev/null 2>&1; then
        helper="paru"
    fi

    if [[ -z "${helper}" ]]; then
        info "No AUR helper found; bootstrapping yay-bin..."
        local -a dep_flags=(-S --needed)
        [[ ${ASSUME_YES} -eq 1 ]] && dep_flags+=(--noconfirm)
        run_cmd sudo pacman "${dep_flags[@]}" base-devel git
        local tmp_dir
        if [[ ${DRY_RUN} -eq 1 ]]; then
            tmp_dir="/tmp/yay-bin-dry-run"
        else
            tmp_dir="$(mktemp -d)"
        fi
        run_cmd git clone https://aur.archlinux.org/yay-bin.git "${tmp_dir}/yay-bin"
        local makepkg_suffix=""
        if [[ ${ASSUME_YES} -eq 1 ]]; then
            makepkg_suffix=" --noconfirm"
        fi
        if [[ ${DRY_RUN} -eq 1 ]]; then
            printf '%s[DRY]%s  (cd %s/yay-bin && makepkg -si%s)\n' "${C_DIM}" "${C_RESET}" "${tmp_dir}" "${makepkg_suffix}"
        else
            (
                cd "${tmp_dir}/yay-bin"
                if [[ ${ASSUME_YES} -eq 1 ]]; then
                    makepkg -si --noconfirm
                else
                    makepkg -si
                fi
            )
        fi
        run_cmd rm -rf "${tmp_dir}"
        helper="yay"
    fi

    local -a aur_flags=(-S --needed)
    [[ ${ASSUME_YES} -eq 1 ]] && aur_flags+=(--noconfirm)
    info "Installing quickshell-git from AUR via ${helper}..."
    run_cmd "${helper}" "${aur_flags[@]}" quickshell-git
}

deploy_configs() {
    info "Deploying dotfiles to ${CONFIG_HOME}..."
    run_cmd mkdir -p "${CONFIG_HOME}"

    local name
    for name in "${TARGETS[@]}"; do
        deploy_link "${REPO_DIR}/config/${name}" "${CONFIG_HOME}/${name}" "${name}"
    done

    deploy_link "${REPO_DIR}/assets" "${ASSETS_LINK}" "assets"

    local local_cfg="${CONFIG_HOME}/quickshell/config.local.json"
    if [[ -n "${CITY_OVERRIDE}" || -n "${THEME_OVERRIDE}" ]]; then
        if [[ -n "${THEME_OVERRIDE}" ]]; then
            local py_bin=""
            if command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then
                py_bin="python3"
            elif command -v python >/dev/null 2>&1 && python --version >/dev/null 2>&1; then
                py_bin="python"
            fi
            if [[ -n "${py_bin}" && -f "${REPO_DIR}/config/quickshell/themes.json" ]]; then
                if ! "${py_bin}" - "${REPO_DIR}/config/quickshell/themes.json" "${THEME_OVERRIDE}" <<'PY'
import json, sys
from pathlib import Path
ids = [t.get("id") for t in json.loads(Path(sys.argv[1]).read_text(encoding="utf-8")).get("themes", [])]
if sys.argv[2] not in ids:
    print(", ".join(str(i) for i in ids if i))
    sys.exit(1)
PY
                then
                    err "Unknown theme '${THEME_OVERRIDE}' passed to --theme (see available IDs above)."
                    exit 2
                fi
            fi
        fi
        info "Updating local overrides in ${local_cfg}..."
        if [[ ${DRY_RUN} -eq 1 ]]; then
            printf '%s[DRY]%s  update %s (city=%s theme=%s)\n' "${C_DIM}" "${C_RESET}" "${local_cfg}" "${CITY_OVERRIDE:-<keep>}" "${THEME_OVERRIDE:-<keep>}"
        else
            python3 - "${local_cfg}" "${CITY_OVERRIDE}" "${THEME_OVERRIDE}" <<'PY'
import json
import sys
from pathlib import Path

cfg_path = Path(sys.argv[1])
city = sys.argv[2]
theme = sys.argv[3]
data = {}
if cfg_path.is_file():
    try:
        loaded = json.loads(cfg_path.read_text(encoding="utf-8"))
        if isinstance(loaded, dict):
            data = loaded
    except Exception:
        data = {}
if city:
    data["city"] = city
if theme:
    data["theme"] = theme
cfg_path.parent.mkdir(parents=True, exist_ok=True)
cfg_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY
        fi
    elif [[ ! -f "${local_cfg}" ]]; then
        info "Creating empty untracked override file ${local_cfg}..."
        if [[ ${DRY_RUN} -eq 1 ]]; then
            printf '%s[DRY]%s  write {} -> %s\n' "${C_DIM}" "${C_RESET}" "${local_cfg}"
        else
            printf '{}\n' > "${local_cfg}"
        fi
    fi

    info "Ensuring executable permissions on helper scripts..."
    run_cmd chmod +x "${REPO_DIR}/install.sh"
    if [[ -d "${REPO_DIR}/scripts" ]]; then
        while IFS= read -r -d '' script; do
            run_cmd chmod +x "${script}"
        done < <(find "${REPO_DIR}/scripts" -maxdepth 1 -type f -name '*.sh' -print0)
    fi
    if [[ -d "${REPO_DIR}/config/hypr/scripts" ]]; then
        while IFS= read -r -d '' script; do
            run_cmd chmod +x "${script}"
        done < <(find "${REPO_DIR}/config/hypr/scripts" -maxdepth 1 -type f -name '*.sh' -print0)
    fi
    if [[ -d "${REPO_DIR}/config/quickshell/scripts" ]]; then
        while IFS= read -r -d '' script; do
            run_cmd chmod +x "${script}"
        done < <(find "${REPO_DIR}/config/quickshell/scripts" -maxdepth 1 -type f \( -name '*.py' -o -name '*.sh' \) -print0)
    fi

    info "Initializing local theme overrides (set-theme.sh --init-only)..."
    if [[ -n "${THEME_OVERRIDE}" ]]; then
        run_cmd "${REPO_DIR}/config/hypr/scripts/set-theme.sh" "${THEME_OVERRIDE}" --init-only
    else
        run_cmd "${REPO_DIR}/config/hypr/scripts/set-theme.sh" --init-only
    fi
}

enable_services() {
    if [[ ! -d /run/systemd/system ]] || ! command -v systemctl >/dev/null 2>&1; then
        warn "Active systemd init not detected; skipping service enablement."
        return 0
    fi

    local svc
    for svc in NetworkManager bluetooth; do
        if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1; then
            if ! systemctl is-enabled "${svc}.service" >/dev/null 2>&1; then
                info "Enabling system service ${svc}.service..."
                run_cmd sudo systemctl enable --now "${svc}.service" || warn "Could not start ${svc}.service now."
            else
                ok "System service already enabled: ${svc}.service"
            fi
        fi
    done

    if [[ -n "${XDG_RUNTIME_DIR:-}" && -S "${XDG_RUNTIME_DIR}/bus" ]]; then
        local usvc
        for usvc in pipewire wireplumber pipewire-pulse; do
            if systemctl --user list-unit-files "${usvc}.service" >/dev/null 2>&1; then
                info "Enabling user service ${usvc}..."
                run_cmd systemctl --user enable --now "${usvc}.service" || warn "Could not start user unit ${usvc}."
            fi
        done
    else
        warn "No user D-Bus session detected; enable PipeWire after logging in:"
        warn "  systemctl --user enable --now pipewire wireplumber pipewire-pulse"
    fi
}

check_wayland_session() {
    if [[ -f /usr/share/wayland-sessions/hyprland.desktop ]]; then
        ok "Wayland session entry found: /usr/share/wayland-sessions/hyprland.desktop"
    else
        warn "Wayland session /usr/share/wayland-sessions/hyprland.desktop not found yet (installed by hyprland)."
    fi
}

uninstall_rice() {
    info "Uninstalling ${APP_NAME} symlinks..."
    local name
    for name in "${TARGETS[@]}"; do
        local dst="${CONFIG_HOME}/${name}"
        if is_same_link "${dst}" "${REPO_DIR}/config/${name}"; then
            info "Removing symlink ${dst}"
            run_cmd rm -f "${dst}"
        else
            warn "Leaving ${dst} untouched (not symlinked to this repo)."
        fi
    done

    if is_same_link "${ASSETS_LINK}" "${REPO_DIR}/assets"; then
        info "Removing symlink ${ASSETS_LINK}"
        run_cmd rm -f "${ASSETS_LINK}"
    fi

    if [[ -d "${BACKUP_ROOT}" ]]; then
        local latest
        latest="$(find "${BACKUP_ROOT}" -mindepth 1 -maxdepth 1 -type d | sort | tail -n 1 || true)"
        if [[ -n "${latest}" ]]; then
            info "Restoring latest backup from ${latest}..."
            for name in "${TARGETS[@]}"; do
                if [[ -e "${latest}/${name}" || -L "${latest}/${name}" ]]; then
                    if [[ ! -e "${CONFIG_HOME}/${name}" && ! -L "${CONFIG_HOME}/${name}" ]]; then
                        run_cmd mv "${latest}/${name}" "${CONFIG_HOME}/${name}"
                        ok "Restored ${CONFIG_HOME}/${name}"
                    else
                        warn "Cannot restore ${name}: ${CONFIG_HOME}/${name} already exists."
                    fi
                fi
            done
            if [[ -e "${latest}/assets" || -L "${latest}/assets" ]]; then
                if [[ ! -e "${ASSETS_LINK}" && ! -L "${ASSETS_LINK}" ]]; then
                    run_cmd mkdir -p "$(dirname "${ASSETS_LINK}")"
                    run_cmd mv "${latest}/assets" "${ASSETS_LINK}"
                    ok "Restored ${ASSETS_LINK}"
                fi
            fi
        else
            info "No previous backups found in ${BACKUP_ROOT}."
        fi
    fi

    ok "Uninstall complete."
}

main() {
    parse_args "$@"
    check_not_root
    check_distro

    if [[ ${UNINSTALL} -eq 1 ]]; then
        if confirm "Remove ${APP_NAME} symlinks and restore latest backup (if present)?"; then
            uninstall_rice
        else
            info "Uninstall cancelled."
        fi
        exit 0
    fi

    info "Preparing to install ${APP_NAME} from ${REPO_DIR}"
    if [[ ${DRY_RUN} -eq 1 ]]; then
        warn "Running in DRY-RUN mode; no changes will be written."
    fi

    if ! confirm "Proceed with installation?"; then
        info "Installation cancelled."
        exit 0
    fi

    install_packages
    deploy_configs
    enable_services
    check_wayland_session

    printf '\n'
    ok "Installation complete!"
    if [[ -n "${BACKUP_DIR}" ]]; then
        info "Previous configs backed up to: ${BACKUP_DIR}"
    fi
    info "Run './scripts/doctor.sh' to verify runtime readiness, then select Hyprland at login (or run 'start-hyprland')."
}

main "$@"
