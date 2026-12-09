#!/usr/bin/env bash
# Writes the Hyprland rice into ~/.config. Run as your normal user: bash rice-setup.sh
# Variant: Enhanced (rice-setup(8).sh — cage+gtkgreet + minimal blurred hyprlock)
# Accent: #cba6f7 (203, 166, 247) · Secondary: #89b4fa · Scale: 1.25
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Run without sudo."; exit 1; }
C="$HOME/.config"
mkdir -p "$C"/{hypr,waybar,fuzzel,mako,kitty,greetd} "$HOME/Pictures/Screenshots"
stamp=$(date +%s)
backup() { if [ -e "$1" ]; then cp "$1" "$1.bak-$stamp"; fi; }

DEFAULT_WAYBAR_STYLE="rounded"
if [ -z "${WAYBAR_STYLE:-}" ]; then
    if [ -t 0 ]; then
        if [ "$DEFAULT_WAYBAR_STYLE" = "flush" ]; then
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
        WAYBAR_STYLE="$DEFAULT_WAYBAR_STYLE"
    fi
fi
case "$WAYBAR_STYLE" in
    rounded|flush) ;;
    *) echo "Invalid WAYBAR_STYLE='$WAYBAR_STYLE' (use 'rounded' or 'flush')." >&2; exit 1 ;;
esac
echo "Waybar style: $WAYBAR_STYLE"

DEFAULT_WAYBAR_BORDER="0"
if [ -z "${WAYBAR_BORDER:-}" ]; then
    if [ -t 0 ]; then
        if [ "$DEFAULT_WAYBAR_BORDER" = "1" ]; then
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
        WAYBAR_BORDER="$DEFAULT_WAYBAR_BORDER"
    fi
fi
case "$WAYBAR_BORDER" in
    1|y|Y|yes|YES|on|ON|true) WAYBAR_BORDER="1" ;;
    0|n|N|no|NO|off|OFF|false) WAYBAR_BORDER="0" ;;
    *) echo "Invalid WAYBAR_BORDER='$WAYBAR_BORDER' (use '0' or '1')." >&2; exit 1 ;;
esac
echo "Waybar outer border: $([ "$WAYBAR_BORDER" = "1" ] && echo on || echo off)"

backup "$C/hypr/hyprland.lua"
cat > "$C/hypr/hyprland.lua" <<'RICE_EOF'
-- ~/.config/hypr/hyprland.lua  (Catppuccin Mocha, ThinkPad T480)
local mod      = "SUPER"
local terminal = "kitty"
local menu     = "fuzzel"
local files    = "thunar"
local browser  = "firefox-esr"

-- Screen: use scale 1.5 on the WQHD panel
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.25 })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start hyprpolkitagent")
    hl.exec_cmd("waybar")
    hl.exec_cmd("sh -c 'rm -f \"${XDG_RUNTIME_DIR:-/tmp}/waybar-tray-open\"; exec waybar -c \"$HOME/.config/waybar/tray-popup.jsonc\" -s \"$HOME/.config/waybar/tray-popup.css\"'")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --tray")
    hl.exec_cmd("sh -c '$HOME/.local/bin/apply-theme'")
    hl.exec_cmd("sh -c '$HOME/.local/bin/battery-notify'")
    hl.exec_cmd("sh -c '$HOME/.local/bin/alttab-daemon'")
    hl.exec_cmd("sh -c '$HOME/.local/bin/power-menu-daemon'")
    hl.exec_cmd("sh -c 'command -v opensnitch-ui >/dev/null 2>&1 && ! pgrep -u \"$(id -un)\" -f \"[b]in/opensnitch-ui\" >/dev/null 2>&1 && sleep 2 && exec env QT_QPA_PLATFORMTHEME=qt5ct opensnitch-ui'")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("sh -c 'if [ -f ~/Pictures/wall.png ]; then exec swaybg -i ~/Pictures/wall.png -m fit -c \"#1e1e2e\"; elif [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill -c \"#1e1e2e\"; elif [ -f ~/Pictures/wall.jpeg ]; then exec swaybg -i ~/Pictures/wall.jpeg -m fill -c \"#1e1e2e\"; else exec swaybg -c \"#1e1e2e\"; fi'")
end)

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(cba6f7ff)", "rgba(89b4faff)" }, angle = 45 },
            inactive_border = "rgba(313244ff)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        inactive_opacity = 0.95,
        shadow = { enabled = false },
        blur = { enabled = true, size = 5, passes = 2 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = { natural_scroll = true },
    },
})

hl.curve("smooth", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "smooth", style = "popin 85%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "smooth", style = "slide" })

hl.layer_rule({ match = { namespace = "power-menu" }, no_anim = true })
hl.layer_rule({ match = { namespace = "alttab" }, no_anim = true })
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true })
hl.layer_rule({ match = { namespace = "waybar" }, no_anim = true })

-- OpenSnitch (Qt5 UI, class "opensnitch_ui" or "opensnitch-ui"): never tile its windows.
hl.window_rule({ name = "opensnitch-float", match = { class = "^(opensnitch[_-]ui)$" }, float = true })
-- The connection prompt (title "OpenSnitch"): keep its own compact size, park it
-- top-right under waybar and show it on every workspace. The stats window
-- ("OpenSnitch Network Statistics") does not match and just floats normally.
-- Fallback if the corner placement misbehaves: replace `move = ...` with `center = true`.
hl.window_rule({
    name = "opensnitch-prompt",
    match = { class = "^(opensnitch[_-]ui)$", title = "^OpenSnitch( v[0-9.]+)?$" },
    float = true,
    pin = true,
    move = { "monitor_w - window_w - 14", 52 },
})
-- gufw (GTK3 firewall GUI): float centered instead of stretching across the tile layout.
hl.window_rule({ name = "gufw-float", match = { class = "^(gufw(\\.py)?|Gufw)$" }, float = true, center = true })
hl.window_rule({ name = "nm-editor-float", match = { class = "^(nm-connection-editor)$" }, float = true, center = true })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Apps and session
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(files))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mod .. " + X", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/power-menu'"))
hl.bind(mod .. " + SHIFT + Escape", hl.dsp.exec_cmd("systemctl suspend"))
hl.bind(mod .. " + CTRL + SHIFT + Escape", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/rec-toggle'"))
hl.bind(mod .. " + CTRL + R", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/rec-toggle full'"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("sh -c 'sel=$(cliphist list | fuzzel --dmenu) && [ -n \"$sel\" ] && printf \"%s\\n\" \"$sel\" | cliphist decode | wl-copy'"))
hl.bind(mod .. " + slash", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/keybinds'"))
hl.bind(mod .. " + SHIFT + slash", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/keybinds'"))
hl.bind(mod .. " + F1", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/keybinds'"))
hl.bind(mod .. " + S", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/screenshot menu'"))
hl.bind("Print", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/screenshot full'"))
hl.bind(mod .. " + CTRL + S", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/screenshot full'"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/screenshot region-copy'"))

-- Focus and move: H J K L
for key, dir in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Window tools
hl.bind(mod .. " + C", hl.dsp.window.center())
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + Y", hl.dsp.window.pin())
hl.bind(mod .. " + T", hl.dsp.layout("togglesplit"))

-- Alt + Tab like Windows: hold Alt, tap Tab to move through windows (MRU first)
local function at(cmd) return hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/alttab " .. cmd .. "'") end
hl.bind("ALT + Tab", function()
    hl.dispatch(at("next"))
    hl.dispatch(hl.dsp.submap("alttab"))
end)
hl.bind("ALT + SHIFT + Tab", function()
    hl.dispatch(at("prev"))
    hl.dispatch(hl.dsp.submap("alttab"))
end)
hl.define_submap("alttab", function()
    hl.bind("ALT + Tab", at("next"), { repeating = true })
    hl.bind("ALT + SHIFT + Tab", at("prev"), { repeating = true })
    hl.bind("Tab", at("next"), { repeating = true })
    hl.bind("SHIFT + Tab", at("prev"), { repeating = true })
    local function commit()
        hl.dispatch(at("commit"))
        hl.dispatch(hl.dsp.submap("reset"))
    end
    for _, mods in ipairs({ "", "ALT + ", "ALT + SHIFT + ", "SHIFT + " }) do
        hl.bind(mods .. "Alt_L", commit, { release = true, transparent = true })
        hl.bind(mods .. "Alt_R", commit, { release = true, transparent = true })
    end
    for _, esc in ipairs({ "Escape", "ALT + Escape", "ALT + SHIFT + Escape" }) do
        hl.bind(esc, function()
            hl.dispatch(at("cancel"))
            hl.dispatch(hl.dsp.submap("reset"))
        end)
    end
end)

-- Searchable window menu (all workspaces): Super + Shift + Tab
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/window-switcher'"))
hl.bind(mod .. " + W", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Resize with keys: Super + Ctrl + H J K L
for key, d in pairs({ H = { -40, 0 }, J = { 0, 40 }, K = { 0, -40 }, L = { 40, 0 } }) do
    hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
end

-- Groups (tabs)
hl.bind(mod .. " + G", hl.dsp.group.toggle())
hl.bind(mod .. " + SHIFT + G", hl.dsp.group.next())

-- Scratchpad (special workspace)
hl.bind(mod .. " + minus", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + minus", hl.dsp.window.move({ workspace = "special:magic" }))

-- Workspace navigation
hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + bracketleft", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Notifications
hl.bind(mod .. " + N", hl.dsp.exec_cmd("makoctl dismiss"))
hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("makoctl restore"))

-- More screenshots
hl.bind(mod .. " + Print", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/screenshot full-copy'"))
hl.bind(mod .. " + ALT + S", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/screenshot region'"))

-- Media (playerctl)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ThinkPad media keys
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd volume up'"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd volume down'"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd volume mute'"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd mic mute'"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd brightness up'"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/osd brightness down'"), held)
RICE_EOF

# Window switcher menu (Super + Shift + Tab): lists all windows in fuzzel, needs jq
command -v jq >/dev/null || echo "Warning: jq is missing. Run: sudo apt install -y jq"
mkdir -p "$HOME/.local/bin"
backup "$HOME/.local/bin/window-switcher"
cat > "$HOME/.local/bin/window-switcher" <<'SW_EOF'
#!/usr/bin/env bash
clients=$(hyprctl clients -j | jq '[.[] | select(.mapped)]')
[ "$(printf '%s\n' "$clients" | jq 'length')" -gt 0 ] || exit 0
idx=$(printf '%s\n' "$clients" \
  | jq -r '
      def trunc($n): if length > $n then .[0:($n - 3)] + "..." else . end;
      .[]
      | (.class // "window") as $cls
      | (.title // "" | gsub("[\t\n]"; " ")) as $title
      | "[\(.workspace.name)] \($title | trunc(38))\u0000icon\u001f\($cls | ascii_downcase)"' \
  | fuzzel --dmenu --index --width=48 --prompt "window ")
[[ "$idx" =~ ^[0-9]+$ ]] || exit 0
addr=$(printf '%s\n' "$clients" | jq -r ".[$idx].address // empty")
[ -n "$addr" ] || exit 0
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
SW_EOF
chmod +x "$HOME/.local/bin/window-switcher"

# Alt + Tab daemon (GTK4 + gtk4-layer-shell): persistent 0%-CPU background overlay
backup "$HOME/.local/bin/alttab-daemon"
cat > "$HOME/.local/bin/alttab-daemon" <<'ATD_EOF'
#!/usr/bin/python3
"""Persistent GTK4 + gtk4-layer-shell Alt+Tab switcher daemon (0% idle CPU)."""
from ctypes import CDLL, RTLD_GLOBAL
import ctypes.util
import fcntl
import glob
import json
import os
import select
import stat
import subprocess
import sys
import threading

_loaded = False
_errs = []
_candidates = []
for _pat in (
    "/usr/lib/*/libgtk4-layer-shell*.so*",
    "/usr/lib/libgtk4-layer-shell*.so*",
    "/lib/*/libgtk4-layer-shell*.so*",
    "/usr/local/lib*/libgtk4-layer-shell*.so*",
):
    _candidates.extend(sorted(glob.glob(_pat), key=len))
_candidates.extend(["libgtk4-layer-shell.so.0", "libgtk4-layer-shell.so.1", "libgtk4-layer-shell.so"])

for _lib in dict.fromkeys(_candidates):
    try:
        CDLL(_lib, mode=RTLD_GLOBAL)
        _loaded = True
        break
    except OSError as exc:
        _errs.append(f"{_lib}: {exc}")
if not _loaded:
    _found = ctypes.util.find_library("gtk4-layer-shell")
    if _found:
        try:
            CDLL(_found, mode=RTLD_GLOBAL)
            _loaded = True
        except OSError as exc:
            _errs.append(f"{_found}: {exc}")
if not _loaded:
    print("alttab-daemon: could not load libgtk4-layer-shell:", file=sys.stderr)
    for _e in _errs:
        print(f"  {_e}", file=sys.stderr)
    raise SystemExit(1)

import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, Gio, GLib, Gtk, Gtk4LayerShell as LayerShell, Pango

RUNTIME = os.environ.get("XDG_RUNTIME_DIR") or f"/tmp/alttab-{os.getuid()}"
os.makedirs(RUNTIME, mode=0o700, exist_ok=True)
FIFO = os.path.join(RUNTIME, "alttab.fifo")
LOCK = os.path.join(RUNTIME, "alttab-daemon.lock")

_lock_fd = open(LOCK, "w")
try:
    fcntl.flock(_lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
except OSError:
    raise SystemExit(0)

CSS = """
window.alttab-win,
window.alttab-win.background { background-color: transparent; background-image: none; box-shadow: none; }
box.alttab-card {
  background-color: rgba(30, 30, 46, 0.95);
  border: 2px solid #cba6f7;
  border-radius: 10px;
  padding: 10px;
}
box.alttab-row { padding: 7px 12px; border-radius: 8px; }
box.alttab-row.selected { background-color: #45475a; }
label.alttab-ws { color: #a6adc8; font-family: "JetBrains Mono", monospace; font-size: 12px; margin-right: 8px; }
label.alttab-title { color: #cdd6f4; font-family: "JetBrains Mono", monospace; font-size: 13px; }
box.alttab-row.selected label.alttab-title { color: #cba6f7; font-weight: bold; }
"""


class AltTabDaemon:
    def __init__(self, app):
        self.app = app
        self.clients = []
        self.rows = []
        self.idx = 0
        self.show_timer = 0
        self.buf = ""

        settings = Gtk.Settings.get_default()
        if settings is not None:
            settings.set_property("gtk-icon-theme-name", "Papirus-Dark")
        display = Gdk.Display.get_default()
        self.theme = Gtk.IconTheme.get_for_display(display)
        self.desktop_icons = self._load_desktop_icons()
        provider = Gtk.CssProvider()
        if hasattr(provider, "load_from_string"):
            provider.load_from_string(CSS)
        else:
            provider.load_from_data(CSS.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_display(display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

        self.win = Gtk.Window(application=app)
        self.win.add_css_class("alttab-win")
        self.win.set_decorated(False)
        self.win.set_resizable(False)
        self.win.set_hide_on_close(True)
        LayerShell.init_for_window(self.win)
        LayerShell.set_layer(self.win, LayerShell.Layer.OVERLAY)
        LayerShell.set_keyboard_mode(self.win, LayerShell.KeyboardMode.NONE)
        LayerShell.set_namespace(self.win, "alttab")

        self.card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        self.card.add_css_class("alttab-card")
        self.card.set_size_request(460, -1)
        self.win.set_child(self.card)

        if not os.path.exists(FIFO) or not stat.S_ISFIFO(os.stat(FIFO).st_mode):
            try:
                os.unlink(FIFO)
            except FileNotFoundError:
                pass
            os.mkfifo(FIFO, 0o600)

        self.fd = os.open(FIFO, os.O_RDWR | os.O_NONBLOCK)
        threading.Thread(target=self._fifo_loop, daemon=True).start()

    def _load_desktop_icons(self):
        mapping = {}
        try:
            apps = Gio.DesktopAppInfo.get_all()
            apps.sort(key=lambda a: 1 if a.get_nodisplay() else 0)
            for tier_fn in (
                lambda a: [a.get_startup_wm_class() or ""],
                lambda a: [
                    (a.get_id() or "").removesuffix(".desktop"),
                    (a.get_id() or "").removesuffix(".desktop").rsplit(".", 1)[-1],
                ],
                lambda a: [os.path.basename(a.get_executable() or "")],
            ):
                for app_info in apps:
                    gicon = app_info.get_icon()
                    if not gicon:
                        continue
                    for key in tier_fn(app_info):
                        k = key.strip().lower()
                        if k and k not in mapping:
                            mapping[k] = gicon
        except Exception:
            pass
        return mapping

    def make_icon(self, cls):
        gicon = self.desktop_icons.get(cls.lower())
        if gicon is not None:
            img = Gtk.Image.new_from_gicon(gicon)
            img.set_pixel_size(22)
            return img
        for name in (cls, cls.lower()):
            if name and self.theme.has_icon(name):
                img = Gtk.Image.new_from_icon_name(name)
                img.set_pixel_size(22)
                return img
        img = Gtk.Image.new_from_icon_name("application-x-executable")
        img.set_pixel_size(22)
        return img

    def fetch_clients(self):
        raw = subprocess.check_output(["hyprctl", "clients", "-j"], text=True)
        items = [c for c in json.loads(raw) if c.get("mapped") and not c.get("hidden")]
        items.sort(key=lambda c: 99999 if c.get("focusHistoryID", -1) < 0 else c["focusHistoryID"])
        return items

    def rebuild_ui(self):
        while (child := self.card.get_first_child()) is not None:
            self.card.remove(child)
        self.rows = []
        for i, c in enumerate(self.clients):
            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
            row.add_css_class("alttab-row")
            if i == self.idx:
                row.add_css_class("selected")
            icon = self.make_icon(c.get("class") or "window")
            ws = Gtk.Label(label=f"[{c.get('workspace', {}).get('name', '?')}]")
            ws.add_css_class("alttab-ws")
            title_text = (c.get("title") or c.get("class") or "window").replace("\t", " ").replace("\n", " ")
            lbl = Gtk.Label(label=title_text)
            lbl.add_css_class("alttab-title")
            lbl.set_ellipsize(Pango.EllipsizeMode.END)
            lbl.set_max_width_chars(38)
            lbl.set_single_line_mode(True)
            lbl.set_xalign(0)
            lbl.set_hexpand(True)
            row.append(icon)
            row.append(ws)
            row.append(lbl)
            self.card.append(row)
            self.rows.append(row)

    def update_selection(self):
        for i, row in enumerate(self.rows):
            if i == self.idx:
                row.add_css_class("selected")
            else:
                row.remove_css_class("selected")

    def show_popup(self):
        self.show_timer = 0
        if self.clients:
            self.rebuild_ui()
            LayerShell.set_layer(self.win, LayerShell.Layer.OVERLAY)
            LayerShell.set_keyboard_mode(self.win, LayerShell.KeyboardMode.NONE)
            self.win.set_visible(True)
            self.win.present()
        return False

    def hide_popup(self):
        if self.show_timer:
            GLib.source_remove(self.show_timer)
            self.show_timer = 0
        self.win.set_visible(False)

    def handle(self, cmd):
        if cmd in ("next", "prev"):
            if not self.clients:
                try:
                    self.clients = self.fetch_clients()
                except Exception as exc:
                    print(f"alttab-daemon: fetch_clients failed: {exc}", file=sys.stderr, flush=True)
                    return False
                if not self.clients:
                    return False
                self.idx = (1 if cmd == "next" else len(self.clients) - 1) if len(self.clients) >= 2 else 0
                if not self.show_timer:
                    self.show_timer = GLib.timeout_add(160, self.show_popup)
            else:
                step = 1 if cmd == "next" else -1
                self.idx = (self.idx + step) % len(self.clients)
                if self.win.get_visible():
                    self.update_selection()
                else:
                    if self.show_timer:
                        GLib.source_remove(self.show_timer)
                        self.show_timer = 0
                    self.show_popup()
        elif cmd == "commit":
            addr = self.clients[self.idx]["address"] if self.clients else ""
            self.clients = []
            self.rows = []
            self.hide_popup()
            if addr:
                subprocess.Popen(
                    ["hyprctl", "dispatch", f'hl.dsp.focus({{ window = "address:{addr}" }})'],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
        elif cmd == "cancel":
            self.clients = []
            self.rows = []
            self.hide_popup()
        return False

    def _fifo_loop(self):
        buf = ""
        while True:
            select.select([self.fd], [], [])
            while True:
                try:
                    chunk = os.read(self.fd, 4096)
                except BlockingIOError:
                    break
                if not chunk:
                    break
                buf += chunk.decode("utf-8", "ignore")
                while "\n" in buf:
                    line, buf = buf.split("\n", 1)
                    cmd = line.strip()
                    if cmd:
                        GLib.idle_add(self.handle, cmd)


def on_activate(app):
    app.hold()
    app._alttab = AltTabDaemon(app)


app = Gtk.Application(application_id="org.t480.alttab", flags=Gio.ApplicationFlags.NON_UNIQUE)
app.connect("activate", on_activate)
app.run(None)
ATD_EOF
chmod +x "$HOME/.local/bin/alttab-daemon"

backup "$HOME/.local/bin/alttab"
cat > "$HOME/.local/bin/alttab" <<'AT_EOF'
#!/usr/bin/env bash
# Fast FIFO client for alttab-daemon (auto-starts daemon if not running).
dir="${XDG_RUNTIME_DIR:-/tmp/alttab-$(id -u)}"
mkdir -p "$dir" && chmod 700 "$dir" 2>/dev/null || true
fifo="$dir/alttab.fifo"
lock="$dir/alttab-daemon.lock"
if [ ! -e "$lock" ] || ( exec 8<"$lock" && flock -n 8 ); then
    rm -f "$fifo"
    setsid "$HOME/.local/bin/alttab-daemon" >"$dir/alttab-daemon.log" 2>&1 </dev/null &
fi
for _ in $(seq 1 40); do [ -p "$fifo" ] && break; sleep 0.025; done
if [ ! -p "$fifo" ]; then
    echo "alttab-daemon failed to start. Log ($dir/alttab-daemon.log):" >&2
    cat "$dir/alttab-daemon.log" >&2 || true
    exit 1
fi
timeout 1 sh -c 'printf "%s\n" "$1" > "$2"' _ "${1:-next}" "$fifo"
AT_EOF
chmod +x "$HOME/.local/bin/alttab"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$HOME/Pictures/wall.png" ]; then
    if [ -f "$SCRIPT_DIR/wall.png" ]; then
        cp "$SCRIPT_DIR/wall.png" "$HOME/Pictures/wall.png"
    elif [ -f "$SCRIPT_DIR/public/wall.png" ]; then
        cp "$SCRIPT_DIR/public/wall.png" "$HOME/Pictures/wall.png"
    fi
fi

if [ "$WAYBAR_STYLE" = "flush" ]; then
    sed -i 's/\(move = { "monitor_w - window_w - 14", \)52 }/\146 }/' "$C/hypr/hyprland.lua"
fi

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    pkill -f "$HOME/.local/bin/alttab-daemon" 2>/dev/null || true
    for _ in $(seq 1 20); do
        pgrep -f "$HOME/.local/bin/alttab-daemon" >/dev/null || break
        sleep 0.05
    done
    runtime_dir="${XDG_RUNTIME_DIR:-/tmp/alttab-$(id -u)}"
    rm -f "$runtime_dir/alttab.fifo"
    setsid "$HOME/.local/bin/alttab-daemon" >"$runtime_dir/alttab-daemon.log" 2>&1 </dev/null &
    pkill -f "$HOME/.local/bin/battery-notify" 2>/dev/null || true
    setsid "$HOME/.local/bin/battery-notify" >/dev/null 2>&1 </dev/null &
    pkill -x swaybg 2>/dev/null || true
    setsid sh -c 'if [ -f ~/Pictures/wall.png ]; then exec swaybg -i ~/Pictures/wall.png -m fit -c "#1e1e2e"; elif [ -f ~/Pictures/wall.jpg ]; then exec swaybg -i ~/Pictures/wall.jpg -m fill -c "#1e1e2e"; elif [ -f ~/Pictures/wall.jpeg ]; then exec swaybg -i ~/Pictures/wall.jpeg -m fill -c "#1e1e2e"; else exec swaybg -c "#1e1e2e"; fi' >/dev/null 2>&1 </dev/null &
    hyprctl reload >/dev/null 2>&1 || true
    sleep 0.4
    if ! pgrep -f "$HOME/.local/bin/alttab-daemon" >/dev/null; then
        echo "Warning: alttab-daemon failed to start. Log:"
        cat "${XDG_RUNTIME_DIR:-/tmp}/alttab-daemon.log" 2>/dev/null || true
    fi
fi

backup "$C/hypr/hypridle.conf"
cat > "$C/hypr/hypridle.conf" <<'RICE_EOF'
general {
    lock_cmd = pidof hyprlock || hyprlock
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
}
listener {
    timeout = 300
    on-timeout = loginctl lock-session
}
listener {
    timeout = 330
    on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
    on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'
}
listener {
    timeout = 900
    on-timeout = systemctl suspend
}
RICE_EOF

backup "$C/hypr/hyprlock.conf"
cat > "$C/hypr/hyprlock.conf" <<'RICE_EOF'
general {
    hide_cursor = true
    grace = 0
}

background {
    monitor =
    path = screenshot
    color = rgb(1e1e2e)
    blur_passes = 3
    blur_size = 6
    noise = 0.0117
    contrast = 0.9200
    brightness = 0.5800
    vibrancy = 0.1600
}

label {
    monitor =
    text = cmd[update:60000] date +"%A, %d %B %Y"
    color = rgb(cba6f7)
    font_size = 16
    font_family = JetBrains Mono
    position = 0, 148
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 4
    shadow_color = rgba(17, 17, 27, 0.65)
}

label {
    monitor =
    text = $TIME
    color = rgb(cdd6f4)
    font_size = 96
    font_family = JetBrains Mono Bold
    position = 0, 72
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 8
    shadow_color = rgba(17, 17, 27, 0.72)
}

input-field {
    monitor =
    size = 260, 44
    outline_thickness = 2
    rounding = 12
    dots_size = 0.24
    dots_spacing = 0.30
    dots_center = true
    outer_color = rgb(cba6f7)
    inner_color = rgba(24, 24, 37, 0.72)
    font_color = rgb(205, 214, 244)
    check_color = rgb(249, 226, 175)
    fail_color = rgb(243, 139, 168)
    fail_text = <i>$FAIL ($ATTEMPTS)</i>
    fade_on_empty = true
    fade_timeout = 1200
    placeholder_text = Password
    position = 0, -110
    halign = center
    valign = center
    shadow_passes = 2
    shadow_size = 6
    shadow_color = rgba(17, 17, 27, 0.55)
}
RICE_EOF

# ---- Boot Login / Greeter (greetd + cage + gtkgreet, Catppuccin Mocha) ----
backup "$C/greetd/gtkgreet.css"
cat > "$C/greetd/gtkgreet.css" <<'RICE_EOF'
/* Catppuccin Mocha — Mocha Card theme for gtkgreet 0.8 (GTK 3.24) */
window,
window.background {
    background-color: #1e1e2e;
    background-image: linear-gradient(180deg, rgba(30, 30, 46, 0.56), rgba(17, 17, 27, 0.74)), url("file:///etc/greetd/wall.png");
    background-size: 100% 100%, cover;
    background-position: center, center;
    background-repeat: no-repeat, no-repeat;
    color: #cdd6f4;
    font-family: "JetBrains Mono", monospace;
    font-size: 13px;
}

/* Strip stock Adwaita gradients, shadows, and dashed focus rings */
entry,
button,
combobox,
combobox button,
menu,
menuitem {
    background-image: none;
    text-shadow: none;
    -gtk-icon-shadow: none;
    outline-style: none;
}

/* Collapse GTK3 client-side titlebar/headerbar ("gtkgreet"/"greetd") at top of screen */
headerbar,
.titlebar,
.default-decoration {
    min-height: 0px;
    padding: 0px;
    margin: 0px;
    border: none;
    background-color: transparent;
    background-image: none;
    box-shadow: none;
    color: transparent;
    opacity: 0;
}

headerbar button.titlebutton,
.titlebar button.titlebutton,
.default-decoration .titlebutton {
    min-height: 0px;
    min-width: 0px;
    padding: 0px;
    margin: 0px;
    border: none;
    background-color: transparent;
    background-image: none;
    opacity: 0;
}

/* Top-center gtkgreet 0.8 clock */
#clock,
label#clock {
    color: #cdd6f4;
    font-size: 52px;
    font-weight: 700;
    margin: 48px 0 0 0;
    padding: 0;
    text-shadow: 0 6px 24px rgba(17, 17, 27, 0.72);
}

/* Centered login card — solid 2px border matches fuzzel, mako & alttab-daemon cleanly in GTK3 */
box#body {
    background-color: rgba(24, 24, 37, 0.92);
    background-image: none;
    color: #cdd6f4;
    border: 2px solid #cba6f7;
    border-radius: 14px;
    padding: 32px 38px;
    min-width: 360px;
    box-shadow: 0 20px 52px rgba(17, 17, 27, 0.72);
}

/* Scope prompt labels so button, combobox, menuitem, and clock labels stay clean & centered */
box#body grid > label {
    color: #bac2de;
    font-size: 12px;
    font-weight: 500;
    margin: 0 12px 0 0;
}

box#body button label,
box#body combobox label,
menu menuitem label {
    margin: 0;
    padding: 0;
}

#error,
label.error {
    color: #f38ba8;
    font-size: 12px;
    font-weight: 500;
    margin: 6px 0 0 0;
}

/* Text / password input fields */
entry {
    background-color: #313244;
    color: #cdd6f4;
    border: 2px solid #45475a;
    border-radius: 10px;
    padding: 8px 13px;
    margin: 4px 0;
    min-height: 22px;
    min-width: 240px;
    caret-color: #cba6f7;
    box-shadow: none;
    transition: all 150ms ease;
}

entry:focus {
    background-color: #313244;
    border-color: #cba6f7;
    box-shadow: 0 0 0 1px rgba(203, 166, 247, 0.25);
}

entry selection {
    background-color: #cba6f7;
    color: #11111b;
}

/* Secondary ghost button (Cancel) */
box#body button {
    background-color: transparent;
    color: #a6adc8;
    border: 2px solid #45475a;
    border-radius: 10px;
    padding: 7px 16px;
    margin: 10px 0 0 8px;
    min-height: 22px;
    font-weight: 600;
    box-shadow: none;
    transition: all 150ms ease;
}

box#body button:hover {
    background-color: #313244;
    border-color: #6c7086;
    color: #cdd6f4;
}

box#body button:active {
    background-color: #45475a;
    color: #cdd6f4;
}

box#body button:disabled {
    opacity: 0.45;
}

/* Primary accent button (Log in) — explicit label rule overrides Adwaita dark defaults */
box#body button.suggested-action {
    background-color: #cba6f7;
    color: #1e1e2e;
    border: 2px solid #cba6f7;
    font-weight: 700;
}

box#body button.suggested-action label {
    color: #1e1e2e;
    font-weight: 700;
}

box#body button.suggested-action:hover {
    background-color: #f5c2e7;
    border-color: #f5c2e7;
    color: #1e1e2e;
}

box#body button.suggested-action:hover label {
    color: #1e1e2e;
}

box#body button.suggested-action:active {
    background-color: #89b4fa;
    border-color: #89b4fa;
    color: #1e1e2e;
}

/* Session/Command combobox (defined after box#body button so arrow button keeps margin: 0) */
box#body combobox,
box#body #command-selector {
    background-color: transparent;
    border: none;
    padding: 0;
    margin: 4px 0;
    box-shadow: none;
}

box#body combobox box.linked {
    background-color: transparent;
    border: none;
    padding: 0;
    margin: 0;
}

box#body combobox button.combo {
    background-color: #313244;
    color: #89b4fa;
    border: 2px solid #45475a;
    border-radius: 10px;
    padding: 7px 12px;
    margin: 0;
    min-height: 22px;
    font-weight: 500;
    box-shadow: none;
    transition: all 150ms ease;
}

