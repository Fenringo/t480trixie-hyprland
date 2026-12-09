#!/usr/bin/env bash
# Modular Hyprland rice installer for Lenovo ThinkPad T480 (Debian 13 Trixie)
# Fetches config and helper files from GitHub, or uses local files when run inside a clone.
# Usage: bash install.sh [--only section[,section...]] [--list] [--remote] [--repo owner/repo] [--branch main]
set -euo pipefail

DEFAULT_REPO="CoolLazerz9986/t480trixie-hyprland"
DEFAULT_BRANCH="main"
DEFAULT_WAYBAR_STYLE="rounded"
DEFAULT_WAYBAR_BORDER="0"
DEFAULT_PLYMOUTH_STYLE="ring"

RICE_REPO="${RICE_REPO:-$DEFAULT_REPO}"
RICE_BRANCH="${RICE_BRANCH:-$DEFAULT_BRANCH}"
RICE_REMOTE="${RICE_REMOTE:-0}"
SELECTED_SECTIONS=()

ALL_SECTIONS=(
    "hyprland:01-hyprland.sh:Hyprland config, idle, lock screen, and Alt+Tab shim"
    "greeter:02-greeter.sh:Catppuccin Mocha greetd + cage + gtkgreet login screen"
    "waybar:03-waybar.sh:Minimal Waybar (rounded/flush), outer border, and tray popup"
    "desktop:04-desktop-apps.sh:Fuzzel fallback config, Mako notifications, and Kitty terminal"
    "scripts:05-scripts.sh:Unified sysmenu daemon, systemd watchdog, and helper scripts"
    "theming:06-theming.sh:GTK 3/4, Qt6 (qt6ct), and Qt5 (qt5ct) Catppuccin Mocha palette"
    "system:07-system.sh:Package check, optional HyprMod, Plymouth splash, and firewall"
)

usage() {
    cat <<EOF
Usage: bash install.sh [options]

Options:
  --only <list>       Run only selected sections (comma-separated or repeated)
  --list              Show available sections and exit
  --remote            Fetch files from GitHub even when running inside a local clone
  --repo <owner/name> Override GitHub repository (default: $DEFAULT_REPO)
  --branch <branch>   Override GitHub branch or tag (default: $DEFAULT_BRANCH)
  -h, --help          Show this help message

Environment overrides:
  RICE_REPO           GitHub repo (default: $DEFAULT_REPO)
  RICE_BRANCH         GitHub branch/tag (default: $DEFAULT_BRANCH)
  RICE_REMOTE=1       Force remote fetch from GitHub
  WAYBAR_STYLE        rounded | flush (default: $DEFAULT_WAYBAR_STYLE)
  WAYBAR_BORDER       0 | 1 outer border line (default: $DEFAULT_WAYBAR_BORDER)
  INSTALL_HYPRMOD=1   Also install HyprMod GTK settings app via pipx

Examples:
  bash install.sh
  bash install.sh --only waybar
  WAYBAR_STYLE=flush WAYBAR_BORDER=1 bash install.sh --only hyprland,waybar
  curl -fsSL https://raw.githubusercontent.com/$DEFAULT_REPO/$DEFAULT_BRANCH/install.sh | bash
EOF
}

list_sections() {
    local entry name script desc
    printf "Available sections:\n"
    for entry in "${ALL_SECTIONS[@]}"; do
        IFS=':' read -r name script desc <<< "$entry"
        printf "  %-10s (%-18s) %s\n" "$name" "modules/$script" "$desc"
    done
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --only)
            [ "$#" -ge 2 ] || { echo "Missing argument for --only" >&2; exit 1; }
            IFS=',' read -r -a _parts <<< "$2"
            SELECTED_SECTIONS+=("${_parts[@]}")
            shift 2
            ;;
        --only=*)
            IFS=',' read -r -a _parts <<< "${1#--only=}"
            SELECTED_SECTIONS+=("${_parts[@]}")
            shift
            ;;
        --list)
            list_sections
            exit 0
            ;;
        --remote)
            RICE_REMOTE="1"
            shift
            ;;
        --repo)
            [ "$#" -ge 2 ] || { echo "Missing argument for --repo" >&2; exit 1; }
            RICE_REPO="$2"
            shift 2
            ;;
        --repo=*)
            RICE_REPO="${1#--repo=}"
            shift
            ;;
        --branch)
            [ "$#" -ge 2 ] || { echo "Missing argument for --branch" >&2; exit 1; }
            RICE_BRANCH="$2"
            shift 2
            ;;
        --branch=*)
            RICE_BRANCH="${1#--branch=}"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1 (try --help)" >&2
            exit 1
            ;;
    esac
done

# Reject root execution after handling --help / --list
[ "$(id -u)" -ne 0 ] || { echo "Run without sudo." >&2; exit 1; }

# Validate repository slug and branch name
case "$RICE_REPO" in
    *..*|/*|*/) echo "Invalid RICE_REPO='$RICE_REPO'." >&2; exit 1 ;;
