# Debian 13 and Hyprland on ThinkPad T480

Dec 4, 2026 · marvelusional

This guide installs Debian 13 "trixie" over Windows, then Hyprland 0.55 from the official backports. Do these steps while Windows still works.

Also save `rice-setup-custom.sh` from this repository to a second USB stick or your phone now. You'll need it in section 5.

## Previews

Real screenshots captured on a ThinkPad T480 (1920×1080 at `1.25` scaling) running Debian 13 "trixie", Hyprland 0.55.2, and the Catppuccin Mocha rice.

### Clean desktop & Waybar

![Clean desktop with Catppuccin Mocha Waybar on ThinkPad T480](screenshots/2026-12-07_15-25-05.png)

*Empty workspace showing the floating Waybar with workspace indicator, centered clock, system tray (`udiskie`, NetworkManager, Bluetooth, OpenSnitch), volume, brightness, Wi-Fi, CPU, RAM, and dual ThinkPad batteries (`B0` and `B1`).*

### App launcher (`fuzzel`, `Super + D`)

![Fuzzel app launcher themed in Catppuccin Mocha with Papirus-Dark icons](screenshots/2026-12-07_15-25-18.png)

*Centered `fuzzel` launcher with `Papirus-Dark` icons listing Firefox ESR, LocalSend, Thunar, Firewall Configuration (`gufw`), OpenSnitch, `btop++`, HyprMod, and synced AppImages.*

### Dwindle tiling & blurred terminals

![Three-pane dwindle tiling layout with blurred kitty terminals and Firefox ESR](screenshots/2026-12-07_15-26-24.png)

*Three-pane dwindle layout featuring translucent blurred `kitty` terminals, the active mauve-to-blue 45° gradient border, rounded corners, and Firefox ESR.*

### Compact window switcher (`Alt + Tab`)

![Compact GTK4 Alt+Tab window switcher over side-by-side split kitty terminals](screenshots/2026-12-07_15-25-56.png)

*Side-by-side blurred `kitty` terminals with the centered GTK4 (`gtk4-layer-shell`) MRU window switcher overlay.*

### HyprMod GUI & multi-workspace switcher

![HyprMod live settings GUI tiled with Firefox ESR, kitty, and multi-workspace Alt+Tab overlay](screenshots/2026-12-07_15-31-46.png)

*Optional `HyprMod` settings app tiled alongside Firefox ESR and `kitty`, with `Alt + Tab` spanning windows across workspaces `[2]` and `[1]`.*

## 1. Before you wipe Windows

### Make the installer USB

1. Download the amd64 netinst ISO from debian.org/distrib. The current point release is 13.8.
2. Check the download in PowerShell and compare with the SHA512SUMS file next to the ISO:

```
certutil -hashfile debian-13.8.0-amd64-netinst.iso SHA512
```

3. Write it with Rufus (choose DD image mode when asked) or balenaEtcher.

## 2. BIOS settings and installation

Press F1 at the Lenovo logo for BIOS setup, and F12 for the boot menu.

- Copy your files to an external drive or cloud, including browser bookmarks, passwords, SSH keys and license keys
- If BitLocker or device encryption is on, save the recovery key
- Run Lenovo Vantage or System Update and install all BIOS and Thunderbolt firmware updates, on AC power
- Note your hardware in Device Manager: screen resolution, and whether you have an NVIDIA MX150
- Get a USB stick of 2 GB or more (it will be erased)

| BIOS setting | Value |
| --- | --- |
| Startup > UEFI/Legacy Boot | UEFI Only |
| Security > Secure Boot | Can stay on; Debian supports it. Turn off only if the USB won't boot |
| Config > Thunderbolt BIOS Assist Mode, if listed | Leave at default unless sleep drains the battery |

Save with F10, plug in AC power, press F12 and boot the USB.

### Installer choices (pick Graphical install)

