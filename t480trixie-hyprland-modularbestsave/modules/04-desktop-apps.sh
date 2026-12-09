#!/usr/bin/env bash
# Section 04: Desktop app configs (Fuzzel launcher, Mako notifications, Kitty terminal).

mkdir -p "$C/fuzzel" "$C/mako" "$C/kitty"

install_cfg "config/fuzzel/fuzzel.ini" "$C/fuzzel/fuzzel.ini"
install_cfg "config/mako/config" "$C/mako/config"
install_cfg "config/kitty/kitty.conf" "$C/kitty/kitty.conf"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v makoctl >/dev/null 2>&1; then
    makoctl reload >/dev/null 2>&1 || true
fi
