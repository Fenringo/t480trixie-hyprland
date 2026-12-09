#!/usr/bin/env bash
# Shared helper library for modular t480trixie-hyprland installer.

log_step() {
    printf '\n==> %s\n' "$1"
}

backup() {
    if [ -e "$1" ]; then
        cp "$1" "$1.bak-$STAMP"
    fi
}

fetch_repo_file() {
    local rel="$1" dest="$2"
    local tmp="${RICE_TMP_DIR}/dl.$(printf '%s' "$rel" | tr '/' '_').$$"

    if [ -n "${RICE_LOCAL_DIR:-}" ]; then
        if [ ! -f "$RICE_LOCAL_DIR/$rel" ]; then
            echo "Missing local file: $RICE_LOCAL_DIR/$rel" >&2
            return 1
        fi
        cp "$RICE_LOCAL_DIR/$rel" "$tmp"
    else
        local url="${RICE_RAW_BASE}/${rel}"
        if command -v curl >/dev/null 2>&1; then
            curl -fsSL "$url" -o "$tmp" || {
                rm -f "$tmp"
                echo "Failed to fetch: $url" >&2
                return 1
            }
        elif command -v wget >/dev/null 2>&1; then
            wget -qO "$tmp" "$url" || {
                rm -f "$tmp"
                echo "Failed to fetch: $url" >&2
                return 1
            }
        else
            echo "Missing curl or wget." >&2
            return 1
        fi
    fi

    mkdir -p "$(dirname "$dest")"
    mv "$tmp" "$dest"
}

install_cfg() {
    local rel="$1" dest="$2" mode="${3:-0644}"
    local staged="${RICE_TMP_DIR}/stage.$(printf '%s' "$rel" | tr '/' '_').$$"
    fetch_repo_file "$rel" "$staged"
    mkdir -p "$(dirname "$dest")"
    backup "$dest"
    mv "$staged" "$dest"
    chmod "$mode" "$dest"
    printf '  [cfg] %s\n' "${dest/#$HOME/\~}"
}

install_bin() {
    local rel="$1" name="${2:-$(basename "$1")}"
    local dest="$HOME/.local/bin/$name"
    install_cfg "$rel" "$dest" 0755
}

prompt_waybar_options() {
    local default_style="${1:-rounded}"
    local default_border="${2:-0}"

    if [ -z "${WAYBAR_STYLE:-}" ]; then
        if [ -t 0 ]; then
            if [ "$default_style" = "flush" ]; then
                printf "Waybar style: [1] Rounded (floating, fitted to gaps)  [2] Flush (full-width, flat) [2]: "
                read -r wb_choice || true
                case "${wb_choice:-2}" in
                    1|rounded|r|R) WAYBAR_STYLE="rounded" ;;
                    *) WAYBAR_STYLE="flush" ;;
                esac
            else
                printf "Waybar style: [1] Rounded (floating, fitted to gaps)  [2] Flush (full-width, flat) [1]: "
                read -r wb_choice || true
                case "${wb_choice:-1}" in
                    2|flush|f|F) WAYBAR_STYLE="flush" ;;
                    *) WAYBAR_STYLE="rounded" ;;
                esac
            fi
        else
            WAYBAR_STYLE="$default_style"
        fi
    fi
    case "$WAYBAR_STYLE" in
        rounded|flush) ;;
        *) echo "Invalid WAYBAR_STYLE='$WAYBAR_STYLE' (use 'rounded' or 'flush')." >&2; exit 1 ;;
    esac
    echo "Waybar style: $WAYBAR_STYLE"

    if [ -z "${WAYBAR_BORDER:-}" ]; then
        if [ -t 0 ]; then
            if [ "$default_border" = "1" ]; then
                printf "Waybar outer border line? [Y/n]: "
                read -r wb_border_ans || true
                case "${wb_border_ans:-Y}" in
                    [Nn]*|0|off|OFF|false) WAYBAR_BORDER="0" ;;
                    *) WAYBAR_BORDER="1" ;;
                esac
            else
                printf "Waybar outer border line? [y/N]: "
                read -r wb_border_ans || true
                case "${wb_border_ans:-N}" in
                    [Yy]*|1|on|ON|true) WAYBAR_BORDER="1" ;;
                    *) WAYBAR_BORDER="0" ;;
                esac
            fi
        else
            WAYBAR_BORDER="$default_border"
        fi
    fi
    case "$WAYBAR_BORDER" in
        1|y|Y|yes|YES|on|ON|true) WAYBAR_BORDER="1" ;;
        0|n|N|no|NO|off|OFF|false) WAYBAR_BORDER="0" ;;
        *) echo "Invalid WAYBAR_BORDER='$WAYBAR_BORDER' (use '0' or '1')." >&2; exit 1 ;;
    esac
    echo "Waybar outer border: $([ "$WAYBAR_BORDER" = "1" ] && echo on || echo off)"

    export WAYBAR_STYLE WAYBAR_BORDER
}
