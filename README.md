# ThinkPad T480 - Debian 13 (Trixie) & Hyprland

A clean, reproducible setup guide and automated rice script (`rice-setup-custom.sh`) for running **Debian 13 "trixie"** with **Hyprland 0.55** (via official `trixie-backports`) on a **Lenovo ThinkPad T480**, themed with **Catppuccin Mocha**.

---

## Previews

![Clean desktop with Catppuccin Mocha Waybar on ThinkPad T480](screenshots/2026-12-07_15-25-05.png)
*Clean desktop on ThinkPad T480 (1920×1080 at `1.25` scaling) with floating Waybar, system tray (`udiskie`, Wi-Fi, Bluetooth, OpenSnitch), and dual batteries (`B0`/`B1`).*

| App Launcher (`Super + D`) | Dwindle Tiling & Blur |
| :---: | :---: |
| ![Fuzzel app launcher themed in Catppuccin Mocha with Papirus-Dark icons](screenshots/2026-12-07_15-25-18.png) | ![Three-pane dwindle tiling layout with blurred kitty terminals and Firefox ESR](screenshots/2026-12-07_15-26-24.png) |
| *`fuzzel` with `Papirus-Dark` icons, `gufw`, OpenSnitch, and HyprMod* | *Blurred `kitty` terminals, mauve-to-blue gradient border, and Firefox ESR* |

| Compact Switcher (`Alt + Tab`) | HyprMod & Multi-Workspace (`Alt + Tab`) |
| :---: | :---: |
| ![Compact GTK4 Alt+Tab window switcher over side-by-side split kitty terminals](screenshots/2026-12-07_15-25-56.png) | ![HyprMod live settings GUI tiled with Firefox ESR, kitty, and multi-workspace Alt+Tab overlay](screenshots/2026-12-07_15-31-46.png) |
| *Centered GTK4 (`gtk4-layer-shell`) MRU overlay over split `kitty` panes* | *Live `HyprMod` GUI tiled with Firefox & `kitty`, switching across workspaces* |

---

## Features

- **Minimal Debian 13 Base:** Installed from the Debian 13.8 `amd64` netinst ISO using standard unencrypted partitioning (all files in one partition, no bloat).
- **Official Packages Only:** Hyprland `0.55.x` and companion portals installed cleanly from `trixie-backports`, with no compiling or third-party PPAs.
- **Modern Lua Config:** Uses Hyprland 0.55's native `hyprland.lua` configuration format.
- **ThinkPad T480 Tuned:**
  - Intel microcode, Wi-Fi (`iwlwifi`), graphics, and SOF audio firmware.
  - Dual-battery (`BAT0` & `BAT1`) charge thresholds (`75%`–`80%`) via `tlp` + `thermald`.
  - Dual-battery indicator in Waybar + low-battery warning script (`15%` and `5%`).
  - Backported `fwupd` for safe BIOS and Thunderbolt firmware updates.
- **Catppuccin Mocha Rice (`rice-setup-custom.sh`):**
  - **Login & Boot:** `greetd` + Mocha Card graphical `gtkgreet` (with optional Plymouth silent boot splash)
  - **Bar & Launcher:** `waybar` + `fuzzel` (plus instant searchable keybind finder & screenshot menu)
  - **Instant Overlays:** 0%-idle-CPU GTK4 (`gtk4-layer-shell`) `Alt + Tab` window switcher and `Super + X` power menu daemons
  - **Notifications & Terminal:** `mako` + translucent blurred `kitty`
  - **Lock, Idle & Wallpaper:** blurred-screenshot `hyprlock`, `hypridle`, `swaybg`
  - **Security (optional prompt):** `ufw` + Wayland-ready `gufw` and `OpenSnitch` application firewall (configured with `proc` monitor for Debian 13's kernel and floating top-right popups)
  - **Utilities & Theming:** `thunar`, `udiskie`, `imv`, `grim`/`slurp`, `wf-recorder`, `cliphist`, `qt5ct`/`qt6ct`, `Papirus-Dark` icons
  - Automatic `.bak-<timestamp>` backups before overwriting any existing config.
  - Please note that on some menus i wasnt able to provide a screenshot due to insufficient hardware/software and im too lazy to mess with VMs, maybe ill add it later once my system is entirely configured to my liking and me not entirely focused on developing this rice project

---

## Repository Contents

| File | Description |
| --- | --- |
| `rice-setup-custom.sh` | Configures `~/.config/{hypr,waybar,fuzzel,mako,kitty,qt5ct,qt6ct}`, graphical `gtkgreet`, helper scripts (`~/.local/bin/*`), and optional boot/firewall setup |
| `Debian_13_and_Hyprland_on_ThinkPad_T480.md` | Full step-by-step installation, BIOS, firmware, package, and troubleshooting guide |
| `KEYBINDS.md` | Complete Hyprland keybinds cheatsheet |

---

## Quick Start

1. Follow sections **1–4** of the [installation guide](./Debian_13_and_Hyprland_on_ThinkPad_T480.md) to install Debian 13, configure T480 firmware/power, and install Hyprland + `greetd`.
2. Copy `rice-setup-custom.sh` onto your T480 and run it **without `sudo`**:

   ```bash
   bash ~/rice-setup-custom.sh
   sudo reboot
   ```

   *(Optional)* To also install [HyprMod](https://github.com/BlueManCZ/hyprmod), run:

   ```bash
   INSTALL_HYPRMOD=1 bash ~/rice-setup-custom.sh
   ```

3. *(Optional)* Save a wallpaper to `~/Pictures/wall.png` or `~/Pictures/wall.jpg` and adjust `scale` in `~/.config/hypr/hyprland.lua` (`1.25` default for 1080p, `1` unscaled, `1.5` for WQHD).

---

## Keybinds (`Super` = Windows key)

| Shortcut | Action |
| --- | --- |
| `Super + Return` | Open terminal (`kitty`) |
| `Super + D` | App launcher (`fuzzel`) |
| `Super + /` / `Super + F1` | Searchable keybind finder |
| `Super + B` / `Super + E` | Browser (`firefox-esr`) / Files (`thunar`) |
| `Super + Q` | Close active window |
| `Super + H / J / K / L` | Move focus (`+ Shift` to move window, `+ Ctrl` to resize) |
| `Super + 1…0` | Switch workspace (`+ Shift` to move window) |
| `Alt + Tab` | MRU window switcher across workspaces |
| `Super + Shift + Tab` | Searchable window menu |
| `Super + F` / `Super + M` | Fullscreen / Maximize |
| `Super + V` | Clipboard history |
| `Super + S` | Screenshot menu (full, region, active window, 3s / 5s delay) |
| `Print` / `Super + Shift + S` | Save & copy full screenshot / Copy region screenshot |
| `Super + Shift + R` / `Super + Ctrl + R` | Record region / Record full screen |
| `Super + X` | Power menu (Lock, Suspend, Log out, Reboot, Shut down) |
| `Super + Escape` | Lock screen immediately |

See [KEYBINDS.md](./KEYBINDS.md) and the [full guide](./Debian_13_and_Hyprland_on_ThinkPad_T480.md) for every binding, external monitor setup, freezing backports with `apt-mark hold`, and troubleshooting.