/* Seamless join when gtkgreet uses GtkComboBoxText with entry */
box#body combobox entry.combo {
    color: #89b4fa;
    font-weight: 500;
    border-top-right-radius: 0;
    border-bottom-right-radius: 0;
    border-right-width: 0;
    margin: 0;
    min-width: 204px;
}

box#body combobox entry.combo + button.combo {
    border-top-left-radius: 0;
    border-bottom-left-radius: 0;
    border-left-width: 1px;
    padding: 7px 10px;
    min-width: 18px;
}

box#body combobox entry.combo:focus {
    border-color: #cba6f7;
}

box#body combobox entry.combo:focus + button.combo,
box#body combobox button.combo:hover,
box#body combobox button.combo:checked {
    background-color: #45475a;
    border-color: #cba6f7;
    color: #cdd6f4;
}

box#body combobox arrow {
    color: #cba6f7;
    min-width: 14px;
    min-height: 14px;
}

/* Dropdown session popup menu */
menu,
.context-menu {
    background-color: #1e1e2e;
    border: 2px solid #cba6f7;
    border-radius: 10px;
    padding: 4px;
    box-shadow: 0 12px 32px rgba(17, 17, 27, 0.72);
}

menuitem {
    color: #cdd6f4;
    border-radius: 8px;
    padding: 7px 12px;
    margin: 0;
}

menuitem:hover {
    background-color: #45475a;
    color: #cba6f7;
    font-weight: 600;
}
RICE_EOF

backup "$C/greetd/environments"
cat > "$C/greetd/environments" <<'RICE_EOF'
start-hyprland
bash
RICE_EOF

backup "$C/greetd/launch-greeter"
cat > "$C/greetd/launch-greeter" <<'RICE_EOF'
#!/bin/sh
export GTK_THEME="Adwaita:dark"
export XDG_CONFIG_HOME="/etc/greetd"
export XCURSOR_THEME="Adwaita"
export XCURSOR_SIZE="24"
log="/dev/null"
if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "$XDG_RUNTIME_DIR" ] && [ -w "$XDG_RUNTIME_DIR" ]; then
    log="$XDG_RUNTIME_DIR/gtkgreet.log"
fi
exec gtkgreet -s /etc/greetd/gtkgreet.css >"$log" 2>&1
RICE_EOF
chmod +x "$C/greetd/launch-greeter"

backup "$C/greetd/launch-cage"
cat > "$C/greetd/launch-cage" <<'RICE_EOF'
#!/bin/sh
# Silence cage / wlroots / GTK stderr so warnings never flash on VT1 between login and Hyprland
log="/dev/null"
if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "$XDG_RUNTIME_DIR" ] && [ -w "$XDG_RUNTIME_DIR" ]; then
    log="$XDG_RUNTIME_DIR/cage-greeter.log"
fi
exec cage -s -d -- /etc/greetd/launch-greeter >"$log" 2>&1
RICE_EOF
chmod +x "$C/greetd/launch-cage"

backup "$C/greetd/config.toml"
cat > "$C/greetd/config.toml" <<'RICE_EOF'
[terminal]
vt = 1

[default_session]
command = "/etc/greetd/launch-cage"
user = "_greetd"
RICE_EOF

cat > "$HOME/.local/bin/apply-greeter" <<'AG_EOF'
#!/usr/bin/env bash
set -euo pipefail
C="$HOME/.config/greetd"
echo "Installing/updating Catppuccin Mocha boot login screen (cage + gtkgreet)..."
pkgs=()
command -v greetd >/dev/null 2>&1 || pkgs+=(greetd)
command -v gtkgreet >/dev/null 2>&1 || pkgs+=(gtkgreet)
command -v cage >/dev/null 2>&1 || pkgs+=(cage)
if command -v fc-list >/dev/null 2>&1 && ! fc-list | grep -qi "JetBrains Mono"; then
    pkgs+=(fonts-jetbrains-mono)
fi
if [ "${#pkgs[@]}" -gt 0 ]; then
    sudo apt-get update -qq
    sudo apt-get install -y "${pkgs[@]}"
fi
sudo install -d -m 0755 /etc/greetd /etc/greetd/gtk-3.0
if [ -f /etc/greetd/config.toml ]; then
    sudo cp /etc/greetd/config.toml "/etc/greetd/config.toml.bak-$(date +%s)"
fi
sudo install -m 0644 "$C/gtkgreet.css" /etc/greetd/gtkgreet.css
sudo install -m 0644 "$C/environments" /etc/greetd/environments
if [ -x /usr/local/bin/start-hyprland-quiet ]; then
    { echo "start-hyprland-quiet"; cat "$C/environments"; } | sudo tee /etc/greetd/environments >/dev/null
    sudo chmod 0644 /etc/greetd/environments
fi
sudo install -m 0755 "$C/launch-greeter" /etc/greetd/launch-greeter
sudo install -m 0755 "$C/launch-cage" /etc/greetd/launch-cage
sudo tee /etc/greetd/gtk-3.0/settings.ini >/dev/null <<'GTKINI_EOF'
[Settings]
gtk-application-prefer-dark-theme=1
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=JetBrains Mono 11
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-decoration-layout=
GTKINI_EOF
sudo chmod 0644 /etc/greetd/gtk-3.0/settings.ini
sudo rm -f /etc/greetd/wall.png /etc/greetd/wall.jpg /etc/greetd/wall.jpeg
wall_installed=""
for ext in png jpg jpeg; do
    if [ -f "$HOME/Pictures/wall.${ext}" ]; then
        sudo install -m 0644 "$HOME/Pictures/wall.${ext}" "/etc/greetd/wall.${ext}"
        wall_installed="/etc/greetd/wall.${ext}"
        break
    fi
done
if [ -n "$wall_installed" ]; then
    sudo sed -i "s|file:///etc/greetd/wall\\.png|file://${wall_installed}|g" /etc/greetd/gtkgreet.css
else
    sudo sed -i 's|, url("file:///etc/greetd/wall\.png")||g' /etc/greetd/gtkgreet.css
    sudo sed -i 's|background-size: 100% 100%, cover;|background-size: 100% 100%;|g' /etc/greetd/gtkgreet.css
    sudo sed -i 's|background-position: center, center;|background-position: center;|g' /etc/greetd/gtkgreet.css
    sudo sed -i 's|background-repeat: no-repeat, no-repeat;|background-repeat: no-repeat;|g' /etc/greetd/gtkgreet.css
fi
GREETD_USER="_greetd"
if [ -f /etc/greetd/config.toml ]; then
    detected=$(grep -m1 -E '^\s*user\s*=\s*"[^"]+"' /etc/greetd/config.toml | sed -E 's/.*=\s*"([^"]+)".*/\1/' || true)
    if [ -n "$detected" ] && id "$detected" >/dev/null 2>&1; then
        GREETD_USER="$detected"
    fi
fi
if ! id "$GREETD_USER" >/dev/null 2>&1 && id greeter >/dev/null 2>&1; then
    GREETD_USER="greeter"
fi
sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "/etc/greetd/launch-cage"
user = "${GREETD_USER}"
EOF
sudo chmod 0644 /etc/greetd/config.toml
if [ -x /usr/bin/python3 ] && /usr/bin/python3 -c 'import gi; gi.require_version("Gtk","3.0"); from gi.repository import Gtk' 2>/dev/null; then
    /usr/bin/python3 - <<'PY_EOF' || echo "Warning: GTK3 reported a CSS parsing issue above."
import gi, sys
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
errors = []
p = Gtk.CssProvider()
p.connect("parsing-error", lambda _p, sec, err: errors.append(f"line {sec.get_start_line()+1}: {err.message}"))
try:
    p.load_from_path("/etc/greetd/gtkgreet.css")
except Exception as exc:
    errors.append(str(exc))
if errors:
    for e in errors:
        print("GTK3 CSS error:", e, file=sys.stderr)
    sys.exit(1)
print("GTK3 CSS syntax verified OK.")
PY_EOF
fi
if [ -f /etc/systemd/system/greetd.service.d/plymouth.conf ] && grep -q 'Conflicts=plymouth-quit.service' /etc/systemd/system/greetd.service.d/plymouth.conf; then
    sudo rm -f /etc/systemd/system/greetd.service.d/plymouth.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/greetd.service.d 2>/dev/null || true
    sudo systemctl daemon-reload
fi
sudo systemctl enable greetd
echo "Catppuccin Mocha boot login screen installed to /etc/greetd (wallpaper: ${wall_installed:-solid #1e1e2e})."
echo "Test inside Hyprland without rebooting:"
echo "  XDG_CONFIG_HOME=/etc/greetd GTK_THEME=Adwaita:dark gtkgreet -s /etc/greetd/gtkgreet.css"
AG_EOF
chmod +x "$HOME/.local/bin/apply-greeter"

backup "$C/waybar/config.jsonc"
backup "$C/waybar/style.css"
if [ "$WAYBAR_STYLE" = "flush" ]; then
cat > "$C/waybar/config.jsonc" <<'RICE_EOF'
{
  "layer": "top",
  "position": "top",
  "height": 32,
  "spacing": 0,
  "modules-left": ["hyprland/workspaces", "hyprland/window"],
  "modules-center": ["clock"],
  "modules-right": ["pulseaudio", "backlight", "network", "cpu", "memory", "battery#bat0", "battery#bat1", "custom/tray-toggle"],
  "hyprland/workspaces": {
    "format": "{id}",
    "sort-by": "id",
    "all-outputs": false,
    "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'",
    "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'"
  },
  "hyprland/window": { "max-length": 44 },
  "clock": { "format": "{:%a %d %b  %H:%M}", "tooltip-format": "{:%Y-%m-%d}" },
  "pulseaudio": { "format": "VOL {volume}%", "format-muted": "MUTE", "on-click": "pavucontrol" },
  "backlight": { "format": "LUX {percent}%" },
  "network": { "format-wifi": "WIFI {signalStrength}%", "format-ethernet": "ETH", "format-disconnected": "OFFLINE", "tooltip-format": "{essid} {ipaddr}", "on-click": "nm-connection-editor" },
  "cpu": { "format": "CPU {usage}%", "on-click": "kitty btop" },
  "memory": { "format": "RAM {percentage}%" },
  "battery#bat0": { "bat": "BAT0", "format": "B0 {capacity}%", "states": { "warning": 30, "critical": 15 } },
  "battery#bat1": { "bat": "BAT1", "format": "B1 {capacity}%", "states": { "warning": 30, "critical": 15 } },
  "custom/tray-toggle": {
    "exec": "$HOME/.local/bin/tray-drawer-toggle status",
    "return-type": "json",
    "tooltip": false,
    "signal": 9,
    "exec-on-event": false,
    "on-click": "$HOME/.local/bin/tray-drawer-toggle toggle",
    "on-click-right": "$HOME/.local/bin/tray-drawer-toggle close"
  }
}
RICE_EOF

cat > "$C/waybar/style.css" <<'RICE_EOF'
window#waybar,
window#waybar * {
  font-family: "JetBrains Mono", monospace;
  font-size: 13px;
  min-height: 0;
  transition-property: none;
  transition-duration: 0s;
  animation-name: none;
  animation-duration: 0s;
}
window#waybar {
  background-color: rgba(30, 30, 46, 0.94);
  color: #cdd6f4;
}
#workspaces, #window, #clock, #tray, #pulseaudio, #backlight,
#network, #cpu, #memory, #battery {
  background: transparent;
  padding: 0 10px;
  margin: 0;
}
#window {
  color: #bac2de;
  padding: 0 12px;
}
window#waybar.empty #window {
  padding: 0;
}
#workspaces {
  padding: 0;
}
#workspaces button {
  color: #6c7086;
  background: transparent;
  background-image: none;
  padding: 0 11px;
  margin: 0;
  min-width: 0;
  border: none;
  border-radius: 0;
  box-shadow: none;
  text-shadow: none;
}
#workspaces button:hover {
  color: #6c7086;
  background: transparent;
  background-image: none;
  border: none;
  box-shadow: none;
  text-shadow: none;
}
/* Hide transient empty workspaces immediately (Waybar 0.12 emits create/activate/destroy separately) */
#workspaces button.empty:not(.active):not(.urgent) {
  min-width: 0;
  min-height: 0;
  padding: 0;
  margin: 0;
  border: none;
  border-radius: 0;
  font-size: 0px;
  color: transparent;
  background: transparent;
  opacity: 0;
}
#workspaces button.empty:not(.active):not(.urgent) box,
#workspaces button.empty:not(.active):not(.urgent) label {
  min-width: 0;
  min-height: 0;
  padding: 0;
  margin: 0;
  font-size: 0px;
  color: transparent;
  opacity: 0;
}
#workspaces button.active,
#workspaces button.active:hover {
  color: #cba6f7;
  background: rgba(203, 166, 247, 0.16);
  background-image: none;
  padding: 0 11px;
  margin: 0;
  border: none;
  border-radius: 0;
  font-size: 13px;
  font-weight: bold;
  opacity: 1;
  box-shadow: none;
  text-shadow: none;
}
#workspaces button.active label {
  font-size: 13px;
  color: #cba6f7;
  opacity: 1;
}
#workspaces button.urgent {
  color: #f38ba8;
  background: rgba(243, 139, 168, 0.18);
  padding: 0 11px;
  margin: 0;
  border-radius: 0;
  opacity: 1;
}
#workspaces button.urgent label {
  font-size: 13px;
  color: #f38ba8;
  opacity: 1;
}
#clock { color: #89b4fa; font-weight: bold; }
#pulseaudio { color: #f5c2e7; }
#backlight { color: #f9e2af; }
#network { color: #a6e3a1; }
#cpu { color: #fab387; }
#memory { color: #94e2d5; }
#battery { color: #a6e3a1; }
#battery.bat0 { padding-right: 4px; }
#battery.bat1 { padding-left: 4px; padding-right: 8px; }
#battery.warning { color: #f9e2af; }
#battery.critical { color: #f38ba8; }
#custom-tray-toggle {
  color: #a6adc8;
  background: transparent;
  padding: 0 11px;
  margin: 0;
  border-radius: 0;
  font-weight: bold;
}
#custom-tray-toggle:hover {
  color: #cdd6f4;
  background: rgba(205, 214, 244, 0.08);
}
#custom-tray-toggle.open {
  color: #cba6f7;
  background: rgba(203, 166, 247, 0.16);
}
tooltip {
  background-color: #181825;
  color: #cdd6f4;
  border: 1px solid #313244;
  border-radius: 6px;
  margin-top: 8px;
}
tooltip label {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  padding: 4px 8px;
  background: transparent;
}
RICE_EOF
else
cat > "$C/waybar/config.jsonc" <<'RICE_EOF'
{
  "layer": "top",
  "position": "top",
  "height": 32,
  "margin-top": 10,
  "margin-left": 10,
  "margin-right": 10,
  "margin-bottom": 0,
  "spacing": 0,
  "modules-left": ["hyprland/workspaces", "hyprland/window"],
  "modules-center": ["clock"],
  "modules-right": ["pulseaudio", "backlight", "network", "cpu", "memory", "battery#bat0", "battery#bat1", "custom/tray-toggle"],
  "hyprland/workspaces": {
    "format": "{id}",
    "sort-by": "id",
    "all-outputs": false,
    "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'",
    "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'"
  },
  "hyprland/window": { "max-length": 40 },
  "clock": { "format": "{:%a %d %b  %H:%M}", "tooltip-format": "{:%Y-%m-%d}" },
  "pulseaudio": { "format": "VOL {volume}%", "format-muted": "MUTE", "on-click": "pavucontrol" },
  "backlight": { "format": "LUX {percent}%" },
  "network": { "format-wifi": "WIFI {signalStrength}%", "format-ethernet": "ETH", "format-disconnected": "OFFLINE", "tooltip-format": "{essid} {ipaddr}", "on-click": "nm-connection-editor" },
  "cpu": { "format": "CPU {usage}%", "on-click": "kitty btop" },
  "memory": { "format": "RAM {percentage}%" },
  "battery#bat0": { "bat": "BAT0", "format": "B0 {capacity}%", "states": { "warning": 30, "critical": 15 } },
  "battery#bat1": { "bat": "BAT1", "format": "B1 {capacity}%", "states": { "warning": 30, "critical": 15 } },
  "custom/tray-toggle": {
    "exec": "$HOME/.local/bin/tray-drawer-toggle status",
    "return-type": "json",
    "tooltip": false,
    "signal": 9,
    "exec-on-event": false,
    "on-click": "$HOME/.local/bin/tray-drawer-toggle toggle",
    "on-click-right": "$HOME/.local/bin/tray-drawer-toggle close"
  }
}
RICE_EOF

