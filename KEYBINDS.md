# Hyprland Keybinds Cheatsheet

Complete reference for the Catppuccin Mocha Hyprland Lua config (`Super` is the **Windows** key). Also viewable live on desktop anytime with `Super + /` or in a terminal with `keybinds --print`.

## Apps & General

| Shortcut | Action |
| --- | --- |
| `Super + Return` | Open terminal (`kitty`) |
| `Super + D` | App launcher (`sysmenu` GTK4 overlay) |
| `Super + B` | Browser (`firefox-esr`) |
| `Super + E` | File manager (`thunar`) |
| `Super + Q` | Close active window |
| `Super + V` | Clipboard history (`sysmenu` GTK4 overlay + `cliphist`) |
| `Super + N` / `Super + Shift + N` | Dismiss / restore notification (`mako`) |
| `Super + /` (or `?` / `F1`) | Open searchable keybind cheatsheet (`sysmenu`) |

## Screenshots, Recording & Media

| Shortcut | Action |
| --- | --- |
| `Super + S` | Screenshot menu (`f` full, `c` copy, `r` region, `s` region-copy, `w` window, `3`/`5` timer) |
| `Print` (or `Super + Ctrl + S`) | Full screenshot -> save to `~/Pictures/Screenshots` + copy |
| `Super + Print` | Full screenshot -> copy only |
| `Super + Shift + S` | Region screenshot -> copy only |
| `Super + Alt + S` | Region screenshot -> save + copy |
| `Super + Shift + R` | Start / stop region recording (`~/Videos`) |
| `Super + Ctrl + R` | Start / stop full recording (`~/Videos`) |
| `Volume / Mute / Mic` | Audio controls with `mako` OSD popup |
| `Brightness Up / Down` | Backlight control with `mako` OSD popup |
| `Play / Next / Previous` | Media transport (`playerctl`) |

## Window Focus, Movement & Layout

| Shortcut | Action |
| --- | --- |
| `Super + H / J / K / L` | Move focus left / down / up / right |
| `Super + Shift + H / J / K / L` | Move active window |
| `Super + Ctrl + H / J / K / L` | Resize window (40px steps, repeating) |
| `Super + Left / Right drag` | Move / resize floating window |
| `Super + F` | Fullscreen (hides Waybar) |
| `Super + M` | Maximize (keeps Waybar and gaps) |
| `Super + Shift + Space` | Toggle floating / tiling |
| `Super + C` | Center floating window |
| `Super + P` | Toggle pseudotile |
| `Super + Y` | Pin floating window (all workspaces) |
| `Super + T` | Toggle split direction |
| `Super + G` / `Super + Shift + G` | Toggle tab group / next tab |

## Workspaces & Window Switching

| Shortcut | Action |
| --- | --- |
| `Super + 1..0` | Switch to workspace `1–10` |
| `Super + Shift + 1..0` | Send active window to workspace `1–10` |
| `Super + Tab` | Switch to previous workspace |
| `Super + [` / `Super + ]` | Previous / next workspace |
| `Super + Scroll` | Previous / next workspace |
| `3-finger horizontal swipe` | Switch workspace (touchpad) |
| `Alt + Tab` (`+ Shift` / `Esc`) | MRU window switcher (`sysmenu-alttab`, hold `Alt`) |
| `Super + W` | Cycle windows on current workspace |
| `Super + -` / `Super + Shift + -` | Toggle scratchpad / send window to scratchpad |

## Power, System & Firewall

| Shortcut | Action |
| --- | --- |
| `Super + X` | Power dock (`l` Lock, `s` Suspend, `e` Exit, `r` Reboot, `p` Off) |
| `Super + Escape` | Lock screen immediately (`hyprlock`) |
| `Super + Shift + Escape` | Suspend immediately |
| `Super + Ctrl + Shift + Escape` | Shut down immediately (no confirm) |
| `Super + Shift + E` | Log out immediately |
| `Super + Ctrl + Shift + M` | Reset system menus (`sysmenu restart --notify`) |
| `Terminal: sysmenu status` | Check daemon, `mako`, and tray popup health |
| `Launcher > Firewall Config` | Open `gufw` via Wayland wrapper |
| `Waybar tray > OpenSnitch` | Outbound per-app firewall & rules |
