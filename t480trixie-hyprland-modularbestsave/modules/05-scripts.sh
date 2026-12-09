#!/usr/bin/env bash
# Section 05: Unified system menus daemon (sysmenu), systemd watchdog unit, and user helper scripts.

mkdir -p "$HOME/.local/bin" "$HOME/Videos" "$C/systemd/user"

install_cfg "config/systemd/user/sysmenu.service" "$C/systemd/user/sysmenu.service"

for script_name in \
    sysmenu-daemon \
    sysmenu \
    osd \
    battery-notify \
    rec-toggle \
    screenshot \
    keybinds \
    power-menu \
    alttab \
    tray-drawer-toggle \
    apply-theme; do
    install_bin "bin/$script_name"
done

# Clean up deprecated standalone daemons and removed window-switcher on upgrade
rm -f \
    "$HOME/.local/bin/power-menu-daemon" \
    "$HOME/.local/bin/alttab-daemon" \
    "$HOME/.local/bin/tray-backdrop" \
    "$HOME/.local/bin/window-switcher"

if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload >/dev/null 2>&1 || true
fi

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    pkill -f "$HOME/.local/bin/battery-notify" 2>/dev/null || true
    setsid "$HOME/.local/bin/battery-notify" >/dev/null 2>&1 </dev/null &

    if ! "$HOME/.local/bin/sysmenu" restart; then
        echo "Warning: sysmenu-daemon failed to start (fuzzel fallback will be used). Run: sysmenu logs"
    fi
fi
