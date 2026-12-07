# ThinkPad T480 — Debian 13 (Trixie) & Hyprland

A clean, reproducible setup guide and automated rice script for running **Debian 13 "trixie"** with **Hyprland 0.55** (via official `trixie-backports`) on a **Lenovo ThinkPad T480**, themed with **Catppuccin Mocha**.

Theres two scripts currently and one of them is the full experience (`rice-setup-custom(4).sh`) whilst the other one is a more minimal version (`rice-setup.sh`).

---

## Previews

![Clean desktop with Catppuccin Mocha Waybar on ThinkPad T480](/assets/aistudio/2026-12-07_15-25-05_d926a394.png)
*Clean desktop on ThinkPad T480 (1920×1080 at `1.25` scaling) with floating Waybar, system tray (`udiskie`, Wi-Fi, Bluetooth, OpenSnitch), and dual batteries (`B0`/`B1`).*

| App Launcher (`Super + D`) | Dwindle Tiling & Blur |
| :---: | :---: |
| ![Fuzzel app launcher themed in Catppuccin Mocha with Papirus-Dark icons](/assets/aistudio/2026-12-07_15-25-18_ecd81969.png) | ![Three-pane dwindle tiling layout with blurred kitty terminals and Firefox ESR](/assets/aistudio/2026-12-07_15-26-24_e6bcf300.png) |
| *`fuzzel` with `Papirus-Dark` icons, `gufw`, OpenSnitch, and HyprMod* | *Blurred `kitty` terminals, mauve-to-blue gradient border, and Firefox ESR* |

| Compact Switcher (`Alt + Tab`) | HyprMod & Multi-Workspace (`Alt + Tab`) |
| :---: | :---: |
| ![Compact GTK4 Alt+Tab window switcher over side-by-side split kitty terminals](/assets/aistudio/2026-12-07_15-25-56_9c0cf620.png) | ![HyprMod live settings GUI tiled with Firefox ESR, kitty, and multi-workspace Alt+Tab overlay](/assets/aistudio/2026-12-07_15-31-46_9a5ada6b.png) |
| *Centered GTK4 (`gtk4-layer-shell`) MRU overlay over split `kitty` panes* | *Live `HyprMod` GUI tiled with Firefox & `kitty`, switching across workspaces* |

---

## Features

- **Minimal Debian 13 Base:** Installed from the Debian 13.8 `amd64` netinst ISO using standard unencrypted partitioning (all files in one partition, no bloat).
- **Official Packages Only:** Hyprland `0.55.x` and companion portals installed cleanly from `trixie-backports`—no compiling or third-party PPAs.
- **Modern Lua Config:** Uses Hyprland 0.55's native `hyprland.lua` configuration format.
- **ThinkPad T480 Tuned:**
  - Intel microcode, Wi-Fi (`iwlwifi`), graphics, and SOF audio firmware.
  - Dual-battery (`BAT0` & `BAT1`) charge thresholds (`75%`–`80%`) via `tlp` + `thermald`.
  - Dual-battery indicator in Waybar + low-battery warning script (`15%` and `5%`).
  - Backported `fwupd` for safe BIOS and Thunderbolt firmware updates.
- **Catppuccin Mocha Rice (`rice-setup.sh`):**
  - **Login:** `greetd` + `tuigreet`
  - **Bar & Launcher:** `waybar` + `fuzzel`
  - **Notifications & Terminal:** `mako` + `kitty`
  - **Lock, Idle & Wallpaper:** `hyprlock`, `hypridle`, `swaybg`
  - **Utilities:** `thunar`, `udiskie`, `imv`, `grim`/`slurp`, `wf-recorder`, `cliphist`, `qt6ct`
  - Automatic `.bak-<timestamp>` backups before overwriting any existing config.

---

## Repository Contents

| File | Description |
| --- | --- |
| `rice-setup.sh` | Configures `~/.config/{hypr,waybar,fuzzel,mako,kitty}` and helper scripts (`~/.local/bin/*`) |
| `Debian_13_and_Hyprland_on_ThinkPad_T480.md` | Full step-by-step installation, BIOS, firmware, package, and troubleshooting guide |

---

## Quick Start

1. Follow sections **1–4** of the [installation guide](./Debian_13_and_Hyprland_on_ThinkPad_T480.md) to install Debian 13, configure T480 firmware/power, and install Hyprland + `greetd`.
2. Copy `rice-setup.sh` onto your T480 and run it **without `sudo`**:

   ```bash
   bash ~/rice-setup.sh
   sudo reboot
   ```

   *(Optional)* To also install [HyprMod](https://github.com/BlueManCZ/hyprmod), run:

   ```bash
   INSTALL_HYPRMOD=1 bash ~/rice-setup.sh
   ```

3. *(Optional)* Save a wallpaper to `~/Pictures/wall.jpg` and adjust `scale` in `~/.config/hypr/hyprland.lua` (`1` default, `1.25` for 1080p, `1.5` for WQHD).

---

## Keybinds (`Super` = Windows key)

| Shortcut | Action |
| --- | --- |
| `Super + Return` | Open terminal (`kitty`) |
| `Super + D` | App launcher (`fuzzel`) |
| `Super + B` / `Super + E` | Browser (`firefox-esr`) / Files (`thunar`) |
| `Super + Q` | Close active window |
| `Super + H / J / K / L` | Move focus (`+ Shift` to move window, `+ Ctrl` to resize) |
| `Super + 1…0` | Switch workspace (`+ Shift` to move window) |
| `Alt + Tab` | MRU window switcher across workspaces |
| `Super + Shift + Tab` | Searchable window menu |
| `Super + F` / `Super + M` | Fullscreen / Maximize |
| `Super + V` | Clipboard history |
| `Print` / `Super + Shift + S` | Save full screenshot / Copy region screenshot |
| `Super + Shift + R` / `Super + Ctrl + R` | Record region / Record full screen |
| `Super + X` | Power menu (Lock, Suspend, Log out, Reboot, Shut down) |
| `Super + Escape` | Lock screen immediately |

See the full guide for every binding, external monitor setup, freezing backports with `apt-mark hold`, and troubleshooting.