esac
if ! [[ "$RICE_REPO" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]]; then
    echo "Invalid RICE_REPO='$RICE_REPO' (expected owner/repo)." >&2
    exit 1
fi
case "$RICE_BRANCH" in
    *..*|/*|*/) echo "Invalid RICE_BRANCH='$RICE_BRANCH'." >&2; exit 1 ;;
esac
if ! [[ "$RICE_BRANCH" =~ ^[A-Za-z0-9._/-]+$ ]]; then
    echo "Invalid RICE_BRANCH='$RICE_BRANCH'." >&2
    exit 1
fi

# Detect local clone when invoked from disk (safe when piped via curl | bash)
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
RICE_LOCAL_DIR=""
if [ "$RICE_REMOTE" != "1" ] && [ -n "$SCRIPT_PATH" ] && [ -f "$SCRIPT_PATH" ]; then
    _candidate="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
    if [ -f "$_candidate/lib/common.sh" ] && [ -d "$_candidate/config" ] && [ -d "$_candidate/bin" ]; then
        RICE_LOCAL_DIR="$_candidate"
    fi
fi

RICE_RAW_BASE="https://raw.githubusercontent.com/${RICE_REPO}/${RICE_BRANCH}"
RICE_TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/t480-rice.XXXXXX")"
trap 'rm -rf "$RICE_TMP_DIR"' EXIT

bootstrap_fetch() {
    local rel="$1" dest="$2"
    if [ -n "$RICE_LOCAL_DIR" ]; then
        cp "$RICE_LOCAL_DIR/$rel" "$dest"
        return 0
    fi
    local url="${RICE_RAW_BASE}/${rel}"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$dest" || {
            echo "Failed to download: $url" >&2
            echo "Make sure the modular folders (lib/, modules/, config/, bin/) are pushed to ${RICE_REPO} (${RICE_BRANCH})." >&2
            exit 1
        }
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$dest" "$url" || {
            echo "Failed to download: $url" >&2
            echo "Make sure the modular folders (lib/, modules/, config/, bin/) are pushed to ${RICE_REPO} (${RICE_BRANCH})." >&2
            exit 1
        }
    else
        echo "Missing curl or wget. Install curl first: sudo apt install -y curl" >&2
        exit 1
    fi
}

C="$HOME/.config"
STAMP="$(date +%s)"
export C STAMP RICE_REPO RICE_BRANCH RICE_RAW_BASE RICE_LOCAL_DIR RICE_TMP_DIR DEFAULT_PLYMOUTH_STYLE

bootstrap_fetch "lib/common.sh" "$RICE_TMP_DIR/common.sh"
# shellcheck source=lib/common.sh
source "$RICE_TMP_DIR/common.sh"

# Resolve selected modules
RUN_LIST=()
if [ "${#SELECTED_SECTIONS[@]}" -eq 0 ]; then
    for entry in "${ALL_SECTIONS[@]}"; do
        IFS=':' read -r name _ _ <<< "$entry"
        RUN_LIST+=("$name")
    done
else
    for req in "${SELECTED_SECTIONS[@]}"; do
        found="0"
        for entry in "${ALL_SECTIONS[@]}"; do
            IFS=':' read -r name _ _ <<< "$entry"
            if [ "$req" = "$name" ]; then
                RUN_LIST+=("$name")
                found="1"
                break
            fi
        done
        if [ "$found" = "0" ]; then
            echo "Unknown section: '$req'. Run with --list to see valid sections." >&2
            exit 1
        fi
    done
fi

needs_waybar_prompts="0"
for s in "${RUN_LIST[@]}"; do
    if [ "$s" = "waybar" ] || [ "$s" = "hyprland" ]; then
        needs_waybar_prompts="1"
        break
    fi
done

if [ "$needs_waybar_prompts" = "1" ]; then
    prompt_waybar_options "$DEFAULT_WAYBAR_STYLE" "$DEFAULT_WAYBAR_BORDER"
fi

if [ -n "$RICE_LOCAL_DIR" ]; then
    log_step "Source: local directory ($RICE_LOCAL_DIR)"
else
    log_step "Source: GitHub ($RICE_REPO @ $RICE_BRANCH)"
fi

for target in "${RUN_LIST[@]}"; do
    for entry in "${ALL_SECTIONS[@]}"; do
        IFS=':' read -r name script desc <<< "$entry"
        if [ "$name" = "$target" ]; then
            log_step "Section: $name ($desc)"
            mod_file="$RICE_TMP_DIR/$script"
            fetch_repo_file "modules/$script" "$mod_file"
            # shellcheck disable=SC1090
            source "$mod_file"
            break
        fi
    done
done

if [ "${#SELECTED_SECTIONS[@]}" -eq 0 ]; then
    echo "Done. Now reboot: sudo reboot"
else
    echo "Done. Updated section(s): ${RUN_LIST[*]}"
fi