1. Language, location and keyboard: your preference. Location Indonesia gives you a nearby mirror and the right time zone options.
2. Network: Ethernet is easiest. Wi-Fi also works on the T480.
3. Root password: leave both fields empty. Your user then gets `sudo`.
4. Partitioning: **Guided - use entire disk** (do **not** use encrypted LVM). Choose the internal SSD, not the USB. This erases Windows.
5. Layout: **All files in one partition** (recommended for new users). If the installer offers a swap size, 8 GB is plenty without hibernation.
6. Mirror: `deb.debian.org`.
7. Software selection: uncheck Debian desktop environment and GNOME. Keep only standard system utilities.
8. Finish, remove the USB and reboot, then log in at the text console.

Want a safety net? Tick Xfce in step 7 as a fallback desktop. If you want to keep Windows instead, shrink its partition first and use manual partitioning. This guide doesn't cover dual boot.

## 3. First boot and T480 setup

Log in as your user. If you used Wi-Fi in the installer, you're already online (check with `ping -c3 debian.org`).

### Add backports and update

```
sudo tee /etc/apt/sources.list.d/backports.sources >/dev/null <<'EOF'
Types: deb
URIs: http://deb.debian.org/debian
Suites: trixie-backports
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
sudo apt update && sudo apt full-upgrade -y
```

### Firmware, graphics, power

```
sudo apt install -y intel-microcode firmware-iwlwifi firmware-intel-graphics firmware-sof-signed \
  intel-media-va-driver vainfo tlp tlp-rdw thermald
sudo apt install -y -t trixie-backports fwupd
sudo systemctl enable --now tlp thermald
```

Battery care (the T480 has two batteries):

```
sudo tee /etc/tlp.d/01-t480.conf >/dev/null <<'EOF'
START_CHARGE_THRESH_BAT0=75
STOP_CHARGE_THRESH_BAT0=80
START_CHARGE_THRESH_BAT1=75
STOP_CHARGE_THRESH_BAT1=80
EOF
sudo tlp start && sudo tlp-stat -b
```

Before a long trip, `sudo tlp fullcharge BAT0` (and `BAT1`) charges to 100% once.

### Firmware updates

```
sudo fwupdmgr refresh
sudo fwupdmgr get-updates
sudo fwupdmgr update   # AC power plugged in
```

Older fwupd versions had trouble with T480 Thunderbolt firmware, which is why this uses the backport.

### Hand networking to NetworkManager

```
sudo apt install -y network-manager
sudo nano /etc/network/interfaces   # comment out everything except the "lo" lines and the "source" line
sudo reboot
```

After the reboot, run `nmtui` to join your Wi-Fi.

### Known T480 quirks

- Fingerprint reader (`06cb:009a`): standard Linux drivers don't support it. The community python-validity driver exists but has recent failure reports. Skip it at first.
- CPU throttling under load: some units throttle early. If yours does, look at `throttled`.
- MX150: don't install the NVIDIA driver at first. Hyprland runs on the Intel GPU, which is simpler and easier on the battery.

## 4. Install Hyprland

Install from the official trixie-backports packages: no compiling and no third-party scripts. Backports currently has Hyprland 0.55.2.

**Why the audio packages are in step 1.** Hyprland from backports needs newer versions of shared libraries (pipewire, libspa, libxkbcommon, libatk). If `pipewire-audio` and the GTK packages come from stable afterwards, they need the old matching versions and apt fails with `Unable to satisfy dependencies` and `~bpo13+1` in the message. Installing the whole set from backports in step 1 avoids that. If you still get that error, add the package it names to the step 1 command.

```
# Step 1: Hyprland, its companions, and the libraries it shares (all from backports)
sudo apt install -y -t trixie-backports hyprland hyprlock hypridle \
  hyprpolkitagent xdg-desktop-portal-hyprland hyprland-guiutils \
  pipewire-audio pipewire-bin pipewire-alsa libspa-0.2-bluetooth \
  libxkbregistry0 gir1.2-atk-1.0

# Step 2: bar, launcher, notifications, terminal, tools (stable)
sudo apt install -y waybar fuzzel mako-notifier libnotify-bin kitty swaybg \
  grim slurp wl-clipboard cliphist brightnessctl playerctl \
  pavucontrol network-manager-gnome blueman \
  thunar xdg-desktop-portal-gtk qt6-wayland xwayland \
  firefox-esr btop fastfetch \
  fonts-jetbrains-mono fonts-noto fonts-noto-color-emoji papirus-icon-theme jq \
  udiskie gvfs gvfs-backends thunar-volman imv file-roller thunar-archive-plugin \
  7zip zip unzip wf-recorder qt6ct gnome-themes-extra adwaita-icon-theme \
  libglib2.0-bin dconf-gsettings-backend \
  python3-gi gir1.2-gtk-4.0 libgtk4-layer-shell0 gir1.2-gtk4layershell-1.0

# Step 3: login screen
sudo apt install -y greetd tuigreet
sudo nano /etc/greetd/config.toml
```