cat > "$C/waybar/style.css" <<'RICE_EOF'
window#waybar,
window#waybar * {
  font-family: "JetBrains Mono", monospace;
  font-size: 13px;
  min-height: 0;
  transition-property: none;
  transition-duration: 0s;
  animation-name: none;
  animation-duration: 0s;
}
window#waybar {
  background: transparent;
  background-color: transparent;
  color: #cdd6f4;
}
window#waybar > box {
  background-color: rgba(30, 30, 46, 0.92);
  border-radius: 10px;
  box-shadow: none;
}
#workspaces, #window, #clock, #tray, #pulseaudio, #backlight,
#network, #cpu, #memory, #battery {
  background: transparent;
  padding: 0 9px;
  margin: 0;
}
#window {
  color: #bac2de;
  padding: 0 10px;
}
window#waybar.empty #window {
  padding: 0;
}
#workspaces {
  padding: 4px 4px 4px 6px;
}
#workspaces button {
  color: #6c7086;
  background: transparent;
  background-image: none;
  padding: 0 10px;
  margin: 0;
  min-width: 0;
  border: none;
  border-radius: 6px;
  box-shadow: none;
  text-shadow: none;
}
#workspaces button:hover {
  color: #6c7086;
  background: transparent;
  background-image: none;
  border: none;
  box-shadow: none;
  text-shadow: none;
}
/* Hide transient empty workspaces immediately (Waybar 0.12 emits create/activate/destroy separately) */
#workspaces button.empty:not(.active):not(.urgent) {
  min-width: 0;
  min-height: 0;
  padding: 0;
  margin: 0;
  border: none;
  border-radius: 0;
  font-size: 0px;
  color: transparent;
  background: transparent;
  opacity: 0;
}
#workspaces button.empty:not(.active):not(.urgent) box,
#workspaces button.empty:not(.active):not(.urgent) label {
  min-width: 0;
  min-height: 0;
  padding: 0;
  margin: 0;
  font-size: 0px;
  color: transparent;
  opacity: 0;
}
#workspaces button.active,
#workspaces button.active:hover {
  color: #cba6f7;
  background: rgba(203, 166, 247, 0.16);
  background-image: none;
  padding: 0 10px;
  margin: 0;
  border: none;
  border-radius: 6px;
  font-size: 13px;
  font-weight: bold;
  opacity: 1;
  box-shadow: none;
  text-shadow: none;
}
#workspaces button.active label {
  font-size: 13px;
  color: #cba6f7;
  opacity: 1;
}
#workspaces button.urgent {
  color: #f38ba8;
  background: rgba(243, 139, 168, 0.18);
  padding: 0 10px;
  margin: 0;
  border-radius: 6px;
  opacity: 1;
}
#workspaces button.urgent label {
  font-size: 13px;
  color: #f38ba8;
  opacity: 1;
}
#clock { color: #89b4fa; font-weight: bold; }
#pulseaudio { color: #f5c2e7; }
#backlight { color: #f9e2af; }
#network { color: #a6e3a1; }
#cpu { color: #fab387; }
#memory { color: #94e2d5; }
#battery { color: #a6e3a1; }
#battery.bat0 { padding-right: 4px; }
#battery.bat1 { padding-left: 4px; padding-right: 6px; }
#battery.warning { color: #f9e2af; }
#battery.critical { color: #f38ba8; }
#custom-tray-toggle {
  color: #a6adc8;
  background: transparent;
  padding: 0 9px;
  margin: 4px 6px 4px 2px;
  border-radius: 6px;
  font-weight: bold;
}
#custom-tray-toggle:hover {
  color: #cdd6f4;
  background: rgba(205, 214, 244, 0.08);
}
#custom-tray-toggle.open {
  color: #cba6f7;
  background: rgba(203, 166, 247, 0.16);
}
tooltip {
  background-color: #181825;
  color: #cdd6f4;
  border: 1px solid #313244;
  border-radius: 6px;
  margin-top: 8px;
}
tooltip label {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  padding: 4px 8px;
  background: transparent;
}
RICE_EOF
fi

if [ "$WAYBAR_BORDER" = "1" ]; then
    if [ "$WAYBAR_STYLE" = "flush" ]; then
        printf '\nwindow#waybar {\n  border-bottom: 1px solid #313244;\n}\n' >> "$C/waybar/style.css"
    else
        printf '\nwindow#waybar > box {\n  border: 1px solid #313244;\n}\n' >> "$C/waybar/style.css"
    fi
fi

backup "$C/waybar/tray-popup.jsonc"
backup "$C/waybar/tray-popup.css"
if [ "$WAYBAR_STYLE" = "flush" ]; then
cat > "$C/waybar/tray-popup.jsonc" <<'RICE_EOF'
{
  "name": "tray-popup",
  "layer": "top",
  "position": "top",
  "exclusive": false,
  "passthrough": false,
  "start_hidden": true,
  "height": 34,
  "margin-top": 4,
  "margin-right": 6,
  "spacing": 0,
  "modules-left": [],
  "modules-center": [],
  "modules-right": ["custom/tray-empty", "tray", "custom/tray-close"],
  "custom/tray-empty": {
    "exec": "$HOME/.local/bin/tray-drawer-toggle empty",
    "return-type": "json",
    "signal": 9,
    "tooltip": false
  },
  "tray": {
    "icon-size": 16,
    "spacing": 10
  },
  "custom/tray-close": {
    "format": "x",
    "tooltip": false,
    "on-click": "$HOME/.local/bin/tray-drawer-toggle close"
  }
}
RICE_EOF
else
cat > "$C/waybar/tray-popup.jsonc" <<'RICE_EOF'
{
  "name": "tray-popup",
  "layer": "top",
  "position": "top",
  "exclusive": false,
  "passthrough": false,
  "start_hidden": true,
  "height": 34,
  "margin-top": 4,
  "margin-right": 10,
  "spacing": 0,
  "modules-left": [],
  "modules-center": [],
  "modules-right": ["custom/tray-empty", "tray", "custom/tray-close"],
  "custom/tray-empty": {
    "exec": "$HOME/.local/bin/tray-drawer-toggle empty",
    "return-type": "json",
    "signal": 9,
    "tooltip": false
  },
  "tray": {
    "icon-size": 16,
    "spacing": 10
  },
  "custom/tray-close": {
    "format": "x",
    "tooltip": false,
    "on-click": "$HOME/.local/bin/tray-drawer-toggle close"
  }
}
RICE_EOF
fi

cat > "$C/waybar/tray-popup.css" <<'RICE_EOF'
window#waybar,
window#waybar * {
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  min-height: 0;
  transition-property: none;
  transition-duration: 0s;
  animation-name: none;
  animation-duration: 0s;
}
window#waybar {
  background: transparent;
  background-color: transparent;
  color: #cdd6f4;
}
.modules-right {
  background-color: #181825;
  border: 1px solid #313244;
  border-radius: 10px;
  padding: 4px 10px;
}
#tray {
  background: transparent;
  padding: 2px 4px;
  margin: 0;
}
#tray > .passive {
  -gtk-icon-effect: dim;
}
#tray > .needs-attention {
  -gtk-icon-effect: highlight;
}
#tray menu {
  background-color: #1e1e2e;
  color: #cdd6f4;
  border: 1px solid #313244;
  border-radius: 8px;
  padding: 4px 0;
}
#tray menu menuitem {
  padding: 4px 12px;
}
#tray menu menuitem:hover {
  background-color: rgba(203, 166, 247, 0.18);
  color: #cba6f7;
}
tooltip {
  background-color: #181825;
  color: #cdd6f4;
  border: 1px solid #313244;
  border-radius: 6px;
  margin-top: 10px;
}
tooltip label {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  padding: 4px 8px;
  background: transparent;
}
#custom-tray-empty {
  color: #6c7086;
  padding: 0 8px 0 4px;
}
#custom-tray-empty.hidden {
  min-width: 0;
  min-height: 0;
  padding: 0;
  margin: 0;
  font-size: 0px;
  color: transparent;
  opacity: 0;
}
#custom-tray-close {
  color: #6c7086;
  padding: 0 4px 0 8px;
  font-weight: bold;
}
#custom-tray-close:hover {
  color: #cba6f7;
}
RICE_EOF
if [ "$WAYBAR_STYLE" = "flush" ]; then
    sed -i '/\.modules-right {/,/}/ s/border-radius: [0-9]\+px;/border-radius: 6px;/' "$C/waybar/tray-popup.css"
fi

cat > "$HOME/.local/bin/tray-drawer-toggle" <<'RICE_EOF'
#!/usr/bin/env bash
set -euo pipefail

CFG="$HOME/.config/waybar/tray-popup.jsonc"
CSS="$HOME/.config/waybar/tray-popup.css"
STATE="${XDG_RUNTIME_DIR:-/tmp}/waybar-tray-open"
ME="$(id -un)"

popup_running() {
    pgrep -u "$ME" -f 'waybar/tray-popup\.jsonc' >/dev/null 2>&1
}

ensure_popup() {
    if ! popup_running; then
        printf '0\n' > "$STATE"
        setsid waybar -c "$CFG" -s "$CSS" >/dev/null 2>&1 </dev/null &
        for _ in $(seq 1 20); do
            popup_running && break
            sleep 0.05
        done
        sleep 0.1
    fi
}

is_open() {
    [ -f "$STATE" ] && [ "$(cat "$STATE" 2>/dev/null || echo 0)" = "1" ]
}

signal_bars() {
    pkill -u "$ME" -RTMIN+9 -x waybar 2>/dev/null || true
}

tray_count() {
    if command -v busctl >/dev/null 2>&1; then
        local out
        out="$(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null || true)"
        if [ -n "$out" ]; then
            printf '%s\n' "$out" | awk '{print $2+0}'
            return
        fi
    fi
    echo 1
}

case "${1:-toggle}" in
    toggle)
        ensure_popup
        if is_open; then
            printf '0\n' > "$STATE"
        else
            printf '1\n' > "$STATE"
        fi
        pkill -u "$ME" -USR1 -f 'waybar/tray-popup\.jsonc' 2>/dev/null || true
        signal_bars
        ;;
    close)
        if is_open && popup_running; then
            printf '0\n' > "$STATE"
            pkill -u "$ME" -USR1 -f 'waybar/tray-popup\.jsonc' 2>/dev/null || true
        else
            printf '0\n' > "$STATE"
        fi
        signal_bars
        ;;
    status)
        if is_open; then
            printf '{"text":"...","class":"open","tooltip":"Hide tray icons"}\n'
        else
            printf '{"text":"...","class":"closed","tooltip":"Show tray icons"}\n'
        fi
        ;;
    empty)
        if [ "$(tray_count)" -eq 0 ]; then
            printf '{"text":"no icons","class":"empty"}\n'
        else
            printf '{"text":"","class":"hidden"}\n'
        fi
        ;;
esac
RICE_EOF
chmod +x "$HOME/.local/bin/tray-drawer-toggle"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v waybar >/dev/null 2>&1; then
    wb_user="$(id -un)"
    rm -f "${XDG_RUNTIME_DIR:-/tmp}/waybar-tray-open"
    pkill -u "$wb_user" -x nm-applet 2>/dev/null || true
    pkill -u "$wb_user" -x waybar 2>/dev/null || true
    for _ in $(seq 1 20); do
        pgrep -u "$wb_user" -x waybar >/dev/null || break
        sleep 0.05
    done
    setsid waybar >/dev/null 2>&1 </dev/null &
    setsid waybar -c "$C/waybar/tray-popup.jsonc" -s "$C/waybar/tray-popup.css" >/dev/null 2>&1 </dev/null &
fi

backup "$C/fuzzel/fuzzel.ini"
cat > "$C/fuzzel/fuzzel.ini" <<'RICE_EOF'
[main]
font=JetBrains Mono:size=12
terminal=kitty -e
icon-theme=Papirus-Dark
width=40
lines=10

[colors]
background=1e1e2ee6
text=cdd6f4ff
prompt=cba6f7ff
input=cdd6f4ff
match=f38ba8ff
selection=45475aff
selection-text=cdd6f4ff
selection-match=f38ba8ff
border=cba6f7ff

[border]
width=2
radius=10
RICE_EOF

backup "$C/mako/config"
cat > "$C/mako/config" <<'RICE_EOF'
font=JetBrains Mono 11
background-color=#1e1e2eee
text-color=#cdd6f4
border-color=#cba6f7
border-size=2
border-radius=10
padding=12
default-timeout=5000
progress-color=over #cba6f7
RICE_EOF

backup "$C/kitty/kitty.conf"
cat > "$C/kitty/kitty.conf" <<'RICE_EOF'
font_family JetBrains Mono
font_size 11.5
window_padding_width 10
background_opacity 0.92
confirm_os_window_close 0

foreground #cdd6f4
background #1e1e2e
cursor     #f5e0dc
selection_foreground #1e1e2e
selection_background #f5e0dc
color0  #45475a
color8  #585b70
color1  #f38ba8
color9  #f38ba8
color2  #a6e3a1
color10 #a6e3a1
color3  #f9e2af
color11 #f9e2af
color4  #89b4fa
color12 #89b4fa
color5  #f5c2e7
color13 #f5c2e7
color6  #94e2d5
color14 #94e2d5
color7  #bac2de
color15 #a6adc8
RICE_EOF

# ---- Helper scripts in ~/.local/bin ----
mkdir -p "$HOME/.local/bin" "$HOME/Videos" "$C/qt6ct/colors"

backup "$HOME/.local/bin/osd"
cat > "$HOME/.local/bin/osd" <<'OSD_EOF'
#!/usr/bin/env bash
# Volume / brightness with an on-screen popup (a mako notification with a bar).
pop() { notify-send -t 1500 -h string:x-canonical-private-synchronous:osd -h int:value:"$2" "$1"; }
case "${1:-} ${2:-}" in
  "volume up")       wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
  "volume down")     wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
  "volume mute")     wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  "mic mute")        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
  "brightness up")   brightnessctl -q set 5%+ ;;
  "brightness down") brightnessctl -q set 5%- ;;
esac
case "${1:-}" in
  volume)
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null) || exit 0
    vol=$(LC_ALL=C awk '{printf "%.0f", $2*100}' <<<"$out")
    if [[ "$out" == *MUTED* ]]; then pop "Volume muted" 0; elif [[ "$vol" =~ ^[0-9]+$ ]]; then pop "Volume ${vol}%" "$vol"; fi ;;
  mic)
    out=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null) || exit 0
    if [[ "$out" == *MUTED* ]]; then pop "Microphone muted" 0; else pop "Microphone on" 100; fi ;;
  brightness)
    pct=$(brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d %)
    [[ "$pct" =~ ^[0-9]+$ ]] && pop "Brightness ${pct}%" "$pct" ;;
esac
OSD_EOF

backup "$HOME/.local/bin/battery-notify"
cat > "$HOME/.local/bin/battery-notify" <<'BAT_EOF'
#!/usr/bin/env bash
# Warns at 15% and 5% (average of both T480 batteries). Does not auto-suspend.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/battery-notify-$(id -u).lock"
flock -n 9 || exit 0
level=0
while true; do
  total=0; n=0; on_ac=0
  for ac in /sys/class/power_supply/AC*/online /sys/class/power_supply/ADP*/online; do
    [ -r "$ac" ] || continue
    [ "$(<"$ac")" = "1" ] && on_ac=1
  done
  for b in /sys/class/power_supply/BAT*; do
    [ -r "$b/capacity" ] || continue
    total=$((total + $(<"$b/capacity"))); n=$((n + 1))
    [ -r "$b/status" ] && [ "$(<"$b/status")" = "Charging" ] && on_ac=1
  done
  if [ "$n" -gt 0 ]; then
    pct=$((total / n))
    if [ "$on_ac" = 1 ] || [ "$pct" -gt 20 ]; then
      level=0
    elif [ "$pct" -le 5 ] && [ "$level" -lt 2 ]; then
      notify-send -u critical "Battery critical" "${pct}% left. Plug in now."; level=2
    elif [ "$pct" -le 15 ] && [ "$level" -lt 1 ]; then
      notify-send "Battery low" "${pct}% left."; level=1
    fi
  fi
  sleep 60
done
BAT_EOF

backup "$HOME/.local/bin/rec-toggle"
cat > "$HOME/.local/bin/rec-toggle" <<'REC_EOF'
#!/usr/bin/env bash
# Super+Shift+R: record a region. Super+Ctrl+R: record the screen. Same key stops.
if pgrep -x wf-recorder >/dev/null; then
  pkill -INT -x wf-recorder
  notify-send "Recording saved" "~/Videos"
  exit 0
fi
command -v wf-recorder >/dev/null || { notify-send -u critical "Recording failed" "wf-recorder is not installed"; exit 1; }
mkdir -p "$HOME/Videos"
out="$HOME/Videos/rec-$(date +%F_%H-%M-%S).mp4"
if [ "${1:-}" = "full" ]; then
  notify-send "Recording started" "Press the same keys to stop"
  wf-recorder -f "$out"
else
  region=$(slurp) && [ -n "$region" ] || exit 0
  notify-send "Recording started" "Press the same keys to stop"
  wf-recorder -g "$region" -f "$out"
fi
REC_EOF

backup "$HOME/.local/bin/screenshot"
cat > "$HOME/.local/bin/screenshot" <<'SHOT_EOF'
#!/usr/bin/env bash
# Screenshot helper for Hyprland (grim + slurp + wl-copy + mako notifications).
# Usage: screenshot [menu|full|full-copy|region|region-copy|window|delay [secs]]
set -euo pipefail

mode="${1:-menu}"
dir="$HOME/Pictures/Screenshots"

notify() {
    command -v notify-send >/dev/null 2>&1 || return 0
    notify-send -a "Screenshot" "$@" 2>/dev/null || true
}

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        notify -u critical "Screenshot failed" "$1 is not installed"
        echo "screenshot: $1 is not installed" >&2
        exit 1
    fi
}

next_file() {
    mkdir -p "$dir"
    local base="$dir/$(date +%F_%H-%M-%S)"
    local path="${base}.png"
    local n=1
    while [ -e "$path" ]; do
        path="${base}-${n}.png"
        n=$((n + 1))
    done
    printf '%s\n' "$path"
}

copy_file() {
    if command -v wl-copy >/dev/null 2>&1; then
        wl-copy --type image/png < "$1" >/dev/null 2>&1
        return 0
    fi
    return 1
}

pick_region() {
    require_cmd slurp
    pgrep -u "$(id -un)" -x slurp >/dev/null 2>&1 && exit 0
    slurp -b '#11111b66' -c '#cba6f7ff' -s '#cba6f718' -w 2 2>/dev/null || true
}

save_and_notify() {
    local file="$1"
    local label="$2"
    if copy_file "$file"; then
        notify -i "$file" "$label saved" "$(basename "$file") (copied to clipboard)"
    else
        notify -i "$file" "$label saved" "$(basename "$file")"
    fi
}

capture_full() {
    require_cmd grim
    local file
    file="$(next_file)"
    grim "$file"
    save_and_notify "$file" "Screenshot"
}

capture_full_copy() {
    require_cmd grim
    require_cmd wl-copy
    grim - | wl-copy --type image/png >/dev/null 2>&1
    notify "Screenshot copied" "Full screen copied to clipboard"
}

capture_region() {
    require_cmd grim
    local geom
    geom="$(pick_region)"
    [ -n "$geom" ] || exit 0
    local file
    file="$(next_file)"
    grim -g "$geom" "$file"
    save_and_notify "$file" "Region screenshot"
}

capture_region_copy() {
    require_cmd grim
    require_cmd wl-copy
    local geom
    geom="$(pick_region)"
    [ -n "$geom" ] || exit 0
    grim -g "$geom" - | wl-copy --type image/png >/dev/null 2>&1
    notify "Region copied" "Selection copied to clipboard"
}

capture_window() {
    require_cmd grim
    require_cmd hyprctl
    require_cmd jq
    local win mons geom
    win="$(hyprctl activewindow -j 2>/dev/null || true)"
    [ -n "$win" ] || win='{}'
    mons="$(hyprctl monitors -j 2>/dev/null || true)"
    [ -n "$mons" ] || mons='[]'
    geom="$(jq -rn --argjson w "$win" --argjson ms "$mons" '
        if ($w.address // "") == "" or ($w.size[0] // 0) <= 0 or ($w.size[1] // 0) <= 0 then
            ""
        else
            ($ms | map(select(.id == $w.monitor)) | .[0]) as $m |
            ($w.at[0]) as $wx | ($w.at[1]) as $wy |
            ($w.size[0]) as $ww | ($w.size[1]) as $wh |
            if $m != null then
                ($m.scale // 1) as $sc |
                (if (($m.transform // 0) % 2) == 1 then [$m.height, $m.width] else [$m.width, $m.height] end) as $dim |
                ($m.x) as $mx | ($m.y) as $my |
                ($mx + (($dim[0] / $sc) | floor)) as $mx2 |
                ($my + (($dim[1] / $sc) | floor)) as $my2 |
                ([ $wx, $mx ] | max) as $x1 |
                ([ $wy, $my ] | max) as $y1 |
                ([ $wx + $ww, $mx2 ] | min) as $x2 |
                ([ $wy + $wh, $my2 ] | min) as $y2 |
                if ($x2 - $x1) > 0 and ($y2 - $y1) > 0 then
                    "\($x1),\($y1) \($x2 - $x1)x\($y2 - $y1)"
                else "" end
            else
                "\($wx),\($wy) \($ww)x\($wh)"
            end
        end
    ')"
    if [ -z "$geom" ]; then
        notify "No active window" "Focus a window first or take a full-screen shot"
        exit 0
    fi
    local file
    file="$(next_file)"
    grim -g "$geom" "$file"
    save_and_notify "$file" "Window screenshot"
}

capture_delay() {
    require_cmd grim
    local secs="${1:-3}"
    [[ "$secs" =~ ^[0-9]+$ ]] && [ "$secs" -gt 0 ] || secs=3
    local hint_ms=1400
    [ "$secs" -le 1 ] && hint_ms=700
    notify -t "$hint_ms" "Screenshot in ${secs}s" "Open the menu, popup, or screen to capture"
    sleep "$secs"
    capture_full
}

case "$mode" in
    full)        capture_full ;;
    full-copy)   capture_full_copy ;;
    region)      capture_region ;;
    region-copy) capture_region_copy ;;
    window)      capture_window ;;
    delay)       capture_delay "${2:-3}" ;;
    menu)
        require_cmd fuzzel
        choice="$(printf '%s\n' \
            'Full screen (save + copy)' \
            'Full screen (copy only)' \
            'Region (save + copy)' \
            'Region (copy only)' \
            'Active window (save + copy)' \
            'Full screen in 3s (menus / popups)' \
            'Full screen in 5s (lock screen)' \
            | fuzzel --dmenu --lines=7 --width=38 --prompt 'shot ' || true)"
        case "$choice" in
            'Full screen (save + copy)')          sleep 0.18; capture_full ;;
            'Full screen (copy only)')            sleep 0.18; capture_full_copy ;;
            'Region (save + copy)')               capture_region ;;
            'Region (copy only)')                 capture_region_copy ;;
            'Active window (save + copy)')        sleep 0.18; capture_window ;;
            'Full screen in 3s (menus / popups)') capture_delay 3 ;;
            'Full screen in 5s (lock screen)')    capture_delay 5 ;;
        esac
        ;;
    *)
        echo "Usage: screenshot [menu|full|full-copy|region|region-copy|window|delay [secs]]" >&2
        exit 1
        ;;
