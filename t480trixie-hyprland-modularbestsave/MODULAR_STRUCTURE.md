# Modular Repository Layout

This folder splits the ThinkPad T480 Hyprland setup into standalone config files, helper scripts, and section installers so you can edit individual files cleanly in GitHub or locally.

## Directory Tree

```text
install.sh                   # Entry point (fetches from GitHub or uses local clone)
lib/
  common.sh                  # Shared fetch, backup, install, and prompt helpers
modules/
  01-hyprland.sh             # Hyprland config, idle, lock screen, Alt+Tab shim
  02-greeter.sh              # greetd + cage + gtkgreet login screen configs
  03-waybar.sh               # Waybar rounded/flush style, border toggle, tray popup
  04-desktop-apps.sh         # Fuzzel fallback, Mako notifications, and Kitty configs
  05-scripts.sh              # Unified sysmenu daemon, systemd watchdog, helper scripts
  06-theming.sh              # GTK 3/4, Qt6 (qt6ct), and Qt5 (qt5ct) palette
  07-system.sh               # Package check, optional HyprMod, Plymouth, firewall
config/
  hypr/                      # hyprland.lua, hypridle.conf, hyprlock.conf
  greetd/                    # config.toml, environments, gtkgreet.css, launch-*
  waybar/
    rounded/                 # config.jsonc, style.css, tray-popup.jsonc
    flush/                   # config.jsonc, style.css, tray-popup.jsonc
    tray-popup.css           # Shared tray drawer stylesheet
  systemd/user/              # sysmenu.service (auto-restart watchdog unit)
  fuzzel/                    # fuzzel.ini (emergency fallback styling)
  mako/                      # config (supervised notification & OSD daemon)
  kitty/                     # kitty.conf
  gtk/                       # settings.ini (copied to gtk-3.0 and gtk-4.0)
  qt6ct/                     # qt6ct.conf + colors/catppuccin-mocha.conf
  qt5ct/                     # qt5ct.conf + colors/catppuccin-mocha.conf
bin/                         # sysmenu, sysmenu-daemon, shims & helpers (~/.local/bin/)
```

## Unified System Menus (`sysmenu`)

All interactive desktop menus (`power`, `tray` click catcher, `launcher`, `keybinds`, `alttab`, `screenshot`) stay preloaded in a single 0%-idle-CPU GTK4 daemon (`sysmenu-daemon`), completely separate from your open Hyprland windows. Notifications (`mako`) and Waybar's tray popup are managed alongside it:

```bash
sysmenu status        # Check PID, memory, supervisor, and FIFO ping responsiveness
sysmenu restart       # Safely reset sysmenu-daemon, mako, and tray popup
sysmenu restart-ui    # Restart only sysmenu-daemon
sysmenu reload-apps   # Re-scan .desktop entries immediately
sysmenu logs          # View systemd journal and daemon log
```

You can also press `Super + Ctrl + Shift + M` anytime in Hyprland to run `sysmenu restart --notify`.

## Push to GitHub

Unzip this bundle into the root of your `CoolLazerz9986/t480trixie-hyprland` checkout, then commit and push:

```bash
unzip -o t480trixie-hyprland-modular.zip -d ~/t480trixie-hyprland
cd ~/t480trixie-hyprland
git add install.sh lib modules config bin MODULAR_STRUCTURE.md
git commit -m "Split Hyprland rice into modular files with GitHub installer"
git push
```

## Usage

Run directly from GitHub without cloning:

```bash
curl -fsSL https://raw.githubusercontent.com/CoolLazerz9986/t480trixie-hyprland/main/install.sh | bash
```

Or download and run interactively (prompts for Waybar style, outer border, greeter, firewall, and Plymouth splash):

```bash
curl -fsSLO https://raw.githubusercontent.com/CoolLazerz9986/t480trixie-hyprland/main/install.sh
bash install.sh
```

Update just one section after editing a file on GitHub:

```bash
bash install.sh --only waybar
bash install.sh --only hyprland,waybar
bash install.sh --list
```

Override repository or branch:

```bash
bash install.sh --repo CoolLazerz9986/t480trixie-hyprland --branch main --remote
```

When run inside a local `git clone` containing `lib/`, `config/`, and `bin/`, `install.sh` automatically copies local files so you can test edits offline before pushing. Pass `--remote` (or `RICE_REMOTE=1`) to force fetching from GitHub instead.