In that file, under `[default_session]`, the default `command` line runs `agreety`. **Comment it out** with a `#` and add the tuigreet line. The quickest way is this command, which comments out the default line:

```
sudo sed -i 's|^command = "/usr/sbin/agreety.*|#&|' /etc/greetd/config.toml
```

Then open the file with `sudo nano /etc/greetd/config.toml` and add the tuigreet line under `[default_session]`:

```
command = "tuigreet --time --asterisks --cmd start-hyprland"
```

Check that exactly one `command` line is active:

```
grep -n '^command' /etc/greetd/config.toml
```

Leave the `user = "_greetd"` line alone. If two `command` lines are active, greetd uses the last one, so you get a plain login prompt instead of tuigreet and end up at a shell.

Then enable it, but don't reboot until the configs in section 5 are in place:

```
sudo systemctl enable greetd
mkdir -p ~/.config/{hypr,waybar,fuzzel,mako,kitty} ~/Pictures/Screenshots
```

## 5. The rice: Catppuccin Mocha

The look is dark Catppuccin Mocha with mauve-to-blue borders, blur, rounded corners, a floating bar and both T480 batteries shown. One script, `rice-setup-custom.sh`, writes every config and helper daemon. It backs up any file it replaces.

Run it: put `rice-setup-custom.sh` on a second USB stick, then at the text console:

```
lsblk                                   # find the stick, e.g. sda1
sudo mount /dev/sda1 /mnt
cp /mnt/rice-setup-custom.sh ~/ && sudo umount /mnt
bash ~/rice-setup-custom.sh             # no sudo
sudo reboot
```

| File under \~/.config | Controls |
| --- | --- |
| hypr/hyprland.lua | Keys, gaps, borders, animations, touchpad, autostart |
| hypr/hypridle.conf | Lock at 5 min, screen off at 5.5 min, suspend at 15 min |
| hypr/hyprlock.conf | Blurred-screenshot lock screen |
| waybar/config.jsonc, waybar/style.css | Bar modules, dual battery readouts, and colors |
| fuzzel/fuzzel.ini | App launcher, keybind finder, and screenshot menu |
| mako/config | Notifications and volume/brightness OSD bars |
| kitty/kitty.conf | Translucent terminal and Catppuccin Mocha palette |
| qt5ct/ & qt6ct/ | Catppuccin Mocha palette for Qt5 and Qt6 apps |
| greetd/gtkgreet.css | Mocha Card graphical login greeter theme (applied via prompt) |

### Keys (Super is the Windows key)