esac
SHOT_EOF

backup "$HOME/.local/bin/keybinds"
cat > "$HOME/.local/bin/keybinds" <<'KB_EOF'
#!/usr/bin/env bash
# Instant searchable Hyprland keybind cheatsheet (Super + / · Super + ? · Super + F1).
set -euo pipefail

list_binds() {
cat <<'EOF'
[Apps]       Super + Return              Open terminal (kitty)
[Apps]       Super + D                   App launcher (fuzzel)
[Apps]       Super + B                   Browser (firefox-esr)
[Apps]       Super + E                   File manager (thunar)
[Apps]       Super + Q                   Close active window
[Apps]       Super + V                   Clipboard history (cliphist)
[Apps]       Super + N                   Dismiss notification (mako)
[Apps]       Super + Shift + N           Restore notification (mako)
[Apps]       Super + /  (or ? / F1)      Open this keybind finder
[Capture]    Super + S                   Screenshot menu (full / region / window / timer)
[Capture]    Print  (or Super + Ctrl+S)  Full screenshot -> save + copy
[Capture]    Super + Print               Full screenshot -> copy only
[Capture]    Super + Shift + S           Region screenshot -> copy only
[Capture]    Super + Alt + S             Region screenshot -> save + copy
[Capture]    Super + Shift + R           Start / stop region recording (~/Videos)
[Capture]    Super + Ctrl + R            Start / stop full recording (~/Videos)
[Windows]    Super + H / J / K / L       Move focus left / down / up / right
[Windows]    Super + Shift + H/J/K/L     Move active window
[Windows]    Super + Ctrl + H/J/K/L      Resize window (40px steps, repeat)
[Windows]    Super + Left / Right drag   Move / resize floating window
[Windows]    Super + F                   Fullscreen (hides Waybar)
[Windows]    Super + M                   Maximize (keeps Waybar & gaps)
[Windows]    Super + Shift + Space       Toggle floating / tiling
[Windows]    Super + C                   Center floating window
[Windows]    Super + P                   Toggle pseudotile
[Windows]    Super + Y                   Pin floating window (all workspaces)
[Windows]    Super + T                   Toggle split direction
[Windows]    Super + G / Super+Shift+G   Toggle tab group / next tab
[Workspaces] Super + 1..0                Switch to workspace 1-10
[Workspaces] Super + Shift + 1..0        Send window to workspace 1-10
[Workspaces] Super + Tab                 Switch to previous workspace
[Workspaces] Super + [  /  Super + ]     Previous / next workspace
[Workspaces] Super + Scroll              Previous / next workspace
[Workspaces] 3-finger horizontal swipe   Switch workspace (touchpad)
[Workspaces] Super + -                   Toggle scratchpad
[Workspaces] Super + Shift + -           Send window to scratchpad
[Switch]     Alt + Tab  (+ Shift / Esc)  MRU window switcher (hold Alt)
[Switch]     Super + Shift + Tab         Searchable window menu (all workspaces)
[Switch]     Super + W                   Cycle windows on current workspace
[Media]      Volume / Mute / Mic         Audio controls with OSD popup
[Media]      Brightness Up / Down        Backlight control with OSD popup
[Media]      Play / Next / Previous      Media transport (playerctl)
[Power]      Super + X                   Power dock (l Lock · s Suspend · e Exit · r Reboot · p Off)
[Power]      Super + Escape              Lock screen immediately (hyprlock)
[Power]      Super + Shift + Escape      Suspend immediately
[Power]      Super + Ctrl+Shift+Escape   Shut down immediately (no confirm)
[Power]      Super + Shift + E           Log out immediately
[Firewall]   fuzzel > Firewall Config    Open gufw via Wayland wrapper (gufw-wayland)
[Firewall]   Waybar tray > OpenSnitch    Outbound per-app firewall & rules
EOF
}

if command -v fuzzel >/dev/null 2>&1 && [ -n "${WAYLAND_DISPLAY:-}" ]; then
    list_binds | fuzzel --dmenu --width=76 --lines=18 --prompt 'keys ' >/dev/null || true
else
    list_binds
fi
KB_EOF

backup "$HOME/.local/bin/power-menu-daemon"
cat > "$HOME/.local/bin/power-menu-daemon" <<'PWRD_EOF'
#!/usr/bin/python3
"""Persistent GTK4 + gtk4-layer-shell Catppuccin Mocha power dock daemon (0% idle CPU).

Pre-initializes GTK4, CSS, layer-shell surface, and Papirus-Dark icons once at login
so pressing Super+X opens the dock immediately via FIFO with zero Python/GTK startup lag.
Shortcuts: l Lock · s Suspend · e Log out · r Reboot · p Shut down
"""
from ctypes import CDLL, RTLD_GLOBAL
import ctypes.util
import fcntl
import glob
import os
import pwd
import select
import signal
import stat
import subprocess
import sys
import threading
import time

# Preload libgtk4-layer-shell before importing gi (required for Wayland interposition).
# Try direct library paths first; only invoke ctypes.util.find_library (forks ldconfig) if needed.
_loaded = False
_errs = []
_candidates = []
for _pat in (
    "/usr/lib/*/libgtk4-layer-shell*.so*",
    "/usr/lib/libgtk4-layer-shell*.so*",
    "/lib/*/libgtk4-layer-shell*.so*",
    "/usr/local/lib*/libgtk4-layer-shell*.so*",
):
    _candidates.extend(sorted(glob.glob(_pat), key=len))
_candidates.extend(["libgtk4-layer-shell.so.0", "libgtk4-layer-shell.so.1", "libgtk4-layer-shell.so"])

for _lib in dict.fromkeys(_candidates):
    try:
        CDLL(_lib, mode=RTLD_GLOBAL)
        _loaded = True
        break
    except OSError as exc:
        _errs.append(f"{_lib}: {exc}")
if not _loaded:
    _found = ctypes.util.find_library("gtk4-layer-shell")
    if _found:
        try:
            CDLL(_found, mode=RTLD_GLOBAL)
            _loaded = True
        except OSError as exc:
            _errs.append(f"{_found}: {exc}")
if not _loaded:
    print("power-menu-daemon: could not load libgtk4-layer-shell:", file=sys.stderr)
    for _e in _errs:
        print(f"  {_e}", file=sys.stderr)
    raise SystemExit(1)

import gi
gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, Gio, GLib, Gtk, Gtk4LayerShell as LayerShell

RUNTIME = os.environ.get("XDG_RUNTIME_DIR") or f"/tmp/power-menu-{os.getuid()}"
os.makedirs(RUNTIME, mode=0o700, exist_ok=True)
FIFO = os.path.join(RUNTIME, "power-menu.fifo")
LOCK = os.path.join(RUNTIME, "power-menu-daemon.lock")

_lock_fd = open(LOCK, "w")
try:
    fcntl.flock(_lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
except OSError:
    raise SystemExit(0)


def _current_user():
    return os.environ.get("USER") or pwd.getpwuid(os.getuid()).pw_name


def _logout_cmd():
    if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        return ["hyprctl", "dispatch", "hl.dsp.exit()"]
    return ["loginctl", "terminate-user", _current_user()]


def _spawn_cmd(cmd):
    if cmd:
        try:
            subprocess.Popen(
                cmd,
                start_new_session=True,
                stdin=subprocess.DEVNULL,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
        except OSError as exc:
            print(f"power-menu-daemon: failed to run {cmd}: {exc}", file=sys.stderr, flush=True)
    return GLib.SOURCE_REMOVE


def _schedule_cmd(cmd):
    if not cmd:
        return
    # Give Hyprland a moment to unmap the overlay before hyprlock captures its screenshot
    if cmd[:2] == ["loginctl", "lock-session"]:
        GLib.timeout_add(120, _spawn_cmd, cmd)
    else:
        _spawn_cmd(cmd)


CSS = """
window.pwr-win,
window.pwr-win.background {
  background-color: transparent;
  background-image: none;
  box-shadow: none;
}
.pwr-backdrop {
  background-color: rgba(17, 17, 27, 0.34);
}
box.pwr-dock {
  background-color: rgba(24, 24, 37, 0.80);
  border: 2px solid #cba6f7;
  border-radius: 14px;
  padding: 12px;
  box-shadow: 0 20px 56px rgba(17, 17, 27, 0.56);
}
button.pwr-tile {
  background-image: none;
  box-shadow: none;
  background-color: rgba(49, 50, 68, 0.34);
  border: 1.5px solid transparent;
  border-radius: 10px;
  padding: 14px 8px 10px 8px;
  min-width: 96px;
  min-height: 92px;
  outline-style: none;
  transition: background-color 120ms ease, border-color 120ms ease;
}
button.pwr-tile:hover,
button.pwr-tile.selected {
  background-color: rgba(49, 50, 68, 0.78);
  border-color: #cba6f7;
}
button.pwr-tile.warn:hover,
button.pwr-tile.warn.selected {
  background-color: rgba(249, 226, 175, 0.12);
  border-color: #f9e2af;
}
button.pwr-tile.danger:hover,
button.pwr-tile.danger.selected {
  background-color: rgba(243, 139, 168, 0.13);
  border-color: #f38ba8;
}
.pwr-icon {
  color: #bac2de;
  margin-bottom: 6px;
}
button.pwr-tile:hover .pwr-icon,
button.pwr-tile.selected .pwr-icon {
  color: #cba6f7;
}
button.pwr-tile.warn:hover .pwr-icon,
button.pwr-tile.warn.selected .pwr-icon {
  color: #f9e2af;
}
button.pwr-tile.danger:hover .pwr-icon,
button.pwr-tile.danger.selected .pwr-icon {
  color: #f38ba8;
}
label.pwr-label {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  font-weight: 500;
}
label.pwr-key {
  color: #6c7086;
  font-family: "JetBrains Mono", monospace;
  font-size: 10px;
  margin-top: 2px;
}
button.pwr-tile:hover label.pwr-key,
button.pwr-tile.selected label.pwr-key {
  color: #a6adc8;
}
box.pwr-confirm {
  padding: 8px 12px;
}
label.pwr-confirm-title {
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 13px;
  font-weight: 700;
}
.pwr-confirm-icon.warn { color: #f9e2af; }
.pwr-confirm-icon.danger { color: #f38ba8; }
button.pwr-btn {
  background-image: none;
  box-shadow: none;
  background-color: #313244;
  border: 1.5px solid #45475a;
  border-radius: 10px;
  padding: 8px 18px;
  min-width: 108px;
  color: #cdd6f4;
  font-family: "JetBrains Mono", monospace;
  font-size: 12px;
  font-weight: 600;
  outline-style: none;
  transition: background-color 120ms ease, border-color 120ms ease;
}
button.pwr-btn.selected,
button.pwr-btn:hover {
  background-color: #45475a;
  border-color: #cba6f7;
}
button.pwr-btn.warn {
  color: #f9e2af;
  border-color: rgba(249, 226, 175, 0.35);
  background-color: rgba(249, 226, 175, 0.08);
}
button.pwr-btn.warn.selected,
button.pwr-btn.warn:hover {
  background-color: #f9e2af;
  border-color: #f9e2af;
  color: #11111b;
}
button.pwr-btn.danger {
  color: #f38ba8;
  border-color: rgba(243, 139, 168, 0.35);
  background-color: rgba(243, 139, 168, 0.08);
}
button.pwr-btn.danger.selected,
button.pwr-btn.danger:hover {
  background-color: #f38ba8;
  border-color: #f38ba8;
  color: #11111b;
}
"""

ACTIONS = [
    ("Lock", "l", ("system-lock-screen-symbolic", "changes-prevent-symbolic"), "", False,
     lambda: ["loginctl", "lock-session"]),
    ("Suspend", "s", ("weather-clear-night-symbolic", "system-suspend-symbolic", "media-playback-pause-symbolic"), "", False,
     lambda: ["systemctl", "suspend"]),
    ("Log out", "e", ("system-log-out-symbolic", "application-exit-symbolic"), "", False,
     _logout_cmd),
    ("Reboot", "r", ("system-reboot-symbolic", "view-refresh-symbolic"), "warn", True,
     lambda: ["systemctl", "reboot"]),
    ("Shut down", "p", ("system-shutdown-symbolic", "window-close-symbolic"), "danger", True,
     lambda: ["systemctl", "poweroff"]),
]


class PowerMenuDaemon:
    def __init__(self, app):
        self.app = app
        self.idx = None
        self.confirm_action = None
        self.confirm_idx = None
        self._closing = False
        self._opacity = 0.0
        self._fade_id = 0
        self._stop = False
        self.tiles = []

        settings = Gtk.Settings.get_default()
        if settings is not None:
            settings.set_property("gtk-application-prefer-dark-theme", True)
            settings.set_property("gtk-icon-theme-name", "Papirus-Dark")

        display = Gdk.Display.get_default()
        self.icon_theme = Gtk.IconTheme.get_for_display(display)

        provider = Gtk.CssProvider()
        if hasattr(provider, "load_from_string"):
            provider.load_from_string(CSS)
        else:
            provider.load_from_data(CSS.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_display(
            display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        self.win = Gtk.Window(application=app)
        self.win.add_css_class("pwr-win")
        self.win.set_decorated(False)
        self.win.set_hide_on_close(True)
        self.win.connect("close-request", self._on_close_request)
        # Keep resizable=True (default) when all 4 layer-shell edges are anchored so
        # GTK4 accepts the compositor's fullscreen configure size instead of clamping.

        LayerShell.init_for_window(self.win)
        LayerShell.set_namespace(self.win, "power-menu")
        self._apply_layer_props(LayerShell.KeyboardMode.NONE)

        self.backdrop = Gtk.CenterBox(orientation=Gtk.Orientation.VERTICAL)
        self.backdrop.add_css_class("pwr-backdrop")
        self.backdrop.set_hexpand(True)
        self.backdrop.set_vexpand(True)

        self.dock = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        self.dock.add_css_class("pwr-dock")
        self.dock.set_halign(Gtk.Align.CENTER)
        self.dock.set_valign(Gtk.Align.CENTER)
        self.dock.set_hexpand(False)
        self.dock.set_vexpand(False)

        self.stack = Gtk.Stack()
        self.stack.set_hhomogeneous(False)
        self.stack.set_vhomogeneous(False)
        self.stack.set_transition_type(Gtk.StackTransitionType.CROSSFADE)
        self.stack.set_transition_duration(110)

        # Page 1: compact 5-tile horizontal row
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        for i, (label, key, icons, tone, _confirm, _cmd_fn) in enumerate(ACTIONS):
            btn = Gtk.Button()
            btn.add_css_class("pwr-tile")
            if tone:
                btn.add_css_class(tone)
            btn.set_focusable(False)

            inner = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
            inner.set_halign(Gtk.Align.CENTER)
            inner.set_valign(Gtk.Align.CENTER)

            icon_w = self._make_icon(icons, key.upper(), 26)
            icon_w.add_css_class("pwr-icon")
            inner.append(icon_w)

            lbl = Gtk.Label(label=label)
            lbl.add_css_class("pwr-label")
            inner.append(lbl)

            hint = Gtk.Label(label=key)
            hint.add_css_class("pwr-key")
            inner.append(hint)

            btn.set_child(inner)
            btn.connect("clicked", lambda _b, idx=i: self._trigger(idx))

            motion = Gtk.EventControllerMotion()
            motion.connect("enter", lambda _m, _x, _y, idx=i: self._select(idx))
            motion.connect("leave", lambda _m, idx=i: self._leave_tile(idx))
            btn.add_controller(motion)

            row.append(btn)
            self.tiles.append(btn)

        self.stack.add_named(row, "menu")

        # Page 2: compact inline confirmation (zero empty rows)
        confirm_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14)
        confirm_box.add_css_class("pwr-confirm")
        confirm_box.set_halign(Gtk.Align.CENTER)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        header.set_halign(Gtk.Align.CENTER)
        self.confirm_icon_slot = Gtk.Box()
        self.confirm_title = Gtk.Label(label="")
        self.confirm_title.add_css_class("pwr-confirm-title")
        header.append(self.confirm_icon_slot)
        header.append(self.confirm_title)
        confirm_box.append(header)

        btn_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        btn_row.set_halign(Gtk.Align.CENTER)

        self.cancel_btn = Gtk.Button(label="Cancel")
        self.cancel_btn.add_css_class("pwr-btn")
        self.cancel_btn.set_focusable(False)
        self.cancel_btn.connect("clicked", lambda _b: self._leave_confirm())
        cm0 = Gtk.EventControllerMotion()
        cm0.connect("enter", lambda _m, _x, _y: self._select_confirm(0))
        cm0.connect("leave", lambda _m: self._leave_confirm_btn(0))
        self.cancel_btn.add_controller(cm0)

        self.ok_btn = Gtk.Button(label="Confirm")
        self.ok_btn.add_css_class("pwr-btn")
        self.ok_btn.set_focusable(False)
        self.ok_btn.connect("clicked", lambda _b: self._finish_confirm())
        cm1 = Gtk.EventControllerMotion()
        cm1.connect("enter", lambda _m, _x, _y: self._select_confirm(1))
        cm1.connect("leave", lambda _m: self._leave_confirm_btn(1))
        self.ok_btn.add_controller(cm1)

        btn_row.append(self.cancel_btn)
        btn_row.append(self.ok_btn)
        confirm_box.append(btn_row)

        self.stack.add_named(confirm_box, "confirm")
        self.dock.append(self.stack)
        self.backdrop.set_center_widget(self.dock)
        self.win.set_child(self.backdrop)

        # Keyboard navigation
        key_ctrl = Gtk.EventControllerKey()
        key_ctrl.connect("key-pressed", self._on_key)
        self.win.add_controller(key_ctrl)

        # Clear highlight whenever pointer leaves the dock area
        dock_motion = Gtk.EventControllerMotion()
        dock_motion.connect("leave", lambda _m: (self._select(None), self._select_confirm(None)))
        self.dock.add_controller(dock_motion)

        # Click outside the centered dock to dismiss
        click_ctrl = Gtk.GestureClick()
        click_ctrl.connect("pressed", self._on_backdrop_click)
        self.win.add_controller(click_ctrl)

        # Create/open private command FIFO only after the UI is ready to show immediately
        try:
            st = os.lstat(FIFO)
            is_fifo = stat.S_ISFIFO(st.st_mode)
        except FileNotFoundError:
            is_fifo = False
        if not is_fifo:
            try:
                os.unlink(FIFO)
            except FileNotFoundError:
                pass
            os.mkfifo(FIFO, 0o600)

        self.fd = os.open(FIFO, os.O_RDWR | os.O_NONBLOCK)
        threading.Thread(target=self._fifo_loop, daemon=True).start()

    def _apply_layer_props(self, kb_mode):
        LayerShell.set_layer(self.win, LayerShell.Layer.OVERLAY)
        LayerShell.set_keyboard_mode(self.win, kb_mode)
        LayerShell.set_exclusive_zone(self.win, -1)
        for edge in (
            LayerShell.Edge.TOP,
            LayerShell.Edge.BOTTOM,
            LayerShell.Edge.LEFT,
            LayerShell.Edge.RIGHT,
        ):
            LayerShell.set_anchor(self.win, edge, True)

    def _on_close_request(self, _win):
        self.hide_menu(instant=True)
        return True

    def _make_icon(self, names, fallback_text, size):
        for name in names:
            if self.icon_theme.has_icon(name):
                img = Gtk.Image.new_from_icon_name(name)
                img.set_pixel_size(size)
                return img
        lbl = Gtk.Label(label=fallback_text)
        lbl.set_size_request(size, size)
        return lbl

    def _cancel_fade(self):
        if self._fade_id:
            GLib.source_remove(self._fade_id)
            self._fade_id = 0

    def _start_fade(self, target, duration, on_done=None):
        self._cancel_fade()
        start_op = self._opacity
        if duration <= 0 or abs(target - start_op) < 0.001:
            self._opacity = target
            self.backdrop.set_opacity(target)
            if on_done:
                on_done()
            return
        start_t = time.monotonic()

        def _step():
            t = min(1.0, (time.monotonic() - start_t) / duration)
            eased = 1.0 - (1.0 - t) ** 3
            self._opacity = start_op + (target - start_op) * eased
            self.backdrop.set_opacity(self._opacity)
            if t >= 1.0:
                self._fade_id = 0
                if on_done:
                    on_done()
                return GLib.SOURCE_REMOVE
            return GLib.SOURCE_CONTINUE

        self._fade_id = GLib.timeout_add(16, _step)

    def _reset_state(self):
        self.confirm_action = None
        self._select(None)
        self._select_confirm(None)
        self.stack.set_transition_duration(0)
        self.stack.set_visible_child_name("menu")
        self.stack.set_transition_duration(110)

    def show_menu(self):
        self._cancel_fade()
        self._closing = False
        self._reset_state()
        self._apply_layer_props(LayerShell.KeyboardMode.EXCLUSIVE)
        self._opacity = 1.0
        self.backdrop.set_opacity(1.0)
        self.win.set_visible(True)
        self.win.present()

    def hide_menu(self, cmd=None, instant=False):
        if self._closing and cmd is None:
            return
        self._closing = True
        self._cancel_fade()

        def _done():
            self.win.set_visible(False)
            LayerShell.set_keyboard_mode(self.win, LayerShell.KeyboardMode.NONE)
            self._closing = False
            self._opacity = 0.0
            self._reset_state()
            if cmd is not None:
                _schedule_cmd(cmd)

        if instant or cmd is not None or not self.win.get_mapped():
            _done()
            return
        dur = max(0.03, 0.07 * self._opacity)
        self._start_fade(0.0, dur, on_done=_done)

    def handle(self, cmd):
        if cmd == "toggle":
            if self.win.get_visible() and not self._closing:
                self.hide_menu()
            else:
                self.show_menu()
        elif cmd == "show":
            self.show_menu()
        elif cmd == "hide":
            self.hide_menu()
        return GLib.SOURCE_REMOVE

    def shutdown(self):
        self._stop = True
        self._cancel_fade()
        try:
            self.win.set_visible(False)
        except Exception:
            pass
        if getattr(self, "fd", -1) >= 0:
            fd = self.fd
            self.fd = -1
            try:
                os.close(fd)
            except OSError:
                pass
        try:
            os.unlink(FIFO)
        except OSError:
            pass

    def _fifo_loop(self):
        buf = ""
        while not self._stop:
            fd = self.fd
            if fd < 0:
                break
            try:
                select.select([fd], [], [], 1.0)
            except (OSError, ValueError):
                break
            while not self._stop:
                try:
                    chunk = os.read(fd, 4096)
                except BlockingIOError:
                    break
                except OSError:
                    return
                if not chunk:
                    break
                buf += chunk.decode("utf-8", "ignore")
                while "\n" in buf:
                    line, buf = buf.split("\n", 1)
                    cmd = line.strip()
                    if cmd:
                        GLib.idle_add(self.handle, cmd)

    def _select(self, idx):
        if idx is None:
            self.idx = None
            for btn in self.tiles:
                btn.remove_css_class("selected")
            return
        self.idx = idx % len(self.tiles)
        for i, btn in enumerate(self.tiles):
            if i == self.idx:
                btn.add_css_class("selected")
            else:
                btn.remove_css_class("selected")

    def _leave_tile(self, idx):
        if self.idx == idx:
            self._select(None)

    def _select_confirm(self, idx):
        if idx is None:
            self.confirm_idx = None
            self.cancel_btn.remove_css_class("selected")
            self.ok_btn.remove_css_class("selected")
            return
        self.confirm_idx = idx % 2
        if self.confirm_idx == 0:
            self.cancel_btn.add_css_class("selected")
            self.ok_btn.remove_css_class("selected")
        else:
            self.cancel_btn.remove_css_class("selected")
            self.ok_btn.add_css_class("selected")

    def _leave_confirm_btn(self, idx):
        if self.confirm_idx == idx:
            self._select_confirm(None)

    def _trigger(self, idx):
        if self._closing:
            return
        label, key, icons, tone, needs_confirm, cmd_fn = ACTIONS[idx]
        if not needs_confirm:
            self.hide_menu(cmd=cmd_fn(), instant=True)
            return
        self.confirm_action = (label, tone, cmd_fn)
        while True:
            child = self.confirm_icon_slot.get_first_child()
            if child is None:
                break
            self.confirm_icon_slot.remove(child)
        icon_w = self._make_icon(icons, key.upper(), 20)
        icon_w.add_css_class("pwr-confirm-icon")
        if tone:
            icon_w.add_css_class(tone)
        self.confirm_icon_slot.append(icon_w)
        self.confirm_title.set_text(f"{label} now?")
        self.ok_btn.set_label(label)
        self.ok_btn.remove_css_class("warn")
        self.ok_btn.remove_css_class("danger")
        if tone:
            self.ok_btn.add_css_class(tone)
        self._select_confirm(None)
        self.stack.set_visible_child_name("confirm")

    def _leave_confirm(self):
        if self._closing:
            return
        self.confirm_action = None
        self._select_confirm(None)
        self._select(None)
        self.stack.set_visible_child_name("menu")

    def _finish_confirm(self):
        if self._closing or self.confirm_action is None:
            return
        _label, _tone, cmd_fn = self.confirm_action
        self.hide_menu(cmd=cmd_fn(), instant=True)

    def _on_backdrop_click(self, _gesture, _n_press, x, y):
        if self._closing:
            return
        picked = self.win.pick(x, y, Gtk.PickFlags.DEFAULT)
        if picked is not None and (picked is self.dock or picked.is_ancestor(self.dock)):
            return
        self.hide_menu()

    def _on_key(self, _ctrl, keyval, _keycode, _state):
        if self._closing:
            return True
        low = Gdk.keyval_to_lower(keyval)
        if self.confirm_action is not None:
            if keyval == Gdk.KEY_Escape or low in (ord("n"), ord("q")):
                self._leave_confirm()
                return True
            if low == ord("y"):
                self._finish_confirm()
                return True
            if keyval in (Gdk.KEY_Left, Gdk.KEY_Right, Gdk.KEY_Tab, Gdk.KEY_ISO_Left_Tab):
                self._select_confirm(0 if self.confirm_idx is None else (self.confirm_idx + 1))
                return True
            if keyval in (Gdk.KEY_Return, Gdk.KEY_KP_Enter, Gdk.KEY_space):
                if self.confirm_idx == 1:
                    self._finish_confirm()
                else:
                    self._leave_confirm()
                return True
            return False

        if keyval == Gdk.KEY_Escape or low == ord("q"):
            self.hide_menu()
            return True
        if keyval in (Gdk.KEY_Left, Gdk.KEY_ISO_Left_Tab):
            self._select((len(self.tiles) - 1) if self.idx is None else (self.idx - 1))
            return True
        if keyval in (Gdk.KEY_Right, Gdk.KEY_Tab):
            self._select(0 if self.idx is None else (self.idx + 1))
            return True
        if keyval in (Gdk.KEY_Return, Gdk.KEY_KP_Enter, Gdk.KEY_space):
            if self.idx is not None:
                self._trigger(self.idx)
            else:
                self._select(0)
            return True
        for i, (_lbl, key, _icons, _tone, _c, _fn) in enumerate(ACTIONS):
            if low == ord(key):
                self._select(i)
                self._trigger(i)
                return True
        return False


def main():
    app = Gtk.Application(
        application_id="org.t480.powermenu",
        flags=Gio.ApplicationFlags.NON_UNIQUE,
    )
    holder = {"daemon": None}

    def _on_activate(a):
        a.hold()
        holder["daemon"] = PowerMenuDaemon(a)

    def _on_signal():
        d = holder["daemon"]
        if d is not None:
            d.shutdown()
        app.quit()
        return GLib.SOURCE_REMOVE

    app.connect("activate", _on_activate)
    GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, _on_signal)
    GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGINT, _on_signal)
    try:
        app.run(None)
    finally:
        d = holder["daemon"]
        if d is not None:
            d.shutdown()


if __name__ == "__main__":
    main()
PWRD_EOF

backup "$HOME/.local/bin/power-menu"
cat > "$HOME/.local/bin/power-menu" <<'PWR_EOF'
#!/usr/bin/env bash
# Instant FIFO client for power-menu-daemon (auto-starts daemon; falls back to tight fuzzel).
cmd="${1:-toggle}"
dir="${XDG_RUNTIME_DIR:-/tmp/power-menu-$(id -u)}"
fifo="$dir/power-menu.fifo"
lock="$dir/power-menu-daemon.lock"

# Hot path: daemon already running -> signal FIFO and exit in a few milliseconds
if [ -p "$fifo" ] && [ -e "$lock" ] && ! ( exec 8<"$lock" && flock -n 8 ) 2>/dev/null; then
    if timeout 1 sh -c 'printf "%s\n" "$1" > "$2"' _ "$cmd" "$fifo" 2>/dev/null; then
        exit 0
    fi
fi

# Cold path: start daemon once if not already alive
mkdir -p "$dir" && chmod 700 "$dir" 2>/dev/null || true
dpid=""
if [ ! -e "$lock" ] || ( exec 8<"$lock" && flock -n 8 ) 2>/dev/null; then
    rm -f "$fifo"
    setsid "$HOME/.local/bin/power-menu-daemon" >"$dir/power-menu-daemon.log" 2>&1 </dev/null &
    dpid=$!
fi

for ((i = 0; i < 60; i++)); do
    [ -p "$fifo" ] && break
    if [ -n "$dpid" ] && ! kill -0 "$dpid" 2>/dev/null; then
        break
    fi
    sleep 0.025
done

if [ -p "$fifo" ] && timeout 1 sh -c 'printf "%s\n" "$1" > "$2"' _ "$cmd" "$fifo" 2>/dev/null; then
    exit 0
fi

# Fallback when gtk4-layer-shell is unavailable
command -v fuzzel >/dev/null 2>&1 || exit 1
choice="$(printf 'Lock\nSuspend\nLog out\nReboot\nShut down\n' \
    | fuzzel --dmenu --lines=5 --width=22 --prompt 'power ' || true)"
case "$choice" in
    Lock)
        sleep 0.12
        exec loginctl lock-session
        ;;
    Suspend)
        exec systemctl suspend
        ;;
    "Log out")
        if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
            exec hyprctl dispatch 'hl.dsp.exit()'
        fi
        exec loginctl terminate-user "${USER:-$(id -un)}"
        ;;
    Reboot|"Shut down")
        confirm="$(printf 'No\nYes\n' \
            | fuzzel --dmenu --lines=2 --width=22 --prompt "$choice? " || true)"
        if [ "$confirm" = "Yes" ]; then
            [ "$choice" = "Reboot" ] && exec systemctl reboot || exec systemctl poweroff
        fi
        ;;
