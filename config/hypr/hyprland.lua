-- ~/.config/hypr/hyprland.lua  (Catppuccin Mocha, ThinkPad T480)
local mod      = "SUPER"
local terminal = "kitty"
local menu     = "sh -c '$HOME/.local/bin/sysmenu open launcher'"
local files    = "thunar"
local browser  = "firefox-esr"

-- Screen: use scale 1.5 on the WQHD panel
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.25 })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent")
    hl.exec_cmd("waybar")
    hl.exec_cmd("sh -c 'mkdir -p \"${XDG_RUNTIME_DIR:-/tmp/sysmenu-$(id -u)}\"; printf \"0\\n\" > \"${XDG_RUNTIME_DIR:-/tmp/sysmenu-$(id -u)}/waybar-tray-open\"; exec \"$HOME/.local/bin/sysmenu\" start'")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --tray")
    hl.exec_cmd("sh -c '$HOME/.local/bin/apply-theme'")
    hl.exec_cmd("sh -c '$HOME/.local/bin/battery-notify'")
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
        blur = { enabled = true, size = 7, passes = 3 },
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

hl.layer_rule({ match = { namespace = "sysmenu-power" }, no_anim = true, blur = true, ignore_alpha = 0.45 })
hl.layer_rule({ match = { namespace = "sysmenu-launcher" }, no_anim = true, blur = true, ignore_alpha = 0.45 })
hl.layer_rule({ match = { namespace = "sysmenu-keybinds" }, no_anim = true, blur = true, ignore_alpha = 0.45 })
hl.layer_rule({ match = { namespace = "sysmenu-screenshot" }, no_anim = true, blur = true, ignore_alpha = 0.45 })
hl.layer_rule({ match = { namespace = "sysmenu-alttab" }, no_anim = true, blur = true, ignore_alpha = 0.45 })
hl.layer_rule({ match = { namespace = "sysmenu-clipboard" }, no_anim = true, blur = true, ignore_alpha = 0.45 })
hl.layer_rule({ match = { namespace = "sysmenu-tray-backdrop" }, no_anim = true })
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
hl.bind(mod .. " + CTRL + SHIFT + M", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/sysmenu restart --notify'"))
hl.bind(mod .. " + SHIFT + Escape", hl.dsp.exec_cmd("systemctl suspend"))
hl.bind(mod .. " + CTRL + SHIFT + Escape", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/rec-toggle'"))
hl.bind(mod .. " + CTRL + R", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/rec-toggle full'"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("sh -c '$HOME/.local/bin/clipboard'"))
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

-- Cycle windows on current workspace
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