| Keys | Action |
| --- | --- |
| Super + Return | Terminal |
| Super + D | App launcher |
| Super + B / E | Browser / files |
| Super + Q | Close window |
| Super + H J K L | Move focus (add Shift to move the window) |
| Super + Ctrl + H J K L | Resize window |
| Super + 1…0 | Switch workspace (add Shift to send the window) |
| Super + Tab | Previous workspace |
| Super + \[ / \] or Super + scroll | Previous / next workspace |
| Alt + Tab | Hold Alt and tap Tab to step through windows (most recently used first), release Alt to switch. Add Shift to go backwards, Escape to cancel |
| Super + Shift + Tab | Searchable window menu (all workspaces) |
| Super + W | Cycle to the next window on this workspace |
| Super + F | Fullscreen (hides the bar) |
| Super + M | Maximize (keeps the bar and gaps) |
| Super + Shift + Space | Float or tile |
| Super + C | Center window |
| Super + P | Pseudotile |
| Super + Y | Pin window (floating, on all workspaces) |
| Super + T | Toggle split direction |
| Super + G / Super + Shift + G | Make a tab group / next tab |
| Super + minus / Super + Shift + minus | Show scratchpad / send window to it |
| Super + left-drag / right-drag | Move / resize a floating window |
| Super + / , Super + ? , Super + F1 | Searchable keybind finder (`fuzzel`) |
| Super + V | Clipboard history |
| Super + N / Super + Shift + N | Dismiss / restore notification |
| Super + S | Screenshot menu: full screen, region, active window, 3s / 5s delay |
| Print / Super + Ctrl + S | Save full screenshot to file and copy to clipboard |
| Super + Print | Full screenshot to clipboard |
| Super + Shift + S | Copy region screenshot to clipboard |
| Super + Alt + S | Save region screenshot to file and copy to clipboard |
| Super + Shift + R | Start or stop recording a region |
| Super + Ctrl + R | Start or stop recording the whole screen |
| Volume, mute, mic mute, brightness keys | Work as labeled, with an on-screen popup |
| Play, Next, Previous keys | Media control (playerctl) |
| Super + X | Power menu: lock, suspend, log out, reboot, shut down |
| Super + Escape | Lock immediately |
| Super + Shift + Escape | Suspend immediately |
| Super + Ctrl + Shift + Escape | Shut down immediately (no confirmation) |
| Super + Shift + E | Log out |
| Three-finger swipe | Switch workspace |

### Make it yours

- Wallpaper: save an image as `~/Pictures/wall.png` (transparent PNGs keep the `#1e1e2e` backdrop) or `~/Pictures/wall.jpg`, then log out and back in.
- Scaling: `hyprland.lua` defaults to `scale = 1.25` for crisp 1080p text; change it to `1` unscaled or `1.5` on WQHD.
- Accent color: replace `cba6f7` (mauve) in the config files with another Catppuccin color.

Hyprland reloads `hyprland.lua` on save. Run `hyprctl configerrors` if something looks wrong.

### The main config

```
-- ~/.config/hypr/hyprland.lua (excerpt: the parts you'll tweak most)
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.25 })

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
  input = { kb_layout = "us", follow_mouse = 1, touchpad = { natural_scroll = true } },
})

hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
```

Older tutorials use `hyprland.conf`. Hyprland 0.55 moved to Lua and is phasing out the old format, so don't paste old snippets into this file.

## 6. Using it day to day

Things the script doesn't cover but you'll want in the first week.

- **Wi-Fi and Bluetooth:** click the tray icons in Waybar, or run `nmtui` in a terminal.
- **Power off, reboot, suspend:** Super + X opens the power menu (lock, suspend, log out, reboot, shut down). Super + Shift + E logs you out immediately without asking. Closing the lid suspends by default.
- **Lock screen password:** it is your normal user password.
- **External monitors:** plug it in, then run `hyprctl monitors` to see its name. Set it up in `hyprland.lua`, for example `hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto-right", scale = 1 })`.
- **Keyboard layout:** change `kb_layout = "us"` in the `input` block. For two layouts use `kb_layout = "us,de"` and add `kb_options = "grp:alt_shift_toggle"`.
- **Autostart an app:** add an `hl.exec_cmd("app-name")` line inside the `hyprland.start` block.
- **Your own keybinds:** copy any `hl.bind(...)` line in `hyprland.lua` and change the keys and command.
- **Screenshots:** press `Super + S` for the interactive screenshot menu (full screen, region, active window, or 3s / 5s delayed captures for menus and lock screens). Saved captures go to `~/Pictures/Screenshots` and are copied to the clipboard. `Super + Shift + S` copies a region to the clipboard only.
- **Keybind finder:** press `Super + /`, `Super + ?`, or `Super + F1` to search every binding in `fuzzel`.
- **Undo a bad edit:** the script saved each file it replaced next to the original as `<name>.bak-<timestamp>`. Copy it back over the original.
- **Updating:** run `sudo apt update && sudo apt full-upgrade`, then `sudo fwupdmgr update` with AC power plugged in. Packages you froze in "Freezing the backported packages" below are skipped.

### Keeping it updated

Debian 13 is a stable release, not a rolling one. Its repos stay available for years and package versions stay put apart from fixes, so you don't have to upgrade before installing something.