esac
PWR_EOF

backup "$HOME/.local/bin/apply-theme"
cat > "$HOME/.local/bin/apply-theme" <<'THEME_EOF'
#!/usr/bin/env bash
# Dark GTK apps, Papirus icons, Adwaita cursor. Runs at every login.
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
gsettings set org.gnome.desktop.interface cursor-size 24
THEME_EOF

chmod +x "$HOME"/.local/bin/{osd,battery-notify,rec-toggle,screenshot,keybinds,power-menu-daemon,power-menu,apply-theme}

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    pkill -f "$HOME/.local/bin/power-menu-daemon" 2>/dev/null || true
    for _ in $(seq 1 20); do
        pgrep -f "$HOME/.local/bin/power-menu-daemon" >/dev/null || break
        sleep 0.05
    done
    pwr_runtime="${XDG_RUNTIME_DIR:-/tmp/power-menu-$(id -u)}"
    mkdir -p "$pwr_runtime" && chmod 700 "$pwr_runtime" 2>/dev/null || true
    rm -f "$pwr_runtime/power-menu.fifo" "$pwr_runtime/power-menu.pid"
    setsid "$HOME/.local/bin/power-menu-daemon" >"$pwr_runtime/power-menu-daemon.log" 2>&1 </dev/null &
    sleep 0.4
    if ! pgrep -f "$HOME/.local/bin/power-menu-daemon" >/dev/null; then
        echo "Warning: power-menu-daemon failed to start (fuzzel fallback will be used). Log:"
        cat "$pwr_runtime/power-menu-daemon.log" 2>/dev/null || true
    fi
fi

# ---- GTK 3 & GTK 4 settings (Papirus-Dark icons + dark theme immediately) ----
for d in "$C/gtk-3.0" "$C/gtk-4.0"; do
    mkdir -p "$d"
    backup "$d/settings.ini"
    cat > "$d/settings.ini" <<'GTK_EOF'
[Settings]
gtk-application-prefer-dark-theme=1
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
GTK_EOF
done
if [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    "$HOME/.local/bin/apply-theme" >/dev/null 2>&1 || true
fi

# ---- Qt6 theme (qt6ct, Catppuccin Mocha palette) ----
backup "$C/qt6ct/qt6ct.conf"
cat > "$C/qt6ct/qt6ct.conf" <<QT_EOF
[Appearance]
color_scheme_path=$HOME/.config/qt6ct/colors/catppuccin-mocha.conf
custom_palette=true
icon_theme=Papirus-Dark
standard_dialogs=default
style=Fusion
QT_EOF

backup "$C/qt6ct/colors/catppuccin-mocha.conf"
cat > "$C/qt6ct/colors/catppuccin-mocha.conf" <<'QTC_EOF'
[ColorScheme]
active_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086, #ffcba6f7
inactive_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086, #ffcba6f7
disabled_colors=#ff6c7086, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ff6c7086, #fff5e0dc, #ff6c7086, #ff1e1e2e, #ff181825, #ff11111b, #ff45475a, #ff6c7086, #ff6c7086, #ff6c7086, #ff313244, #ff000000, #ff313244, #ff6c7086, #ff6c7086, #ff45475a
QTC_EOF

# ---- Qt5 theme (qt5ct) — OpenSnitch's UI is Qt5 on Debian 13; same Catppuccin palette ----
mkdir -p "$C/qt5ct/colors"
backup "$C/qt5ct/qt5ct.conf"
cat > "$C/qt5ct/qt5ct.conf" <<QT5_EOF
[Appearance]
color_scheme_path=$HOME/.config/qt5ct/colors/catppuccin-mocha.conf
custom_palette=true
icon_theme=Papirus-Dark
standard_dialogs=default
style=Fusion
QT5_EOF

# Qt5 palettes have 21 roles (Qt6 added a 22nd, "Accent"), so this is the qt6ct list minus its last entry.
backup "$C/qt5ct/colors/catppuccin-mocha.conf"
cat > "$C/qt5ct/colors/catppuccin-mocha.conf" <<'QT5C_EOF'
[ColorScheme]
active_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086
inactive_colors=#ffcdd6f4, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ffcdd6f4, #fff5e0dc, #ffcdd6f4, #ff1e1e2e, #ff181825, #ff11111b, #ffcba6f7, #ff1e1e2e, #ff89b4fa, #ffb4befa, #ff313244, #ff000000, #ff313244, #ffcdd6f4, #ff6c7086
disabled_colors=#ff6c7086, #ff313244, #ff45475a, #ff3b3d4f, #ff11111b, #ff1e1e2e, #ff6c7086, #fff5e0dc, #ff6c7086, #ff1e1e2e, #ff181825, #ff11111b, #ff45475a, #ff6c7086, #ff6c7086, #ff6c7086, #ff313244, #ff000000, #ff313244, #ff6c7086, #ff6c7086
QT5C_EOF

# Check that the packages from the guide are installed
missing=""
for c in jq udiskie file-roller wf-recorder qt6ct gsettings notify-send 7z; do
    command -v "$c" >/dev/null || missing="$missing $c"
done
command -v imv >/dev/null || command -v imv-wayland >/dev/null || command -v imv-x11 >/dev/null || missing="$missing imv"
if [ -x /usr/bin/python3 ]; then
    /usr/bin/python3 -c 'import gi' 2>/dev/null || missing="$missing python3-gi"
    /usr/bin/python3 -c 'import gi; gi.require_version("Gtk","4.0"); from gi.repository import Gtk' 2>/dev/null || missing="$missing gir1.2-gtk-4.0"
    /usr/bin/python3 -c 'import gi; gi.require_version("Gtk4LayerShell","1.0"); from gi.repository import Gtk4LayerShell' 2>/dev/null || missing="$missing gir1.2-gtk4layershell-1.0"
else
    missing="$missing python3"
fi
[ -z "$missing" ] || echo "Missing commands:$missing . Install the extras from section 4 of the guide."

# Optional: HyprMod (GTK settings app, not packaged in Debian)
if [ "${INSTALL_HYPRMOD:-0}" = "1" ]; then
    sudo apt install -y pipx git lua5.4 python3-gi python3-cairo gir1.2-adw-1 \
        libcairo2-dev libgirepository-2.0-dev pkg-config python3-dev gcc
    if pipx install --system-site-packages git+https://github.com/BlueManCZ/hyprmod.git; then
        echo "HyprMod installed to ~/.local/bin/hyprmod. Run it from a terminal."
    else
        echo "HyprMod install failed, skipping. Everything else is already set up."
    fi
fi

# ---- Boot Loading Screen helper (Plymouth + optional hidden GRUB + quiet Hyprland) ----
cat > "$HOME/.local/bin/apply-bootsplash" <<'BS_EOF'
#!/usr/bin/env bash
# Opt-in silent boot & Catppuccin Mocha Plymouth splash for ThinkPad T480 (Debian 13).
# Runtime overrides:
#   STYLE=ring|dots|bar
#   BG=mocha|crust|black|wallpaper   BG_IMAGE=/path/to/wall.png
#   LOGO=emblem|takkun|none|custom|/path/to/logo.png   (custom reads ~/.config/plymouth/logo.png)
#   FADE=black|bgrt|0   (default: black for clean GRUB boot; use bgrt with setup-zeroblink-boot.sh / systemd-boot; 1 = alias for black)
#   HIDE_GRUB=1|0
# To completely revert everything:
#   ~/.local/bin/apply-bootsplash --uninstall
set -euo pipefail

STAMP="$(date +%s)"
THEME_DIR="/usr/share/plymouth/themes/catppuccin-mocha"
BACKUP_DIR="/var/backups/t480-bootsplash"

if [ "${1:-}" = "--uninstall" ] || [ "${1:-}" = "uninstall" ]; then
    echo "Removing Catppuccin Mocha Plymouth splash and restoring default boot settings..."
    sudo rm -f /etc/systemd/system/greetd.service.d/plymouth.conf
    sudo rm -f /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf
    sudo rm -f /etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/greetd.service.d 2>/dev/null || true
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/plymouth-quit.service.d 2>/dev/null || true
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/plymouth-quit-wait.service.d 2>/dev/null || true
    sudo systemctl daemon-reload

    if [ -f /etc/greetd/environments ]; then
        sudo cp /etc/greetd/environments "/etc/greetd/environments.bak-${STAMP}"
        grep -vx 'start-hyprland-quiet' /etc/greetd/environments | sudo tee /etc/greetd/environments.tmp >/dev/null || true
        sudo mv /etc/greetd/environments.tmp /etc/greetd/environments
        sudo chmod 0644 /etc/greetd/environments
    fi
    sudo rm -f /usr/local/bin/start-hyprland-quiet

    # Restore original /etc/grub.d/10_linux only if our patch marker is still present
    # (never downgrade a newer file replaced by an apt upgrade of grub-common)
    if [ -f /etc/grub.d/10_linux ] && grep -q 't480-bootsplash' /etc/grub.d/10_linux; then
        if [ -f "$BACKUP_DIR/10_linux.orig" ]; then
            sudo install -m 0755 -o root -g root "$BACKUP_DIR/10_linux.orig" /etc/grub.d/10_linux
        else
            sudo /usr/bin/python3 - <<'GRUB10_UNDO'
import re
p = "/etc/grub.d/10_linux"
txt = open(p, "r", encoding="utf-8").read()
txt = re.sub(r'^quiet_boot="1"[ \t]*# t480-bootsplash$', 'quiet_boot="0"', txt, flags=re.M)
txt = re.sub(r'^([ \t]*)# t480-bootsplash: ', r'\1', txt, flags=re.M)
with open(p, "w", encoding="utf-8") as f:
    f.write(txt)
GRUB10_UNDO
            sudo chmod 0755 /etc/grub.d/10_linux
        fi
    fi
    sudo rm -f "$BACKUP_DIR/10_linux.orig"

    if [ -f /etc/default/grub ]; then
        sudo cp /etc/default/grub "/etc/default/grub.bak-${STAMP}"
        sudo /usr/bin/python3 - <<'GRUB_UNDO'
import re, sys
path = sys.argv[1] if len(sys.argv) > 1 else "/etc/default/grub"
txt = open(path, "r", encoding="utf-8").read()
drop = {
    "splash",
    "loglevel=3",
    "systemd.show_status=auto",
    "rd.udev.log_level=3",
    "udev.log_level=3",
    "vt.global_cursor_default=0",
}
def clean_cmdline(m):
    q = m.group(1)
    tokens = [t for t in m.group(2).split() if t not in drop]
    if "quiet" not in tokens:
        tokens.insert(0, "quiet")
    return f"GRUB_CMDLINE_LINUX_DEFAULT={q}{' '.join(tokens)}{q}"
txt = re.sub(r'''^GRUB_CMDLINE_LINUX_DEFAULT=(["'])(.*?)\1''', clean_cmdline, txt, count=1, flags=re.M)
txt = re.sub(r'^GRUB_HIDDEN_TIMEOUT_QUIET=.*\n?', '', txt, flags=re.M)
txt = re.sub(r'''^GRUB_GFXPAYLOAD_LINUX=["']?keep["']?[ \t]*\n?''', '', txt, flags=re.M)
txt = re.sub(r'''^GRUB_TERMINAL_OUTPUT=["']?console["']?[ \t]*\n?''', '', txt, flags=re.M)
if re.search(r'''^GRUB_TIMEOUT_STYLE=["']?hidden["']?[ \t]*$''', txt, re.M):
    txt = re.sub(r'^GRUB_TIMEOUT_STYLE=.*$', 'GRUB_TIMEOUT_STYLE=menu', txt, count=1, flags=re.M)
    if re.search(r'''^GRUB_TIMEOUT=["']?[01]["']?[ \t]*$''', txt, re.M):
        txt = re.sub(r'^GRUB_TIMEOUT=.*$', 'GRUB_TIMEOUT=5', txt, count=1, flags=re.M)
with open(path, "w", encoding="utf-8") as f:
    f.write(txt)
GRUB_UNDO
        sudo update-grub
    fi

    # Restore original /etc/plymouth/plymouthd.conf (removes ShowDelay=0 override)
    if [ -f "$BACKUP_DIR/plymouthd.conf.orig" ]; then
        sudo install -m 0644 -o root -g root "$BACKUP_DIR/plymouthd.conf.orig" /etc/plymouth/plymouthd.conf
        sudo rm -f "$BACKUP_DIR/plymouthd.conf.orig"
    elif [ -f /etc/plymouth/plymouthd.conf ]; then
        sudo /usr/bin/python3 - <<'PLY_UNDO'
import re
p = "/etc/plymouth/plymouthd.conf"
txt = open(p, "r", encoding="utf-8").read()
txt = re.sub(r'^[ \t]*ShowDelay=0[ \t]*\n?', '', txt, flags=re.M)
with open(p, "w", encoding="utf-8") as f:
    f.write(txt)
PLY_UNDO
    fi
    sudo rmdir --ignore-fail-on-non-empty "$BACKUP_DIR" 2>/dev/null || true

    sudo rm -rf "$THEME_DIR"
    if command -v plymouth-set-default-theme >/dev/null 2>&1; then
        sudo plymouth-set-default-theme -R details >/dev/null 2>&1 || sudo update-initramfs -u
    fi
    echo "Reverted silent boot & Plymouth theme. You can now reboot safely."
    exit 0
fi

STYLE="${STYLE:-ring}"
BG="${BG:-crust}"
BG_IMAGE="${BG_IMAGE:-}"
LOGO="${LOGO:-takkun}"
FADE="${FADE:-black}"
HIDE_GRUB="${HIDE_GRUB:-1}"
ACCENT="cba6f7"
SECONDARY="89b4fa"
TERTIARY="f5c2e7"

# Accept legacy FADE=1 as alias for FADE=black
if [ "$FADE" = "1" ]; then
    FADE="black"
fi

case "$STYLE" in
    ring|dots|bar) ;;
    *) echo "Invalid STYLE '$STYLE'. Use: ring, dots, or bar." >&2; exit 1 ;;
esac
case "$BG" in
    mocha|crust|black|wallpaper) ;;
    *) echo "Invalid BG '$BG'. Use: mocha, crust, black, or wallpaper." >&2; exit 1 ;;
esac
case "$FADE" in
    bgrt|black|0) ;;
    *) echo "Invalid FADE '$FADE'. Use: bgrt, black, or 0." >&2; exit 1 ;;
esac
case "$HIDE_GRUB" in
    0|1) ;;
    *) echo "Invalid HIDE_GRUB '$HIDE_GRUB'. Use: 0 or 1." >&2; exit 1 ;;
esac

# Check /boot free space (>= 100 MB) before rebuilding initramfs
if [ -d /boot ]; then
    avail_kb=$(df -Pk /boot | awk 'NR==2 {print $4}')
    if [ -n "${avail_kb:-}" ] && [ "$avail_kb" -lt 102400 ]; then
        echo "Aborting: less than 100 MB free on /boot ($((avail_kb / 1024)) MB available). Free space (e.g. sudo apt autoremove) before rebuilding initramfs." >&2
        exit 1
    fi
fi

convert_to_png() {
    local src="$1" dst="$2"
    [ -f "$src" ] || return 1
    if /usr/bin/python3 -c 'import sys; d=open(sys.argv[1],"rb").read(8); sys.exit(0 if d==b"\x89PNG\r\n\x1a\n" else 1)' "$src"; then
        cp "$src" "$dst"
        return 0
    fi
    if /usr/bin/python3 -c 'import sys; from PIL import Image; Image.open(sys.argv[1]).convert("RGBA").save(sys.argv[2], "PNG")' "$src" "$dst" 2>/dev/null; then
        return 0
    fi
    if command -v ffmpeg >/dev/null 2>&1 && ffmpeg -loglevel error -y -i "$src" "$dst" 2>/dev/null; then
        return 0
    fi
    if command -v convert >/dev/null 2>&1 && convert "$src" "$dst" 2>/dev/null; then
        return 0
    fi
    return 2
}

echo "Configuring silent boot & splash (style: ${STYLE}, bg: ${BG}, logo: ${LOGO}, fade: ${FADE}, hide GRUB: ${HIDE_GRUB})..."

pkgs=()
command -v plymouth >/dev/null 2>&1 || pkgs+=(plymouth)
if [ ! -f /usr/lib/x86_64-linux-gnu/plymouth/script.so ] && [ ! -f /usr/lib/plymouth/script.so ]; then
    pkgs+=(plymouth-themes)
fi
if [ "${#pkgs[@]}" -gt 0 ]; then
    sudo apt-get update -qq
    sudo apt-get install -y "${pkgs[@]}"
fi

# 1. Early Intel KMS (i915) so native panel resolution activates before Plymouth starts
if [ -f /etc/initramfs-tools/modules ]; then
    if ! grep -qxE '\s*i915\s*' /etc/initramfs-tools/modules; then
        sudo cp /etc/initramfs-tools/modules "/etc/initramfs-tools/modules.bak-${STAMP}"
        echo "i915" | sudo tee -a /etc/initramfs-tools/modules >/dev/null
    fi
fi

# 2. Build & install Catppuccin Mocha Plymouth theme (pure Python 3 stdlib, zero pip deps)
TMP_THEME="$(mktemp -d)"
BGRT_TMP=""
trap 'rm -rf "$TMP_THEME" "${BGRT_TMP:-}"' EXIT

