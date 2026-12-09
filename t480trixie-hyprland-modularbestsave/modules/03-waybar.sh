#!/usr/bin/env bash
# Section 03: Minimal unified Waybar (rounded or flush), outer border, and tray popup drawer.

mkdir -p "$C/waybar" "$HOME/.local/bin"

wb_style="${WAYBAR_STYLE:-rounded}"
wb_border="${WAYBAR_BORDER:-0}"

install_cfg "config/waybar/${wb_style}/config.jsonc" "$C/waybar/config.jsonc"
install_cfg "config/waybar/${wb_style}/style.css" "$C/waybar/style.css"

if [ "$wb_border" = "1" ]; then
    if [ "$wb_style" = "flush" ]; then
        printf '\nwindow#waybar {\n  border-bottom: 1px solid #313244;\n}\n' >> "$C/waybar/style.css"
    else
        printf '\nwindow#waybar > box {\n  border: 1px solid #313244;\n}\n' >> "$C/waybar/style.css"
    fi
fi

install_cfg "config/waybar/${wb_style}/tray-popup.jsonc" "$C/waybar/tray-popup.jsonc"
install_cfg "config/waybar/tray-popup.css" "$C/waybar/tray-popup.css"

if [ "$wb_style" = "flush" ]; then
    sed -i \
        -e '/\.modules-right {/,/}/ s/border-radius: [0-9]\+px;/border-radius: 0px;/' \
        -e '/#tray > button {/,/}/ s/border-radius: [0-9]\+px;/border-radius: 0px;/' \
        -e '/#tray menu {/,/}/ s/border-radius: [0-9]\+px;/border-radius: 0px;/' \
        -e '/tooltip > box {/,/}/ s/border-radius: [0-9]\+px;/border-radius: 0px;/' \
        "$C/waybar/tray-popup.css"
fi

install_bin "bin/tray-drawer-toggle"
rm -f "$HOME/.local/bin/tray-backdrop"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v waybar >/dev/null 2>&1; then
    wb_user="$(id -un)"
    wb_runtime="${XDG_RUNTIME_DIR:-/tmp/sysmenu-$(id -u)}"
    mkdir -p "$wb_runtime" && chmod 700 "$wb_runtime" 2>/dev/null || true
    rm -f "$wb_runtime/waybar-tray-open" "$wb_runtime/waybar-tray-backdrop.pid" "$wb_runtime/waybar-tray-backdrop.fifo"
    pkill -u "$wb_user" -f '[l]ocal/bin/tray-backdrop' 2>/dev/null || true
    pkill -u "$wb_user" -x nm-applet 2>/dev/null || true
    pkill -u "$wb_user" -x waybar 2>/dev/null || true
    for _ in $(seq 1 20); do
        if ! pgrep -u "$wb_user" -x waybar >/dev/null && ! pgrep -u "$wb_user" -f '[l]ocal/bin/tray-backdrop' >/dev/null; then
            break
        fi
        sleep 0.05
    done
    setsid waybar >/dev/null 2>&1 </dev/null &
    setsid waybar -c "$C/waybar/tray-popup.jsonc" -s "$C/waybar/tray-popup.css" >/dev/null 2>&1 </dev/null &
    if [ -x "$HOME/.local/bin/sysmenu" ]; then
        "$HOME/.local/bin/sysmenu" start >/dev/null 2>&1 || true
    fi
fi