- **Installing without upgrading:** run `sudo apt update` to refresh the package lists, then `sudo apt install <app>`. This is safe on Debian, unlike on a rolling release.
- **Security:** skipping updates means missing kernel, Firefox and other security fixes. Run `sudo apt update && sudo apt full-upgrade` about once a month. Stable changes very little, so upgrades rarely break anything.
- **Backports:** Hyprland, the pipewire libraries and fwupd come from `trixie-backports`, which moves faster than stable. A normal `full-upgrade` also upgrades them, so to keep them fixed, freeze them as described below.
- **Support window:** Debian 13 gets security updates for a limited time, then you move to the next release. Check Debian's release page for the exact dates.

If you only want security fixes, not a full upgrade, use `unattended-upgrades`. It applies updates from Debian's security repo and leaves everything else alone:

```
sudo apt install -y unattended-upgrades
sudo unattended-upgrade -d              # install pending security updates now
sudo dpkg-reconfigure -plow unattended-upgrades   # answer Yes to run it daily
```

Its default config covers the security repo only, but check `/etc/apt/apt.conf.d/50unattended-upgrades` to confirm. Some kernel and library updates only take effect after a reboot, so reboot now and then. Security-only upgrades never touch Hyprland or fwupd from backports, so those stay at their current versions until you run `sudo apt full-upgrade`.

### Freezing the backported packages

If you want an unmoving system, hold the backported packages once everything works. Everything else stays on stable, which only gets security and bug fixes, so you can still run `full-upgrade` safely.

```
apt list --installed 2>/dev/null | grep bpo | cut -d/ -f1 | xargs sudo apt-mark hold
apt-mark showhold                       # confirm the list
```

Hold only after the install works, because holds can cause dependency conflicts when you add packages later. To update them on purpose, unhold the whole set, upgrade it together, then hold again:

```
apt-mark showhold | xargs sudo apt-mark unhold
sudo apt update && sudo apt full-upgrade
apt list --installed 2>/dev/null | grep bpo | cut -d/ -f1 | xargs sudo apt-mark hold
```

### Window switching

Alt + Tab works like Windows: hold Alt, tap Tab to move down the list of windows (most recently used first), and release Alt to switch. A quick tap switches straight back to the previous window with nothing shown. While Alt is held, a centered GTK4 (`gtk4-layer-shell`) overlay appears with per-row `Papirus-Dark` icons and single-line `...`-truncated titles, driven at 0% idle CPU by `~/.local/bin/alttab-daemon` and `~/.local/bin/alttab`. Alt + Shift + Tab goes backwards and Escape cancels.

Super + Shift + Tab opens a searchable menu of every window instead: type to filter and press Enter to jump to one (`~/.local/bin/window-switcher`). Both need `jq`, which section 4 installs. Super + W cycles to the next window on the current workspace.

### Power menu

Super + X opens a menu with Lock, Suspend, Log out, Reboot and Shut down. Reboot and shut down ask you to confirm. For instant actions with no menu, use Super + Escape to lock, Super + Shift + Escape to suspend, and Super + Ctrl + Shift + Escape to shut down immediately. Shut down has no confirmation, and it needs three modifier keys so you don't hit it by accident. The lock screen shows the time and today's date, and it comes back after waking from suspend.

### Screen recording

Super + Shift + R lets you drag out a region and starts recording. Super + Ctrl + R records the whole screen. Press the same keys again to stop. Videos are saved to `~/Videos` as MP4 files, without audio. For streaming, scenes or a webcam overlay, install OBS Studio, which uses the screen-share portal you already have.

### USB drives, images and archives

- **USB drives:** `udiskie` mounts them automatically when you plug them in, and they show up in Thunar. It starts at login with a tray icon.
- **Images:** `imv` opens them (on Debian the command may be `imv-wayland`). Firefox already handles PDFs. In Thunar, right-click an image, choose Open With, and set imv as the default.
- **Archives:** right-click a file in Thunar for Extract and Create Archive (File Roller). `7zip` adds 7z support and the `7z` command. RAR needs the non-free `7zip-rar` package.

### Popups and battery