/usr/bin/python3 - "$TMP_THEME" "$STYLE" "$ACCENT" "$SECONDARY" "$TERTIARY" "$LOGO" <<'PY_EOF'
import math, os, struct, sys, zlib

out_dir, style, acc_hex, sec_hex, ter_hex = sys.argv[1:6]
logo_mode = sys.argv[6] if len(sys.argv) > 6 else "emblem"

def hex_rgb(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))

def write_png(path, w, h, rows):
    raw = b"".join(b"\x00" + bytes(r) for r in rows)
    def chunk(tag, data):
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack("!IIBBBBB", w, h, 8, 6, 0, 0, 0)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))

def write_solid(path, r, g, b, a):
    row = bytes([r, g, b, a]) * 4
    write_png(path, 4, 4, [row] * 4)

def clamp01(v):
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)

def mix(c1, c2, t):
    return (
        int(c1[0] + (c2[0] - c1[0]) * t + 0.5),
        int(c1[1] + (c2[1] - c1[1]) * t + 0.5),
        int(c1[2] + (c2[2] - c1[2]) * t + 0.5),
    )

def sd_round_box(px, py, bx, by, r):
    qx = abs(px) - bx + r
    qy = abs(py) - by + r
    return math.hypot(max(qx, 0.0), max(qy, 0.0)) + min(max(qx, qy), 0.0) - r

acc = hex_rgb(acc_hex)
sec = hex_rgb(sec_hex)
ter = hex_rgb(ter_hex)
crust = (17, 17, 27)
mantle = (24, 24, 37)
surface0 = (49, 50, 68)
surface1 = (69, 71, 90)
text_col = (205, 214, 244)

# Tiny 4x4 overlays scaled inside Plymouth (negligible initramfs footprint)
write_solid(os.path.join(out_dir, "black.png"), 0, 0, 0, 255)
write_solid(os.path.join(out_dir, "scrim.png"), 17, 17, 27, 158)

def render_logo():
    w = h = 76
    rows = []
    for y in range(h):
        row = bytearray(w * 4)
        for x in range(w):
            px = x - (w - 1) * 0.5
            py = y - (h - 1) * 0.5
            d_out = sd_round_box(px, py, 32.0, 32.0, 14.0)
            a_out = clamp01(0.5 - d_out)
            if a_out <= 0.0:
                continue
            d_in = sd_round_box(px, py, 29.5, 29.5, 11.5)
            t_grad = clamp01((px - py) / 64.0 + 0.5)
            border_col = mix(acc, sec, t_grad)
            a_in = clamp01(0.5 - d_in)
            r = border_col[0] * (1.0 - a_in) + mantle[0] * a_in
            g = border_col[1] * (1.0 - a_in) + mantle[1] * a_in
            b = border_col[2] * (1.0 - a_in) + mantle[2] * a_in
            p_left = clamp01(0.5 - sd_round_box(px + 8.0, py, 6.0, 13.5, 3.0))
            p_tr = clamp01(0.5 - sd_round_box(px - 8.0, py + 7.5, 6.0, 6.0, 3.0))
            p_br = clamp01(0.5 - sd_round_box(px - 8.0, py - 7.5, 6.0, 6.0, 3.0))
            for alpha, col in ((p_left, acc), (p_tr, sec), (p_br, surface1)):
                if alpha > 0.0:
                    r = r * (1.0 - alpha) + col[0] * alpha
                    g = g * (1.0 - alpha) + col[1] * alpha
                    b = b * (1.0 - alpha) + col[2] * alpha
            idx = x * 4
            row[idx] = int(r + 0.5)
            row[idx + 1] = int(g + 0.5)
            row[idx + 2] = int(b + 0.5)
            row[idx + 3] = int(a_out * 255.0 + 0.5)
        rows.append(row)
    write_png(os.path.join(out_dir, "logo.png"), w, h, rows)

def render_takkun():
    grid = [
        "..............##...................##.",
        ".............#####...............#####",
        ".............#######...........#######",
        ".............########.........########",
        ".............##########.....##########",
        "..............#######################.",
        "##............#######################.",
        "###...........#######################.",
        ".###...........#####################..",
        ".###...........#####################..",
        "..###...........###################...",
        "..####.........#####################..",
        "...###.........##EEEEE#EE#EE#EEEEE##..",
        "....###........##EEEEE#EE#EE#EEEEE##..",
        "....####........##EEEEEE###EEEEEE##...",
        ".....####.......###EEEE#####EEEE#####.",
        "......############################....",
        ".......############################...",
        ".......#########################...#..",
        ".......#######################..#.....",
        "......#######################....#....",
        "......#######################.........",
        "......########################........",
        "......##########...####...####........",
        ".....#####..####...####....####.......",
        ".....####....####...###.....###.......",
        ".....###......###...###......###......",
        ".....###......###....##.......##......",
        ".....##........##....##...............",
    ]
    cols, rows_n = len(grid[0]), len(grid)
    sc, pad = 4, 2
    w, h = cols * sc + pad * 2, rows_n * sc + pad * 2
    buf = [bytearray(w * 4) for _ in range(h)]
    def fill_rect(rx, ry, rw, rh, col):
        px_bytes = bytes((col[0], col[1], col[2], 255))
        for yy in range(ry, ry + rh):
            row_b = buf[yy]
            for xx in range(rx, rx + rw):
                i = xx * 4
                row_b[i:i + 4] = px_bytes
    for r_i, line in enumerate(grid):
        for c_i, ch in enumerate(line):
            if ch != ".":
                fill_rect(c_i * sc, r_i * sc, sc + pad * 2, sc + pad * 2, acc)
    for r_i, line in enumerate(grid):
        for c_i, ch in enumerate(line):
            if ch == "#":
                fill_rect(c_i * sc + pad, r_i * sc + pad, sc, sc, crust)
            elif ch == "E":
                fill_rect(c_i * sc + pad, r_i * sc + pad, sc, sc, text_col)
    write_png(os.path.join(out_dir, "logo.png"), w, h, buf)

def render_circle(path, size, radius, col):
    rows = []
    c = (size - 1) * 0.5
    for y in range(size):
        row = bytearray(size * 4)
        for x in range(size):
            a = clamp01(0.5 - (math.hypot(x - c, y - c) - radius))
            if a > 0.0:
                idx = x * 4
                row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = col[0], col[1], col[2], int(a * 255 + 0.5)
        rows.append(row)
    write_png(path, size, size, rows)

def render_luks_assets():
    w, h = 264, 40
    rows = []
    for y in range(h):
        row = bytearray(w * 4)
        for x in range(w):
            px = x - (w - 1) * 0.5
            py = y - (h - 1) * 0.5
            a_out = clamp01(0.5 - sd_round_box(px, py, 130.0, 18.0, 10.0))
            if a_out <= 0.0:
                continue
            a_in = clamp01(0.5 - sd_round_box(px, py, 128.4, 16.4, 8.4))
            r = acc[0] * (1.0 - a_in) + mantle[0] * a_in
            g = acc[1] * (1.0 - a_in) + mantle[1] * a_in
            b = acc[2] * (1.0 - a_in) + mantle[2] * a_in
            idx = x * 4
            row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = int(r + 0.5), int(g + 0.5), int(b + 0.5), int(a_out * 242 + 0.5)
        rows.append(row)
    write_png(os.path.join(out_dir, "luks_box.png"), w, h, rows)
    render_circle(os.path.join(out_dir, "bullet.png"), 10, 3.6, text_col)

if logo_mode == "takkun":
    render_takkun()
else:
    render_logo()
render_luks_assets()

if style == "ring":
    size = 44
    c = (size - 1) * 0.5
    rad = 15.5
    half_w = 1.65
    arc_len = math.radians(108.0)
    for f in range(36):
        head = (f / 36.0) * math.tau - math.pi * 0.5
        tail = head - arc_len
        hx, hy = math.cos(head) * rad, math.sin(head) * rad
        tx, ty = math.cos(tail) * rad, math.sin(tail) * rad
        rows = []
        for y in range(size):
            row = bytearray(size * 4)
            for x in range(size):
                px = x - c
                py = y - c
                dist = math.hypot(px, py)
                ring_a = clamp01(0.5 - (abs(dist - rad) - half_w))
                ang = math.atan2(py, px)
                delta = (head - ang) % math.tau
                arc_a = 0.0
                if delta <= arc_len:
                    arc_a = ring_a
                    t_arc = 1.0 - delta / arc_len
                else:
                    cap_h = clamp01(0.5 - (math.hypot(px - hx, py - hy) - half_w))
                    cap_t = clamp01(0.5 - (math.hypot(px - tx, py - ty) - half_w))
                    if cap_h >= cap_t and cap_h > 0.0:
                        arc_a = cap_h
                        t_arc = 1.0
                    elif cap_t > 0.0:
                        arc_a = cap_t
                        t_arc = 0.0
                    else:
                        t_arc = 0.0
                bg_a = ring_a * 0.90
                out_a = arc_a + bg_a * (1.0 - arc_a)
                if out_a <= 0.0:
                    continue
                fg_col = mix(sec, acc, t_arc)
                r = (fg_col[0] * arc_a + surface0[0] * bg_a * (1.0 - arc_a)) / out_a
                g = (fg_col[1] * arc_a + surface0[1] * bg_a * (1.0 - arc_a)) / out_a
                b = (fg_col[2] * arc_a + surface0[2] * bg_a * (1.0 - arc_a)) / out_a
                idx = x * 4
                row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = int(r + 0.5), int(g + 0.5), int(b + 0.5), int(out_a * 255 + 0.5)
            rows.append(row)
        write_png(os.path.join(out_dir, f"ring_{f:02d}.png"), size, size, rows)
elif style == "dots":
    for i, col in enumerate((acc, sec, ter)):
        render_circle(os.path.join(out_dir, f"dot_{i}.png"), 14, 4.6, col)
elif style == "bar":
    def render_pill(path, w, h, c_left, c_right):
        rows = []
        for y in range(h):
            row = bytearray(w * 4)
            for x in range(w):
                px = x - (w - 1) * 0.5
                py = y - (h - 1) * 0.5
                a = clamp01(0.5 - sd_round_box(px, py, (w - 2) * 0.5, (h - 2) * 0.5, (h - 2) * 0.5))
                if a > 0.0:
                    col = mix(c_left, c_right, x / max(1, w - 1))
                    idx = x * 4
                    row[idx], row[idx + 1], row[idx + 2], row[idx + 3] = col[0], col[1], col[2], int(a * 255 + 0.5)
            rows.append(row)
        write_png(path, w, h, rows)
    render_pill(os.path.join(out_dir, "track.png"), 208, 8, surface0, surface0)
    render_pill(os.path.join(out_dir, "fill.png"), 68, 8, acc, sec)
PY_EOF

# Resolve background mode (wallpaper -> bg.png capped at 8 MB to keep /boot initrd lean)
RESOLVED_BG="$BG"
if [ "$BG" = "wallpaper" ]; then
    src_bg="$BG_IMAGE"
    if [ -z "$src_bg" ]; then
        for cand in "$HOME/Pictures/wall.png" "$HOME/Pictures/wall.jpg" "$HOME/Pictures/wall.jpeg"; do
            if [ -f "$cand" ]; then
                src_bg="$cand"
                break
            fi
        done
    fi
    if [ -n "$src_bg" ] && convert_to_png "$src_bg" "$TMP_THEME/bg.png"; then
        bg_bytes=$(wc -c < "$TMP_THEME/bg.png")
        if [ "$bg_bytes" -gt 8388608 ]; then
            echo "Note: wallpaper PNG is > 8 MB ($((bg_bytes / 1048576)) MB); skipping to avoid bloating /boot initramfs. Falling back to Mocha gradient."
            rm -f "$TMP_THEME/bg.png"
            RESOLVED_BG="mocha"
        else
            echo "Using boot splash wallpaper: $src_bg"
        fi
    else
        echo "Note: no PNG wallpaper found (or install python3-pil/ffmpeg for JPG). Falling back to Mocha gradient."
        RESOLVED_BG="mocha"
    fi
fi

# Resolve logo mode: emblem | takkun | none | custom (~/.config/plymouth/logo.png) | /path/to/file.png
SHOW_LOGO=1
if [ "$LOGO" = "none" ]; then
    SHOW_LOGO=0
    rm -f "$TMP_THEME/logo.png"
elif [ "$LOGO" != "emblem" ] && [ "$LOGO" != "takkun" ]; then
    src_logo="$LOGO"
    if [ "$LOGO" = "custom" ]; then
        src_logo="$HOME/.config/plymouth/logo.png"
    fi
    if convert_to_png "$src_logo" "$TMP_THEME/logo.png"; then
        echo "Using custom boot splash logo: $src_logo"
    else
        echo "Note: custom logo not found or not PNG at '$src_logo'. Keeping Mocha emblem."
    fi
fi

# Resolve optional firmware ThinkPad logo (ACPI BGRT) for coordinate-accurate fade-out on boot
RESOLVED_FADE="$FADE"
BGRT_X=-1
BGRT_Y=-1
BGRT_REF_W=0
BGRT_REF_H=0

if [ "$FADE" = "bgrt" ]; then
    bgrt_dir="/sys/firmware/acpi/bgrt"
    if sudo test -f "$bgrt_dir/image" && sudo test -f "$bgrt_dir/xoffset" && sudo test -f "$bgrt_dir/yoffset"; then
        bgrt_status="$(sudo cat "$bgrt_dir/status" 2>/dev/null | tr -dc '0-9' || true)"
        bgrt_type="$(sudo cat "$bgrt_dir/type" 2>/dev/null | tr -dc '0-9' || true)"
        bgrt_status="${bgrt_status:-0}"
        bgrt_type="${bgrt_type:-0}"
        # ACPI BGRT status bit 0 = displayed (1), bits 2:1 = orientation (0 = 0 deg); type 0 = BMP
        if [ "$bgrt_status" = "1" ] && [ "$bgrt_type" = "0" ]; then
            BGRT_TMP="$(mktemp)"
            bgrt_ok=0
            if sudo cat "$bgrt_dir/image" > "$BGRT_TMP" 2>/dev/null && [ -s "$BGRT_TMP" ]; then
                if /usr/bin/python3 - "$BGRT_TMP" "$TMP_THEME/bgrt.png" <<'BGRT_PY'
import struct, sys, zlib

src, dst = sys.argv[1], sys.argv[2]
data = open(src, "rb").read()
if len(data) < 54 or data[:2] != b"BM":
    sys.exit(1)

px_offset = struct.unpack_from("<I", data, 10)[0]
dib_size = struct.unpack_from("<I", data, 14)[0]
if dib_size < 40 or 14 + dib_size > len(data):
    sys.exit(1)

w, h_raw, planes, bpp, comp = struct.unpack_from("<iiHHI", data, 18)
top_down = h_raw < 0
h = -h_raw if top_down else h_raw
if planes != 1 or w < 1 or h < 1 or w > 8192 or h > 8192:
    sys.exit(1)

stride = ((w * bpp + 31) // 32) * 4
if px_offset + stride * h > len(data):
    sys.exit(1)

def mask_shift_scale(mask):
    if mask == 0:
        return (0, 0)
    shift = (mask & -mask).bit_length() - 1
    maxv = mask >> shift
    return (shift, maxv)

rows = []
all_alpha_zero = True

if bpp == 24 and comp == 0:
    all_alpha_zero = False
    for y in range(h):
        sy = y if top_down else (h - 1 - y)
        base = px_offset + sy * stride
        row = bytearray(w * 4)
        for x in range(w):
            p = base + x * 3
            row[x * 4] = data[p + 2]
            row[x * 4 + 1] = data[p + 1]
            row[x * 4 + 2] = data[p]
            row[x * 4 + 3] = 255
        rows.append(row)
elif bpp == 32 and comp in (0, 3, 6):
    if comp in (3, 6):
        if dib_size >= 56 or (comp == 6 and 54 + 16 <= px_offset and 54 + 16 <= len(data)):
            rm, gm, bm, am = struct.unpack_from("<IIII", data, 54)
        elif dib_size >= 52 or (54 + 12 <= px_offset and 54 + 12 <= len(data)):
            rm, gm, bm = struct.unpack_from("<III", data, 54)
            am = 0
        else:
            sys.exit(1)
        rs, rmax = mask_shift_scale(rm)
        gs, gmax = mask_shift_scale(gm)
        bs, bmax = mask_shift_scale(bm)
        ash, amax = mask_shift_scale(am)
        if not (rmax and gmax and bmax):
            sys.exit(1)
    for y in range(h):
        sy = y if top_down else (h - 1 - y)
        base = px_offset + sy * stride
        row = bytearray(w * 4)
        for x in range(w):
            p = base + x * 4
            if comp == 0:
                b, g, r, a = data[p], data[p + 1], data[p + 2], data[p + 3]
            else:
                v = struct.unpack_from("<I", data, p)[0]
                r = ((v & rm) >> rs) * 255 // rmax
                g = ((v & gm) >> gs) * 255 // gmax
                b = ((v & bm) >> bs) * 255 // bmax
                a = (((v & am) >> ash) * 255 // amax) if amax else 0
            if a != 0:
                all_alpha_zero = False
            row[x * 4] = r
            row[x * 4 + 1] = g
            row[x * 4 + 2] = b
            row[x * 4 + 3] = a
        rows.append(row)
    # UEFI firmware BMPs commonly leave alpha byte 0x00 across the whole 32-bit image
    if all_alpha_zero:
        for row in rows:
            for x in range(3, len(row), 4):
                row[x] = 255
elif bpp == 8 and comp == 0:
    colors_used = struct.unpack_from("<I", data, 46)[0] or 256
    pal_off = 14 + dib_size
    if pal_off + colors_used * 4 > len(data):
        sys.exit(1)
    palette = [
        (data[pal_off + i * 4 + 2], data[pal_off + i * 4 + 1], data[pal_off + i * 4], 255)
        for i in range(colors_used)
    ]
    for y in range(h):
        sy = y if top_down else (h - 1 - y)
        base = px_offset + sy * stride
        row = bytearray(w * 4)
        for x in range(w):
            idx = data[base + x]
            r, g, b, a = palette[idx] if idx < len(palette) else (0, 0, 0, 255)
            row[x * 4] = r
            row[x * 4 + 1] = g
            row[x * 4 + 2] = b
            row[x * 4 + 3] = a
        rows.append(row)
else:
    sys.exit(2)

raw = b"".join(b"\x00" + bytes(r) for r in rows)
def chunk(tag, payload):
    return struct.pack("!I", len(payload)) + tag + payload + struct.pack("!I", zlib.crc32(tag + payload) & 0xFFFFFFFF)
ihdr = struct.pack("!IIBBBBB", w, h, 8, 6, 0, 0, 0)
with open(dst, "wb") as f:
    f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b""))
BGRT_PY
                then
                    bgrt_ok=1
                elif convert_to_png "$BGRT_TMP" "$TMP_THEME/bgrt.png"; then
                    bgrt_ok=1
                fi
            fi
            rm -f "$BGRT_TMP"
            BGRT_TMP=""

            if [ "$bgrt_ok" = "1" ] && [ -s "$TMP_THEME/bgrt.png" ]; then
                bgrt_bytes=$(wc -c < "$TMP_THEME/bgrt.png")
                if [ "$bgrt_bytes" -le 4194304 ]; then
                    rx="$(sudo cat "$bgrt_dir/xoffset" 2>/dev/null | tr -dc '0-9' || true)"
                    ry="$(sudo cat "$bgrt_dir/yoffset" 2>/dev/null | tr -dc '0-9' || true)"
                    if [ -n "$rx" ] && [ -n "$ry" ]; then
                        BGRT_X="$rx"
                        BGRT_Y="$ry"
                        for mfile in /sys/class/drm/card*-eDP-*/modes; do
                            [ -r "$mfile" ] || continue
                            first_mode="$(head -n1 "$mfile" 2>/dev/null || true)"
                            if [[ "$first_mode" =~ ^([0-9]+)x([0-9]+)$ ]]; then
                                BGRT_REF_W="${BASH_REMATCH[1]}"
                                BGRT_REF_H="${BASH_REMATCH[2]}"
                                break
                            fi
                        done
                        echo "Captured ACPI BGRT ThinkPad logo at (${BGRT_X}, ${BGRT_Y}) ref ${BGRT_REF_W}x${BGRT_REF_H}."
                    else
                        rm -f "$TMP_THEME/bgrt.png"
                        RESOLVED_FADE="black"
                    fi
                else
                    echo "Note: BGRT image > 4 MB; falling back to FADE=black."
                    rm -f "$TMP_THEME/bgrt.png"
                    RESOLVED_FADE="black"
                fi
            else
                echo "Note: could not decode ACPI BGRT BMP; falling back to FADE=black."
                rm -f "$TMP_THEME/bgrt.png"
                RESOLVED_FADE="black"
            fi
        else
            echo "Note: ACPI BGRT firmware logo inactive or rotated (status=${bgrt_status}, type=${bgrt_type}); falling back to FADE=black."
            RESOLVED_FADE="black"
        fi
    else
        echo "Note: /sys/firmware/acpi/bgrt not available; falling back to FADE=black."
        RESOLVED_FADE="black"
    fi
fi

cat > "$TMP_THEME/catppuccin-mocha.plymouth" <<'PLYMETA_EOF'
[Plymouth Theme]
Name=Catppuccin Mocha
Description=Minimal Catppuccin Mocha boot splash for ThinkPad T480 (Debian 13)
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/catppuccin-mocha
ScriptFile=/usr/share/plymouth/themes/catppuccin-mocha/catppuccin-mocha.script
PLYMETA_EOF

cat > "$TMP_THEME/catppuccin-mocha.script" <<CFG_EOF
# Catppuccin Mocha minimal boot splash (${STYLE}) — Debian 13 Plymouth script
bg_mode = "${RESOLVED_BG}";
show_logo = ${SHOW_LOGO};
logo_max_dim = 160;
fade_mode = "${RESOLVED_FADE}";
bgrt_x = ${BGRT_X};
bgrt_y = ${BGRT_Y};
bgrt_ref_w = ${BGRT_REF_W};
bgrt_ref_h = ${BGRT_REF_H};

CFG_EOF

cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYSETUP_EOF'
# Background fill (mocha gradient | crust | black | wallpaper + dark scrim)
if (bg_mode == "black") {
    Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
    Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);
} else if (bg_mode == "crust" || bg_mode == "wallpaper") {
    Window.SetBackgroundTopColor(0.067, 0.067, 0.106);
    Window.SetBackgroundBottomColor(0.067, 0.067, 0.106);
} else {
    Window.SetBackgroundTopColor(0.118, 0.118, 0.180);
    Window.SetBackgroundBottomColor(0.067, 0.067, 0.106);
}

wx = Window.GetX();
wy = Window.GetY();
sw = Window.GetWidth();
sh = Window.GetHeight();
cx = wx + sw / 2;
cy = wy + sh / 2;

if (bg_mode == "wallpaper") {
    raw_bg = Image("bg.png");
    bw = raw_bg.GetWidth();
    bh = raw_bg.GetHeight();
    if (bw > 0 && bh > 0) {
        sx = sw / bw;
        sy = sh / bh;
        sc = sx;
        if (sy > sc) sc = sy;
        nw = Math.Int(bw * sc + 0.5);
        nh = Math.Int(bh * sc + 0.5);
        bg_spr = Sprite(raw_bg.Scale(nw, nh));
        bg_spr.SetPosition(wx + (sw - nw) / 2, wy + (sh - nh) / 2, 0);
    }
    scrim_spr = Sprite(Image("scrim.png").Scale(sw, sh));
    scrim_spr.SetPosition(wx, wy, 1);
}

# Optional centered logo (emblem, takkun, or custom PNG scaled to max 160px); omit for spinner-only
spin_cy = cy;
if (show_logo == 1) {
    raw_logo = Image("logo.png");
    lw = raw_logo.GetWidth();
    lh = raw_logo.GetHeight();
    max_dim = lw;
    if (lh > max_dim) max_dim = lh;
    if (max_dim > logo_max_dim) {
        lsc = logo_max_dim / max_dim;
        lw = Math.Int(lw * lsc + 0.5);
        lh = Math.Int(lh * lsc + 0.5);
        logo_img = raw_logo.Scale(lw, lh);
    } else {
        logo_img = raw_logo;
    }
    logo_top = cy - (lh + 64) / 2;
    logo_spr = Sprite(logo_img);
    logo_spr.SetPosition(cx - lw / 2, logo_top, 10);
    spin_cy = logo_top + lh + 46;
}

# Smooth fade transition:
# - fade_mode == "bgrt" (boot only): exact-coordinate ACPI ThinkPad logo fades out cleanly to black,
#   then cross-dissolves into Catppuccin Mocha splash (never shown on shutdown/reboot).
# - fade_mode == "black": smooth fade-in from pure black.
fade_done = 1;
has_black = 0;
has_bgrt = 0;
ply_mode = Plymouth.GetMode();

if (fade_mode == "bgrt" || fade_mode == "black") {
    fade_done = 0;
    has_black = 1;
    black_spr = Sprite(Image("black.png").Scale(sw, sh));
    black_spr.SetPosition(wx, wy, 30);
    black_spr.SetOpacity(1.0);
}

if (fade_mode == "bgrt" && ply_mode == "boot" && bgrt_x >= 0 && bgrt_y >= 0) {
    raw_bgrt = Image("bgrt.png");
    if (raw_bgrt) {
        fw = raw_bgrt.GetWidth();
        fh = raw_bgrt.GetHeight();
        if (fw > 0 && fh > 0) {
            if ((bgrt_ref_w == 0 || (sw == bgrt_ref_w && sh == bgrt_ref_h)) && (bgrt_x + fw <= sw) && (bgrt_y + fh <= sh)) {
                bgrt_spr = Sprite(raw_bgrt);
                bgrt_spr.SetPosition(wx + bgrt_x, wy + bgrt_y, 31);
                bgrt_spr.SetOpacity(1.0);
                has_bgrt = 1;
            } else if (bgrt_ref_w > 0 && bgrt_ref_h > 0 && sw > 0 && sh > 0) {
                rx_sc = sw / bgrt_ref_w;
                ry_sc = sh / bgrt_ref_h;
                ratio = rx_sc / ry_sc;
                if (ratio >= 0.95 && ratio <= 1.05) {
                    sfw = Math.Int(fw * rx_sc + 0.5);
                    sfh = Math.Int(fh * ry_sc + 0.5);
                    sfx = Math.Int(bgrt_x * rx_sc + 0.5);
                    sfy = Math.Int(bgrt_y * ry_sc + 0.5);
                    if (sfw > 0 && sfh > 0 && sfx + sfw <= sw && sfy + sfh <= sh) {
                        bgrt_spr = Sprite(raw_bgrt.Scale(sfw, sfh));
                        bgrt_spr.SetPosition(wx + sfx, wy + sfy, 31);
                        bgrt_spr.SetOpacity(1.0);
                        has_bgrt = 1;
                    }
                }
            }
        }
    }
}

fun update_fade (t) {
    if (fade_done == 1) return;
    if (has_bgrt == 1) {
        if (t < 16) {
            pb = t / 16.0;
            eb = pb * pb * (3.0 - 2.0 * pb);
            bgrt_spr.SetOpacity(1.0 - eb);
        } else {
            bgrt_spr.SetOpacity(0.0);
        }
        if (t >= 12 && t < 30) {
            pk = (t - 12) / 18.0;
            ek = pk * pk * (3.0 - 2.0 * pk);
            black_spr.SetOpacity(1.0 - ek);
        } else if (t >= 30) {
            bgrt_spr.SetOpacity(0.0);
            black_spr.SetOpacity(0.0);
            fade_done = 1;
        }
    } else if (has_black == 1) {
        if (t < 18) {
            pk = t / 18.0;
            ek = pk * pk * (3.0 - 2.0 * pk);
            black_spr.SetOpacity(1.0 - ek);
        } else {
            black_spr.SetOpacity(0.0);
            fade_done = 1;
        }
    } else {
        fade_done = 1;
    }
}

PLYSETUP_EOF

case "$STYLE" in
    dots)
        cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYANIM_EOF'
dot_count = 3;
dot_spacing = 22;
dot_spr = [];
dot_base_y = [];
for (i = 0; i < dot_count; i++) {
    img = Image("dot_" + i + ".png");
    dot_spr[i] = Sprite(img);
    dx = cx + (i - 1) * dot_spacing - img.GetWidth() / 2;
    dy = spin_cy - img.GetHeight() / 2;
    dot_spr[i].SetPosition(dx, dy, 12);
    dot_base_y[i] = dy;
}

tick = 0;
fun refresh_callback () {
    update_fade(tick);
    for (i = 0; i < dot_count; i++) {
        phase = tick * 0.10 - i * 0.95;
        wave = (Math.Sin(phase) + 1.0) * 0.5;
        dot_spr[i].SetOpacity(0.28 + wave * 0.72);
        dot_spr[i].SetY(dot_base_y[i] - wave * 5.0);
    }
    tick = tick + 1;
}
Plymouth.SetRefreshFunction(refresh_callback);

PLYANIM_EOF
        ;;
    bar)
        cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYANIM_EOF'
track_img = Image("track.png");
fill_img = Image("fill.png");
track_x = cx - track_img.GetWidth() / 2;
track_y = spin_cy - track_img.GetHeight() / 2;
track_spr = Sprite(track_img);
track_spr.SetPosition(track_x, track_y, 11);

fill_spr = Sprite(fill_img);
fill_spr.SetPosition(track_x, track_y, 12);
max_offset = track_img.GetWidth() - fill_img.GetWidth();

tick = 0;
fun refresh_callback () {
    update_fade(tick);
    t = (Math.Sin(tick * 0.055) + 1.0) * 0.5;
    eased = t * t * (3.0 - 2.0 * t);
    fill_spr.SetX(track_x + eased * max_offset);
    tick = tick + 1;
}
Plymouth.SetRefreshFunction(refresh_callback);

PLYANIM_EOF
        ;;
    *)
        cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYANIM_EOF'
total_frames = 36;
frames = [];
for (i = 0; i < total_frames; i++) {
    if (i < 10)
        frames[i] = Image("ring_0" + i + ".png");
    else
        frames[i] = Image("ring_" + i + ".png");
}

ring_spr = Sprite(frames[0]);
ring_spr.SetPosition(cx - frames[0].GetWidth() / 2, spin_cy - frames[0].GetHeight() / 2, 12);

tick = 0;
fun refresh_callback () {
    update_fade(tick);
    idx = Math.Int(tick / 1.5) % total_frames;
    ring_spr.SetImage(frames[idx]);
    tick = tick + 1;
}
Plymouth.SetRefreshFunction(refresh_callback);

PLYANIM_EOF
        ;;
esac

cat >> "$TMP_THEME/catppuccin-mocha.script" <<'PLYLUKS_EOF'
# ---- LUKS full-disk encryption password prompt (bullet dots, zero font deps) ----
luks_box_img = Image("luks_box.png");
luks_bullet_img = Image("bullet.png");
luks_y = spin_cy + 42;
luks_box = Sprite(luks_box_img);
luks_box.SetPosition(cx - luks_box_img.GetWidth() / 2, luks_y, 40);
luks_box.SetOpacity(0);
bullets_spr = [];
bullet_max = 18;
for (bi = 0; bi < bullet_max; bi++) {
    bullets_spr[bi] = Sprite(luks_bullet_img);
    bullets_spr[bi].SetOpacity(0);
}

fun hide_password_dialog () {
    luks_box.SetOpacity(0);
    for (bi = 0; bi < bullet_max; bi++) {
        bullets_spr[bi].SetOpacity(0);
    }
}

fun display_normal_callback () {
    hide_password_dialog();
}

fun display_password_callback (prompt, bullets) {
    if (fade_done == 0) {
        if (has_bgrt == 1) bgrt_spr.SetOpacity(0.0);
        if (has_black == 1) black_spr.SetOpacity(0.0);
        fade_done = 1;
    }
    luks_box.SetOpacity(1);
    count = bullets;
    if (count > bullet_max) count = bullet_max;
    step = 13;
    start_x = cx - (count * step) / 2 + 2;
    by = luks_y + luks_box_img.GetHeight() / 2 - luks_bullet_img.GetHeight() / 2;
    for (bi = 0; bi < bullet_max; bi++) {
        if (bi < count) {
            bullets_spr[bi].SetPosition(start_x + bi * step, by, 45);
            bullets_spr[bi].SetOpacity(1);
        } else {
            bullets_spr[bi].SetOpacity(0);
        }
    }
}

Plymouth.SetDisplayNormalFunction(display_normal_callback);
Plymouth.SetDisplayPasswordFunction(display_password_callback);

fun quit_callback () {
    if (has_bgrt == 1) {
        bgrt_spr.SetOpacity(0.0);
    }
    if (has_black == 1) {
        black_spr.SetOpacity(0.0);
    }
}
Plymouth.SetQuitFunction(quit_callback);
PLYLUKS_EOF

sudo install -d -m 0755 -o root -g root "$BACKUP_DIR"

# 2b. Set ShowDelay=0 in /etc/plymouth/plymouthd.conf BEFORE rebuilding initramfs
# (Debian's default ShowDelay=5 leaves a ~5-second black screen before Plymouth renders)
sudo install -d -m 0755 -o root -g root /etc/plymouth
if [ -f /etc/plymouth/plymouthd.conf ] && [ ! -f "$BACKUP_DIR/plymouthd.conf.orig" ]; then
    sudo install -m 0644 -o root -g root /etc/plymouth/plymouthd.conf "$BACKUP_DIR/plymouthd.conf.orig"
fi
sudo /usr/bin/python3 - <<'PLYCONF_PY'
import os, re
p = "/etc/plymouth/plymouthd.conf"
txt = open(p, "r", encoding="utf-8").read() if os.path.exists(p) else ""
if txt and not txt.endswith("\n"):
    txt += "\n"

if not re.search(r'^[ \t]*\[Daemon\][ \t]*$', txt, re.M):
    txt = txt + ("[Daemon]\nTheme=catppuccin-mocha\nShowDelay=0\nDeviceTimeout=5\n")
else:
    def set_daemon_kv(src, key, val):
        # Match [Daemon] body up to next section header or EOF
        m_sec = re.search(r'(^[ \t]*\[Daemon\][ \t]*\n)([\s\S]*?)(?=^[ \t]*\[|\Z)', src, re.M)
        if not m_sec:
            return src
        head, body = m_sec.group(1), m_sec.group(2)
        active_pat = re.compile(rf'^[ \t]*{re.escape(key)}=.*$', re.M)
        comment_pat = re.compile(rf'^[ \t]*#[ \t]*{re.escape(key)}=.*$', re.M)
        if active_pat.search(body):
            # Update first active key and drop any duplicate active keys so nothing overrides it
            seen = [False]
            def repl(_m):
                if not seen[0]:
                    seen[0] = True
                    return f"{key}={val}"
                return ""
            body = active_pat.sub(repl, body)
            body = re.sub(r'\n{3,}', '\n\n', body)
        elif comment_pat.search(body):
            body = comment_pat.sub(f"{key}={val}", body, count=1)
        else:
            body = (body.rstrip("\n") + "\n" if body.strip("\n") else "") + f"{key}={val}\n"
        if body and not body.endswith("\n"):
            body += "\n"
        return src[:m_sec.start()] + head + body + src[m_sec.end():]

    txt = set_daemon_kv(txt, "Theme", "catppuccin-mocha")
    txt = set_daemon_kv(txt, "ShowDelay", "0")
    txt = set_daemon_kv(txt, "DeviceTimeout", "5")

with open(p, "w", encoding="utf-8") as f:
    f.write(txt)
PLYCONF_PY
sudo chmod 0644 /etc/plymouth/plymouthd.conf