- **Volume and brightness:** the keys show a notification with a progress bar. It uses mako, so there is no extra daemon.
- **Low battery:** a small background script averages both T480 batteries and warns at 15% and again at 5%. It doesn't suspend or shut down for you.

### Consistent theming

The script sets dark mode for GTK apps, Papirus-Dark icons and the Adwaita cursor at every login. It also installs a Catppuccin Mocha palette for Qt apps through `qt5ct` and `qt6ct`. These packages come from the install list in section 4 (and `apply-firewall` adds `qt5ct` for OpenSnitch):

- **GTK:** `gnome-themes-extra`, `adwaita-icon-theme`, `libglib2.0-bin` and `dconf-gsettings-backend`. Newer GTK4 apps follow the dark-mode setting.
- **Qt:** `qt5ct` and `qt6ct`. Run them to change the style, icons or palette later. Qt apps only pick it up after you restart them.
- **Not in Debian:** the full Catppuccin GTK theme and the Catppuccin Kvantum theme for Qt are manual downloads from the Catppuccin GitHub organization. The setup works without them, but apps won't match as closely.

### Optional extras

- **HyprMod:** a GTK settings app for Hyprland that applies changes live. It isn't in Debian, so the script can install it from github.com/BlueManCZ/hyprmod if you run `INSTALL_HYPRMOD=1 bash ~/rice-setup-custom.sh`. Recent releases support Lua configs, but it is young software. On first launch it asks to add one include line to `hyprland.lua`, so keep the script's `.bak` files as a fallback.
- **Firewall (`ufw` / `gufw` + `OpenSnitch`):** offered at the end of `rice-setup-custom.sh` (or run `~/.local/bin/apply-firewall` later). Installs a Wayland-safe `gufw` wrapper and `OpenSnitch` configured with `ProcMonitorMethod = "proc"` (avoiding eBPF verifier failures on Debian 13's 6.12 kernel) and floating pinned top-right prompt popups.
- **Graphical login & boot splash:** `rice-setup-custom.sh` can also set up the Mocha Card `gtkgreet` greeter and a silent Plymouth boot splash via its interactive prompts.

## 7. Troubleshooting and sources

Press Ctrl + Alt + F2 to get a text console if the graphical session breaks.

| Problem | Fix |
| --- | --- |
| Hyprland shows "hyprland-guiutils is not installed" | `sudo apt install -t trixie-backports hyprland-guiutils`, then log out and in. If you froze backports with `apt-mark hold`, run that install anyway; new packages aren't affected by existing holds |
| Keys stop working after Alt + Tab | You're stuck in the Alt + Tab mode. Press Escape, or from a terminal run `hyprctl dispatch 'hl.dsp.submap("reset")'` |
| Plain `login:` prompt instead of tuigreet | Run `grep -n '^command' /etc/greetd/config.toml`. Only the tuigreet line should be active; comment out the `agreety` one and reboot |
| `Unable to satisfy dependencies` mentioning `~bpo13+1` | A stable package needs old versions of libraries that backports upgraded. Add that package to the backports command in section 4, step 1 |
| Login loops or black screen | On the console, run `start-hyprland` and read the error. Check `sudo journalctl -b -u greetd` |
| Clicking a workspace number does nothing | Known: Waybar releases up to 0.15.0 don't speak the Lua dispatch format, and Debian ships 0.12. Use Super + number, scroll on the numbers, or swipe |
| No Wi-Fi in nmtui | Check that `/etc/network/interfaces` no longer lists the Wi-Fi card, then reboot |
| No sound | `wpctl status`, then pick the output in pavucontrol |
| Screen sharing fails | Confirm `xdg-desktop-portal-hyprland` is installed, then log out and in |
| Backports packages not updating | They may be held: check `apt-mark showhold`. Otherwise `sudo apt install -t trixie-backports <package>` upgrades one; plain `apt upgrade` also follows packages already installed from backports |

Tested on a Lenovo ThinkPad T480 running Debian 13 "trixie" and Hyprland 0.55.2.

### Sources (checked 4 December 2026)

- Debian 13.8 release announcement
- trixie-backports uploads
- Hyprland example Lua config
- Hyprland Lua migration guide (community)
- HyDE hypridle config, for the screen-off commands
- Waybar workspace click issue