sudo rm -rf "$THEME_DIR"
sudo install -d -m 0755 -o root -g root "$THEME_DIR"
sudo install -m 0644 -o root -g root "$TMP_THEME"/* "$THEME_DIR/"
sudo plymouth-set-default-theme -R catppuccin-mocha

# 3. Silent kernel args + optional hidden GRUB (1s window so Esc/Shift still works for recovery)
# Also eliminates "Loading Linux ..." / "Loading initial ramdisk ..." and slow gfxterm row-by-row repaint
if [ -f /etc/default/grub ]; then
    grub_bak="/etc/default/grub.bak-${STAMP}"
    sudo cp /etc/default/grub "$grub_bak"
    grub10_patched=0
    grub10_run_bak=""

    sudo /usr/bin/python3 - "$HIDE_GRUB" <<'GRUB_PY'
import re, sys
hide_grub = sys.argv[1] == "1"
path = sys.argv[2] if len(sys.argv) > 2 else "/etc/default/grub"
txt = open(path, "r", encoding="utf-8").read()

needed = [
    "quiet",
    "splash",
    "loglevel=3",
    "systemd.show_status=auto",
    "rd.udev.log_level=3",
    "udev.log_level=3",
    "vt.global_cursor_default=0",
]

def update_cmdline(match):
    q = match.group(1)
    tokens = match.group(2).split()
    keys_present = {t.split("=", 1)[0] for t in tokens}
    for item in needed:
        k = item.split("=", 1)[0]
        if k not in keys_present:
            tokens.append(item)
        else:
            tokens = [item if t.split("=", 1)[0] == k else t for t in tokens]
    return f"GRUB_CMDLINE_LINUX_DEFAULT={q}{' '.join(tokens)}{q}"

cmdline_pat = re.compile(r'''^GRUB_CMDLINE_LINUX_DEFAULT=(["'])(.*?)\1''', re.M)
if cmdline_pat.search(txt):
    txt = cmdline_pat.sub(update_cmdline, txt, count=1)
else:
    txt += '\nGRUB_CMDLINE_LINUX_DEFAULT="' + " ".join(needed) + '"\n'

# Remove deprecated GRUB 1.99 variable that triggers warnings in GRUB 2.12
txt = re.sub(r'^GRUB_HIDDEN_TIMEOUT_QUIET=.*\n?', '', txt, flags=re.M)

def set_kv(src, key, val):
    active_pat = re.compile(rf'^[ \t]*{re.escape(key)}=.*$', re.M)
    comment_pat = re.compile(rf'^[ \t]*#[ \t]*{re.escape(key)}=.*$', re.M)
    line = f"{key}={val}"
    if active_pat.search(src):
        # Update first active occurrence and remove later duplicate active lines (last-wins in sh)
        seen = [False]
        def repl(_m):
            if not seen[0]:
                seen[0] = True
                return line
            return ""
        out = active_pat.sub(repl, src)
        return re.sub(r'\n{3,}', '\n\n', out)
    if comment_pat.search(src):
        return comment_pat.sub(line, src, count=1)
    return src.rstrip("\n") + "\n" + line + "\n"

# Preserve UEFI GOP framebuffer mode into Linux instead of resetting video mode
txt = set_kv(txt, "GRUB_GFXPAYLOAD_LINUX", "keep")

if hide_grub:
    txt = set_kv(txt, "GRUB_TIMEOUT_STYLE", "hidden")
    txt = set_kv(txt, "GRUB_TIMEOUT", "1")
    # Skip GRUB's slow 1080p software gfxterm row-by-row framebuffer repaint
    txt = set_kv(txt, "GRUB_TERMINAL_OUTPUT", "console")
else:
    txt = re.sub(r'''^GRUB_TERMINAL_OUTPUT=["']?console["']?[ \t]*\n?''', '', txt, flags=re.M)
    if re.search(r'''^GRUB_TIMEOUT_STYLE=["']?hidden["']?[ \t]*$''', txt, re.M):
        txt = set_kv(txt, "GRUB_TIMEOUT_STYLE", "menu")
        if re.search(r'''^GRUB_TIMEOUT=["']?[01]["']?[ \t]*$''', txt, re.M):
            txt = set_kv(txt, "GRUB_TIMEOUT", "3")

with open(path, "w", encoding="utf-8") as f:
    f.write(txt)
GRUB_PY

    # Silence Debian's "Loading Linux ..." / "Loading initial ramdisk ..." lines in /etc/grub.d/10_linux
    # Backups live strictly under /var/backups/t480-bootsplash so update-grub never executes them!
    if [ -f /etc/grub.d/10_linux ]; then
        if [ "$HIDE_GRUB" = "1" ]; then
            # Refresh .orig on first run OR if apt replaced 10_linux with a newer unpatched version
            if [ ! -f "$BACKUP_DIR/10_linux.orig" ] || ! grep -q 't480-bootsplash' /etc/grub.d/10_linux; then
                sudo install -m 0644 -o root -g root /etc/grub.d/10_linux "$BACKUP_DIR/10_linux.orig"
            fi
            grub10_run_bak="$BACKUP_DIR/10_linux.bak-${STAMP}"
            sudo install -m 0644 -o root -g root /etc/grub.d/10_linux "$grub10_run_bak"
            sudo /usr/bin/python3 - <<'GRUB10_PY'
import re
p = "/etc/grub.d/10_linux"
lines = open(p, "r", encoding="utf-8").read().splitlines(keepends=True)
out = []
saw_loading_msg = 0
for line in lines:
    # Flip Debian/Ubuntu quiet_boot="0" if present
    if re.match(r'^quiet_boot=["\']?0["\']?[ \t]*$', line):
        out.append('quiet_boot="1" # t480-bootsplash\n')
        continue
    if ("Loading Linux" in line or "Loading initial ramdisk" in line) and "gettext" in line:
        saw_loading_msg = 5
        out.append(line)
        continue
    if saw_loading_msg > 0:
        saw_loading_msg -= 1
        m = re.match(r"^([ \t]*)(echo[ \t]+['\"]\$\(echo \"\$\{?message\}?\"[ \t]*\|[ \t]*grub_quote\)['\"].*\n?)$", line)
        if m:
            out.append(f"{m.group(1)}# t480-bootsplash: {m.group(2)}")
            saw_loading_msg = 0
            continue
    out.append(line)
with open(p, "w", encoding="utf-8") as f:
    f.writelines(out)
GRUB10_PY
            sudo chmod 0755 /etc/grub.d/10_linux
            if sh -n /etc/grub.d/10_linux 2>/dev/null; then
                grub10_patched=1
            else
                echo "Warning: /etc/grub.d/10_linux syntax check failed; restoring original." >&2
                sudo install -m 0755 -o root -g root "$grub10_run_bak" /etc/grub.d/10_linux
            fi
        elif [ -f "$BACKUP_DIR/10_linux.orig" ] && grep -q 't480-bootsplash' /etc/grub.d/10_linux; then
            sudo install -m 0755 -o root -g root "$BACKUP_DIR/10_linux.orig" /etc/grub.d/10_linux
        fi
    fi

    if ! sudo update-grub; then
        echo "Error: update-grub failed — rolling back GRUB changes to keep system bootable." >&2
        sudo cp "$grub_bak" /etc/default/grub
        if [ "$grub10_patched" = "1" ] && [ -n "$grub10_run_bak" ] && [ -f "$grub10_run_bak" ]; then
            sudo install -m 0755 -o root -g root "$grub10_run_bak" /etc/grub.d/10_linux
        fi
        sudo update-grub || true
        exit 1
    fi
    if [ -n "$grub10_run_bak" ]; then
        sudo rm -f "$grub10_run_bak"
    fi
fi

# 4. Deadlock-free Plymouth -> greetd handoff
# Clean up older buggy drop-in that set Conflicts=plymouth-quit.service (deadlocked plymouth-quit-wait!)
if [ -f /etc/systemd/system/greetd.service.d/plymouth.conf ]; then
    sudo rm -f /etc/systemd/system/greetd.service.d/plymouth.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/greetd.service.d 2>/dev/null || true
fi

# Ensure plymouth-quit-wait.service can NEVER hang with "no limit"
sudo install -d -m 0755 /etc/systemd/system/plymouth-quit-wait.service.d
sudo tee /etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf >/dev/null <<'WAIT_EOF'
[Service]
TimeoutStartSec=10s
WAIT_EOF
sudo chmod 0644 /etc/systemd/system/plymouth-quit-wait.service.d/timeout.conf

# Only use --retain-splash for graphical cage/gtkgreet (tuigreet needs plain text VT reset).
# Overriding plymouth-quit.service itself avoids Conflicts= deadlocks with greetd.service!
if [ -f /etc/greetd/config.toml ] && grep -qE 'cage|gtkgreet' /etc/greetd/config.toml; then
    sudo install -d -m 0755 /etc/systemd/system/plymouth-quit.service.d
    sudo tee /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf >/dev/null <<'QUIT_EOF'
[Service]
ExecStart=
ExecStart=-/usr/bin/plymouth quit --retain-splash
TimeoutStartSec=5s
QUIT_EOF
    sudo chmod 0644 /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf
else
    sudo rm -f /etc/systemd/system/plymouth-quit.service.d/retain-splash.conf
    sudo rmdir --ignore-fail-on-non-empty /etc/systemd/system/plymouth-quit.service.d 2>/dev/null || true
fi

if systemctl is-enabled plymouth-quit.service 2>/dev/null | grep -q '^masked$'; then
    echo "Warning: plymouth-quit.service is masked; unmasking so Plymouth exits cleanly at boot."
    sudo systemctl unmask plymouth-quit.service || true
fi
sudo systemctl daemon-reload

# 5. Quiet Hyprland wrapper (eliminates bash/Hyprland TTY log flash after logging in; keeps log file)
sudo tee /usr/local/bin/start-hyprland-quiet >/dev/null <<'SHQ_EOF'
#!/bin/sh
clear 2>/dev/null || true
log="/dev/null"
if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "$XDG_RUNTIME_DIR" ] && [ -w "$XDG_RUNTIME_DIR" ]; then
    log="$XDG_RUNTIME_DIR/hyprland-boot.log"
fi
exec start-hyprland >"$log" 2>&1
SHQ_EOF
sudo chmod 0755 /usr/local/bin/start-hyprland-quiet

if [ -f /etc/greetd/environments ]; then
    sudo cp /etc/greetd/environments "/etc/greetd/environments.bak-${STAMP}"
    if ! grep -qx 'start-hyprland-quiet' /etc/greetd/environments; then
        printf 'start-hyprland-quiet\n' | cat - /etc/greetd/environments | sudo tee /etc/greetd/environments.tmp >/dev/null
        sudo mv /etc/greetd/environments.tmp /etc/greetd/environments
        sudo chmod 0644 /etc/greetd/environments
    fi
fi

echo "Silent boot & Plymouth splash (${STYLE}, bg=${RESOLVED_BG}, logo=${LOGO}, fade=${RESOLVED_FADE}, ShowDelay=0) installed."
echo "plymouth-quit-wait.service timeout capped at 10s (no infinite boot hang)."
echo "Hyprland startup logs will be saved to \$XDG_RUNTIME_DIR/hyprland-boot.log."
if [ "$RESOLVED_FADE" = "bgrt" ]; then
    echo "Tip: if GRUB briefly blanks before Plymouth, switch to clean black fade with:"
    echo "  FADE=black ~/.local/bin/apply-bootsplash"
elif [ "$RESOLVED_FADE" = "black" ]; then
    echo "Tip: using clean black fade for GRUB (no double ThinkPad logo flash)."
    echo "     For true zero-blink ThinkPad logo fade, run the separate setup-zeroblink-boot.sh (systemd-boot)."
fi
echo "Tip: tap Esc or Shift right after the Lenovo logo to open the GRUB menu (1s hidden window)."
echo "To remove everything in one command: ~/.local/bin/apply-bootsplash --uninstall"
BS_EOF
chmod +x "$HOME/.local/bin/apply-bootsplash"

# ---- Firewall stack: ufw + gufw (inbound) and OpenSnitch (outbound, per-app) ----
backup "$HOME/.local/bin/apply-firewall"
cat > "$HOME/.local/bin/apply-firewall" <<'FW_EOF'
#!/usr/bin/env bash
# Installs and configures the firewall stack (Debian 13). Run as your normal user; safe to re-run.
#   ufw + gufw    inbound firewall and its GUI (with Wayland/XWayland pkexec wrapper)
#   OpenSnitch    outbound per-application firewall (daemon + Catppuccin Qt5 tray UI & popup)
#
# Optional overrides (environment):
#   OS_ACTION=deny|allow|reject             what a prompt does when you don't answer in time (default: deny)
#   OS_DURATION=always|until-restart|once   duration pre-selected in the prompt              (default: always)
#   OS_TIMEOUT=30                           seconds before the prompt applies OS_ACTION      (default: 30)
#   OS_SEED_RULES=1|0                       baseline allow rules for system services         (default: 1)
#   OS_UFW_ENABLE=1|0                       turn ufw on: deny incoming, allow outgoing       (default: 1)
#   OS_PROC_MONITOR=proc|ebpf|audit|keep    daemon process monitor backend                   (default: proc)
#                                           (Debian 13 kernel 6.12 rejects opensnitch 1.6.9 eBPF opensnitch-procs.o)
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Run without sudo (sudo is invoked only when needed)." >&2; exit 1; }

OS_ACTION="${OS_ACTION:-deny}"
OS_DURATION="${OS_DURATION:-always}"
OS_TIMEOUT="${OS_TIMEOUT:-30}"
OS_SEED_RULES="${OS_SEED_RULES:-1}"
OS_UFW_ENABLE="${OS_UFW_ENABLE:-1}"
OS_PROC_MONITOR="${OS_PROC_MONITOR:-proc}"

case "$OS_ACTION" in deny|allow|reject) ;; *) echo "Invalid OS_ACTION '$OS_ACTION' (deny|allow|reject)." >&2; exit 1 ;; esac
case "$OS_DURATION" in always|until-restart|once) ;; *) echo "Invalid OS_DURATION '$OS_DURATION' (always|until-restart|once)." >&2; exit 1 ;; esac
[[ "$OS_TIMEOUT" =~ ^[0-9]+$ ]] || { echo "OS_TIMEOUT must be a whole number of seconds." >&2; exit 1; }
case "$OS_SEED_RULES" in 0|1) ;; *) echo "Invalid OS_SEED_RULES '$OS_SEED_RULES' (0|1)." >&2; exit 1 ;; esac
case "$OS_UFW_ENABLE" in 0|1) ;; *) echo "Invalid OS_UFW_ENABLE '$OS_UFW_ENABLE' (0|1)." >&2; exit 1 ;; esac
case "$OS_PROC_MONITOR" in proc|ebpf|audit|keep) ;; *) echo "Invalid OS_PROC_MONITOR '$OS_PROC_MONITOR' (proc|ebpf|audit|keep)." >&2; exit 1 ;; esac

echo "Installing ufw, gufw and OpenSnitch..."
sudo apt-get update -qq
# qtwayland5 = native Wayland for Qt5 UI; qt5ct = Catppuccin theme; x11-xserver-utils = xhost fallback for gufw
sudo apt-get install -y ufw gufw opensnitch python3-opensnitch-ui qtwayland5 qt5ct x11-xserver-utils

# --- gufw launcher for Hyprland / Wayland ---
# gufw runs its GTK3 GUI as root via pkexec, which strips WAYLAND_DISPLAY / XDG_RUNTIME_DIR /
# DISPLAY / XAUTHORITY, so on Wayland the window fails to open. This wrapper:
#   1. Ensures a polkit authentication agent (hyprpolkitagent) is running before pkexec.
#   2. Passes Wayland socket, dark theme, WebKit2 EGL workarounds, and GSETTINGS_BACKEND=memory
#      (so root GTK3 never drops root-owned dconf files inside your $XDG_RUNTIME_DIR).
#   3. Automatically falls back to XWayland (scoped `xhost +si:localuser:root`, revoked on exit)
#      if native Wayland crashes immediately (never re-prompts on polkit cancel rc=126/127).
# Force XWayland explicitly anytime: GUFW_XHOST=1 gufw-wayland
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
cat > "$HOME/.local/bin/gufw-wayland" <<'GW_EOF'
#!/usr/bin/env bash
set -euo pipefail

notify_err() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -u normal -a "gufw-wayland" "Firewall Configuration (gufw)" "$1" 2>/dev/null || true
    fi
}

user="$(id -un)"
gufw_pkexec="$(command -v gufw-pkexec 2>/dev/null || echo /usr/bin/gufw-pkexec)"
if [ ! -x "$gufw_pkexec" ]; then
    msg="gufw-pkexec not found. Install gufw first (sudo apt install gufw)."
    echo "gufw-wayland: $msg" >&2
    notify_err "$msg"
    exit 1
fi

# Resolve runtime dir and Wayland socket if launched outside the shell environment
runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -z "${WAYLAND_DISPLAY:-}" ] && [ -d "$runtime_dir" ]; then
    for sock in "$runtime_dir"/wayland-*; do
        case "$sock" in *.lock) continue ;; esac
        if [ -S "$sock" ]; then
            WAYLAND_DISPLAY="$(basename "$sock")"
            export WAYLAND_DISPLAY
            break
        fi
    done
fi

# Make sure a polkit authentication agent is active so pkexec can show a password prompt
if ! pgrep -u "$user" -f 'polkit.*agent|hyprpolkitagent|polkit-gnome|lxpolkit|mate-polkit' >/dev/null 2>&1; then
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user start hyprpolkitagent >/dev/null 2>&1 || true
        sleep 0.3
    fi
fi

log_file="/dev/null"
if [ -d "$runtime_dir" ] && [ -w "$runtime_dir" ]; then
    log_file="$runtime_dir/gufw-wayland.log"
    : > "$log_file"
fi

run_xwayland() {
    if [ -z "${DISPLAY:-}" ]; then
        local msg="XWayland DISPLAY is not set (cannot launch gufw over X11)."
        echo "gufw-wayland: $msg" >&2
        notify_err "$msg"
        return 1
    fi
    if ! command -v xhost >/dev/null 2>&1; then
        local msg="xhost missing. Install it with: sudo apt install x11-xserver-utils"
        echo "gufw-wayland: $msg" >&2
        notify_err "$msg"
        return 1
    fi
    xhost +si:localuser:root >/dev/null
    trap 'xhost -si:localuser:root >/dev/null 2>&1 || true' EXIT
    local env_args=(
        "DISPLAY=$DISPLAY"
        "GDK_BACKEND=x11"
        "GTK_THEME=Adwaita:dark"
        "XCURSOR_THEME=Adwaita"
        "XCURSOR_SIZE=24"
        "NO_AT_BRIDGE=1"
        "GSETTINGS_BACKEND=memory"
        "WEBKIT_DISABLE_COMPOSITING_MODE=1"
        "WEBKIT_DISABLE_DMABUF_RENDERER=1"
    )
    if [ -n "${XAUTHORITY:-}" ]; then
        env_args+=("XAUTHORITY=$XAUTHORITY")
    fi
    pkexec env "${env_args[@]}" "$gufw_pkexec" "$user" 2>>"$log_file"
}

if [ "${GUFW_XHOST:-0}" = "1" ]; then
    rc=0
    run_xwayland || rc=$?
    if [ "$rc" -ne 0 ] && [ "$rc" -ne 126 ]; then
        msg="gufw (XWayland) exited with status $rc. See $log_file"
        echo "gufw-wayland: $msg" >&2
        [ -s "$log_file" ] && cat "$log_file" >&2
        notify_err "$msg"
    fi
    exit "$rc"
fi

wl_sock=""
if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    case "$WAYLAND_DISPLAY" in
        /*) wl_sock="$WAYLAND_DISPLAY" ;;
        *)  wl_sock="$runtime_dir/$WAYLAND_DISPLAY" ;;
    esac
fi

if [ -z "$wl_sock" ] || [ ! -S "$wl_sock" ]; then
    if [ -n "${DISPLAY:-}" ]; then
        rc=0
        run_xwayland || rc=$?
        if [ "$rc" -ne 0 ] && [ "$rc" -ne 126 ]; then
            msg="gufw (XWayland) exited with status $rc. See $log_file"
            echo "gufw-wayland: $msg" >&2
            [ -s "$log_file" ] && cat "$log_file" >&2
            notify_err "$msg"
        fi
        exit "$rc"
    fi
    msg="No Wayland socket or XWayland DISPLAY found."
    echo "gufw-wayland: $msg" >&2
    notify_err "$msg"
    exit 1
fi

start_ts="$(date +%s)"
rc=0
pkexec env \
    "WAYLAND_DISPLAY=$WAYLAND_DISPLAY" \
    "XDG_RUNTIME_DIR=$runtime_dir" \
    "GDK_BACKEND=wayland" \
    "GTK_THEME=Adwaita:dark" \
    "XCURSOR_THEME=Adwaita" \
    "XCURSOR_SIZE=24" \
    "NO_AT_BRIDGE=1" \
    "GSETTINGS_BACKEND=memory" \
    "WEBKIT_DISABLE_COMPOSITING_MODE=1" \
    "WEBKIT_DISABLE_DMABUF_RENDERER=1" \
    "$gufw_pkexec" "$user" 2>"$log_file" || rc=$?

elapsed=$(( $(date +%s) - start_ts ))

# 0 = clean exit, 126 = user canceled polkit prompt
if [ "$rc" -eq 0 ] || [ "$rc" -eq 126 ]; then
    exit "$rc"
fi

# 127 = polkit authorization failed / missing agent
if [ "$rc" -eq 127 ]; then
    msg="Authentication failed or no polkit agent running. Check hyprpolkitagent."
    echo "gufw-wayland: $msg" >&2
    [ -s "$log_file" ] && cat "$log_file" >&2
    notify_err "$msg"
    exit "$rc"
fi

# Crash under native Wayland (or Wayland/EGL/GTK display error even after typing password slowly)
# -> retry over XWayland if available
display_err=0
if [ -s "$log_file" ] && grep -qiE 'cannot open display|failed to open|wayland|egl_bad|gdk|gtk-error|no display' "$log_file"; then
    display_err=1
fi
if [ "${GUFW_NO_FALLBACK:-0}" != "1" ] && { [ "$elapsed" -lt 20 ] || [ "$display_err" -eq 1 ]; } \
    && [ -n "${DISPLAY:-}" ] && command -v xhost >/dev/null 2>&1; then
    echo "gufw-wayland: native Wayland exited ($rc), retrying over XWayland..." >&2
    rc=0
    run_xwayland || rc=$?
    if [ "$rc" -eq 0 ] || [ "$rc" -eq 126 ]; then
        exit "$rc"
    fi
fi

msg="gufw exited with status $rc. See $log_file"
echo "gufw-wayland: $msg" >&2
[ -s "$log_file" ] && cat "$log_file" >&2
notify_err "$msg"
exit "$rc"
GW_EOF
chmod +x "$HOME/.local/bin/gufw-wayland"

# Point the app-launcher entry (fuzzel) at the wrapper; a user-level .desktop overrides the system one.
if [ -f /usr/share/applications/gufw.desktop ]; then
    safe_exec="$(printf '%s' "$HOME/.local/bin/gufw-wayland" | sed 's/[\\|&]/\\&/g')"
    sed "s|^Exec=.*|Exec=$safe_exec|" /usr/share/applications/gufw.desktop \
        > "$HOME/.local/share/applications/gufw.desktop"
    chmod 0644 "$HOME/.local/share/applications/gufw.desktop"
    command -v update-desktop-database >/dev/null 2>&1 \
        && update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
fi

# --- ufw (gufw is just a front-end for it; asks for your password via polkit) ---
if [ "$OS_UFW_ENABLE" = 1 ]; then
    ufw_out="$(sudo ufw status 2>/dev/null || true)"
    case "$ufw_out" in
        "Status: active"*) ;;
        *)
            sudo ufw default deny incoming
            sudo ufw default allow outgoing
            sudo ufw --force enable
            ;;
    esac
    sudo systemctl enable ufw >/dev/null 2>&1 || true
fi

# --- OpenSnitch baseline rules: system plumbing only, so a missed prompt can't cut your network ---
if [ "$OS_SEED_RULES" = 1 ]; then
    sudo install -d -m 0755 /etc/opensnitchd/rules
    now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    sed "s/@NOW@/$now/g" <<'RULE_EOF' | sudo tee /etc/opensnitchd/rules/allow-system-essentials.json >/dev/null
{
  "created": "@NOW@",
  "updated": "@NOW@",
  "name": "allow-system-essentials",
  "description": "Network management, DNS, time sync and apt (installed by apply-firewall)",
  "enabled": true,
  "precedence": false,
  "nolog": false,
  "action": "allow",
  "duration": "always",
  "operator": {
    "type": "regexp",
    "operand": "process.path",
    "sensitive": false,
    "data": "^(/usr/sbin/NetworkManager|/usr/sbin/wpa_supplicant|/usr/lib/systemd/systemd-(resolved|timesyncd|networkd)|/usr/lib/apt/methods/.+|/usr/bin/apt(-get)?)$",
    "list": []
  }
}
RULE_EOF
    sudo chmod 0600 /etc/opensnitchd/rules/allow-system-essentials.json
fi

# Ensure manual launches from fuzzel also inherit the Catppuccin Mocha Qt5 palette (qt5ct)
for os_desk in opensnitch_ui.desktop opensnitch-ui.desktop; do
    if [ -f "/usr/share/applications/$os_desk" ]; then
        if grep -q 'QT_QPA_PLATFORMTHEME=' "/usr/share/applications/$os_desk"; then
            cp "/usr/share/applications/$os_desk" "$HOME/.local/share/applications/$os_desk"
        else
            sed 's|^Exec=|Exec=env QT_QPA_PLATFORMTHEME=qt5ct |' "/usr/share/applications/$os_desk" \
                > "$HOME/.local/share/applications/$os_desk"
        fi
        chmod 0644 "$HOME/.local/share/applications/$os_desk"
        command -v update-desktop-database >/dev/null 2>&1 \
            && update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
    fi
done

# Avoid Debian 13 kernel 6.12 BPF verifier rejections on precompiled opensnitch-procs.o
os_cfg="/etc/opensnitchd/default-config.json"
os_cfg_changed=0
if [ "$OS_PROC_MONITOR" != "keep" ] && [ -f "$os_cfg" ]; then
    tmp_cfg="$(mktemp)"
    trap 'rm -f "${tmp_cfg:-}"' EXIT
    rc_cfg=0
    /usr/bin/python3 - "$os_cfg" "$tmp_cfg" "$OS_PROC_MONITOR" <<'OSCFG_EOF' || rc_cfg=$?
import json, sys
src, dst, mode = sys.argv[1:4]
with open(src, encoding="utf-8") as f:
    data = json.load(f)
if data.get("ProcMonitorMethod") == mode:
    raise SystemExit(10)
data["ProcMonitorMethod"] = mode
with open(dst, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=4)
    f.write("\n")
OSCFG_EOF
    if [ "$rc_cfg" -eq 0 ]; then
        [ -f "${os_cfg}.bak" ] || sudo cp "$os_cfg" "${os_cfg}.bak"
        sudo install -m 0644 -o root -g root "$tmp_cfg" "$os_cfg"
        os_cfg_changed=1
        echo "Set OpenSnitch ProcMonitorMethod=$OS_PROC_MONITOR in $os_cfg"
    elif [ "$rc_cfg" -ne 10 ]; then
        echo "Warning: could not update ProcMonitorMethod in $os_cfg (leaving unchanged)." >&2
    fi
    rm -f "$tmp_cfg"
    trap - EXIT
fi

os_svc="opensnitch"
if ! systemctl cat opensnitch.service >/dev/null 2>&1 \
    && systemctl cat opensnitchd.service >/dev/null 2>&1; then
    os_svc="opensnitchd"
fi
if [ "$os_cfg_changed" -eq 1 ]; then
    sudo systemctl enable "$os_svc" >/dev/null 2>&1 || true
    sudo systemctl restart "$os_svc"
else
    sudo systemctl enable --now "$os_svc"
fi

# --- OpenSnitch UI defaults (~/.config/opensnitch/settings.conf, [global]) ---
# The UI rewrites this file on exit, so wait until it actually terminates before editing.
me="$(id -un)"
ui_was_running=0
if pgrep -u "$me" -f '[b]in/opensnitch-ui' >/dev/null 2>&1; then
    ui_was_running=1
    pkill -u "$me" -f '[b]in/opensnitch-ui' 2>/dev/null || true
    for _ in $(seq 1 40); do
        pgrep -u "$me" -f '[b]in/opensnitch-ui' >/dev/null 2>&1 || break
        sleep 0.1
    done
fi

/usr/bin/python3 - "$OS_ACTION" "$OS_DURATION" "$OS_TIMEOUT" <<'OSPY_EOF'
import glob, os, sys
import xml.etree.ElementTree as ET

action, duration, timeout = sys.argv[1:4]

# The settings store combo-box *indexes*, and upstream has reordered the duration list
# between releases (a "12h" entry was added). So read the order from the installed UI.
ui_files = sorted(glob.glob("/usr/lib/python3*/dist-packages/opensnitch/res/preferences.ui"))

def combo_items(widget):
    for path in ui_files:
        try:
            root = ET.parse(path).getroot()
        except (ET.ParseError, OSError):
            continue
        for w in root.iter("widget"):
            if w.get("class") == "QComboBox" and w.get("name") == widget:
                items = []
                for it in w.findall("item"):
                    s = it.find("./property[@name='text']/string")
                    items.append((s.text or "").strip().lower() if s is not None else "")
                return items
    return []

def index_of(items, *needles):
    for i, text in enumerate(items):
        if any(n in text for n in needles):
            return i
    return None

action_items = combo_items("comboUIAction")
dur_items = combo_items("comboUIDuration")

a_idx = index_of(action_items, action)
if a_idx is None:                       # long-stable order: deny, allow, reject
    a_idx = {"deny": 0, "allow": 1, "reject": 2}[action]

needles = {"always": ("always", "forever"),
           "until-restart": ("until restart", "until reboot"),
           "once": ("once",)}[duration]
d_idx = index_of(dur_items, *needles)

values = {"default_action": a_idx, "default_timeout": int(timeout)}
if d_idx is not None:
    values["default_duration"] = d_idx
else:
    print("Warning: could not read the duration list from the installed UI; set "
          "Preferences > Pop-ups > Duration yourself.", file=sys.stderr)

def set_keys(path, section, vals):
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            lines = f.read().splitlines()
    else:
        lines = []
    hdr = "[%s]" % section
    out, in_sec, found, seen = [], False, False, set()
    def flush():
        for k, v in vals.items():
            if k not in seen:
                out.append("%s=%s" % (k, v))
                seen.add(k)
    for ln in lines:
        s = ln.strip()
        if s.startswith("[") and s.endswith("]"):
            if in_sec:
                flush()
            in_sec = (s == hdr)
            found = found or in_sec
        elif in_sec and "=" in s and s[0] not in ";#":
            k = s.split("=", 1)[0].strip()
            if k in vals:
                if k in seen:
                    continue
                out.append("%s=%s" % (k, vals[k]))
                seen.add(k)
                continue
        out.append(ln)
    if in_sec:
        flush()
    if not found:
        if out and out[-1].strip():
            out.append("")
        out.append(hdr)
        flush()
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")

conf = os.path.expanduser("~/.config/opensnitch/settings.conf")
os.makedirs(os.path.dirname(conf), exist_ok=True)
set_keys(conf, "global", values)
print("OpenSnitch UI defaults written to %s: %s" % (conf, values))
OSPY_EOF

if [ "$ui_was_running" = 1 ] || { [ -n "${WAYLAND_DISPLAY:-}" ] && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; }; then
    if ! pgrep -u "$me" -f '[b]in/opensnitch-ui' >/dev/null 2>&1; then
        setsid env QT_QPA_PLATFORMTHEME=qt5ct opensnitch-ui >/dev/null 2>&1 </dev/null &
    fi
fi

ufw_summary="$(sudo ufw status 2>/dev/null || true)"
os_state="$(systemctl is-active "$os_svc" 2>/dev/null || echo inactive)"
echo
echo "ufw:        ${ufw_summary%%$'\n'*}"
echo "opensnitch: $os_state ($os_svc)"
echo "Open the firewall GUI with: gufw-wayland (or fuzzel > Firewall Configuration). OpenSnitch lives in the waybar tray."
echo "Prompt answers are saved as rules in /etc/opensnitchd/rules/ (edit them from the OpenSnitch window > Rules tab)."
FW_EOF
chmod +x "$HOME/.local/bin/apply-firewall"


if [ -t 0 ]; then
    if ! command -v gtkgreet >/dev/null 2>&1 || ! command -v cage >/dev/null 2>&1 \
        || [ ! -f /etc/greetd/gtkgreet.css ] || [ ! -x /etc/greetd/launch-greeter ] \
        || [ ! -x /etc/greetd/launch-cage ] \
        || ! cmp -s "$C/greetd/environments" /etc/greetd/environments \
        || ! cmp -s "$C/greetd/launch-greeter" /etc/greetd/launch-greeter \
        || ! cmp -s "$C/greetd/launch-cage" /etc/greetd/launch-cage \
        || ! cmp -s "$C/greetd/config.toml" /etc/greetd/config.toml \
        || ! cmp -s "$C/greetd/gtkgreet.css" /etc/greetd/gtkgreet.css; then
        printf "Install/update Catppuccin Mocha boot login screen (cage + gtkgreet) into /etc/greetd? [Y/n] "
        read -r ans || true
        case "${ans:-Y}" in
            [Yy]*|"") "$HOME/.local/bin/apply-greeter" || echo "Skipped /etc/greetd setup; run ~/.local/bin/apply-greeter anytime." ;;
            *) echo "Skipped /etc/greetd setup; run ~/.local/bin/apply-greeter anytime." ;;
        esac
    fi
else
    echo "Run ~/.local/bin/apply-greeter to install the Catppuccin Mocha boot login screen into /etc/greetd."
fi

if [ -t 0 ]; then
    if command -v ufw >/dev/null 2>&1 && command -v gufw >/dev/null 2>&1 \
        && command -v opensnitch-ui >/dev/null 2>&1 && [ -x "$HOME/.local/bin/gufw-wayland" ]; then
        printf "Re-apply/update firewall stack (gufw + OpenSnitch with compact floating prompts)? [y/N] "
        read -r fw_ans || true
        case "${fw_ans:-N}" in
            [Yy]*) "$HOME/.local/bin/apply-firewall" || echo "Firewall setup did not finish; run ~/.local/bin/apply-firewall anytime." ;;
            *) echo "Kept existing firewall setup; run ~/.local/bin/apply-firewall anytime to update." ;;
        esac
    else
        printf "Install firewall stack (gufw + OpenSnitch with compact floating prompts)? [Y/n] "
        read -r fw_ans || true
        case "${fw_ans:-Y}" in
            [Yy]*|"") "$HOME/.local/bin/apply-firewall" || echo "Firewall setup did not finish; run ~/.local/bin/apply-firewall anytime." ;;
            *) echo "Skipped firewall setup; run ~/.local/bin/apply-firewall anytime." ;;
        esac
    fi
else
    echo "Run ~/.local/bin/apply-firewall to install gufw + OpenSnitch."
fi

if [ -t 0 ]; then
    printf "Install optional silent boot & Catppuccin Mocha Plymouth splash (%s)? (edits GRUB/initramfs) [y/N] " "ring"
    read -r bs_ans || true
    case "${bs_ans:-N}" in
        [Yy]*) "$HOME/.local/bin/apply-bootsplash" || echo "Skipped boot splash setup; run ~/.local/bin/apply-bootsplash anytime." ;;
        *) echo "Skipped boot splash setup; run ~/.local/bin/apply-bootsplash anytime (STYLE=ring|dots|bar FADE=black|bgrt|0)." ;;
    esac
else
    echo "Optional: run ~/.local/bin/apply-bootsplash for silent boot + Catppuccin Mocha Plymouth splash."
fi

echo "Done. Now reboot: sudo reboot"
