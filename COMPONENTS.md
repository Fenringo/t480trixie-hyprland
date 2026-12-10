# Maintainer's Component Handbook

A plain-language reference explaining **every component** in this codebase, what files it owns, how it talks to the rest of the desktop, and where to edit or debug it.

---

## Quick Map

| Layer | Component | Main Files |
| --- | --- | --- |
| Installer | Entry point, shared helpers & section scripts | `install.sh`, `lib/common.sh`, `modules/01–07*.sh` |
| Compositor | Hyprland Lua config, idle timer, lock screen | `config/hypr/{hyprland.lua,hypridle.conf,hyprlock.conf}` |
| System Menus | Unified GTK4 daemon + coordinator + 7 overlays | `bin/sysmenu-daemon` |
| Menu Control | Controller, systemd watchdog & client shims | `bin/sysmenu`, `config/systemd/user/sysmenu.service`, `bin/{clipboard,power-menu,keybinds,alttab,screenshot}` |
| Status Bar | Floating Waybar + `...` expandable tray drawer | `config/waybar/{rounded,flush}/*`, `config/waybar/tray-popup.css`, `bin/tray-drawer-toggle` |
| Alerts & Media | Notifications, volume/brightness OSD, battery, recording | `config/mako/config`, `bin/{osd,battery-notify,rec-toggle}` |
| Term & Fallback | Translucent terminal & optional dmenu fallback | `config/kitty/kitty.conf`, `config/fuzzel/fuzzel.ini` |
| Boot & Login | Plymouth Takkun splash & unified Mocha login card | `bin/apply-bootsplash`, `bin/apply-greeter`, `config/greetd/*` |
| Security | Inbound (`ufw`/`gufw`) & outbound (`OpenSnitch`) firewalls | `bin/apply-firewall` |
| Look & Apps | GTK/Qt theming & AppImage desktop sync | `config/{gtk,qt5ct,qt6ct}/*`, `bin/apply-theme`, `sync-appimages` |

---

## 1. Modular Installer & Shared Helpers

- **Files:** `install.sh`, `lib/common.sh`, `modules/01-hyprland.sh` through `modules/07-system.sh`
- **What it does:** Replaces the older single-file `rice-setup-custom.sh` script. Instead of keeping thousands of lines of embedded config heredocs inside one script, each config and binary lives as a real file in `config/` or `bin/` and is installed section by section.
- **How it works:**
  1. `install.sh` parses flags (`--only`, `--skip`, `--select`, `--list`, `--remote`, `--repo`, `--branch`, `--subdir`), detects whether it is running inside a local clone (`RICE_LOCAL_DIR`) or remotely from GitHub (`Fenringo/t480trixie-hyprland`, branch `development`), and prompts only when needed (`WAYBAR_STYLE`, `WAYBAR_BORDER`, `MENU_STYLE`).
  2. `lib/common.sh` provides `fetch_repo_file`, `install_cfg`, `install_bin`, `run_component` (for single-component installs like `sysmenu`, `mako`, `kitty`, `fuzzel`, `gtk`, `qt`, `bootsplash`, `firewall`, `sync-appimages`), and automatic timestamped `.bak-<epoch>` backups before replacing any existing file.
  3. Each `modules/0N-*.sh` script installs only its own configs/scripts and hot-reloads that subsystem if Hyprland is currently running.
- **How to change/debug:** Run `bash install.sh --select` for an interactive picker, `bash install.sh --only <section_or_component>` (for example `waybar,sysmenu` or `mako`), or `bash install.sh --skip greeter,system` to skip root/boot steps.

---

## 2. Hyprland Compositor, Idle & Lock Screen

- **Files:** `config/hypr/hyprland.lua`, `config/hypr/hypridle.conf`, `config/hypr/hyprlock.conf`
- **What it does:** Controls window tiling (`dwindle`), monitor scaling (`1.25` default for T480 1080p), Catppuccin Mocha active/inactive borders, window blur/rounding, keybinds, startup services, idle dimming/locking, and the lock screen.
- **Important details:**
  - Uses **Hyprland 0.55 native Lua syntax** (`hl.config`, `hl.bind`, `hl.dsp.*`, `hl.define_submap`), not legacy `hyprland.conf` syntax.
  - External commands calling `hyprctl dispatch` must also pass Lua dispatchers, e.g., `hyprctl dispatch 'hl.dsp.submap("reset")'`.
  - Sets `no_anim = true` layer rules for all `sysmenu-*` namespaces, `waybar`, and `selection` (`slurp`) so menus open instantly without compositor fade lag, and enables Kawase `blur = true` (`size = 7`, `passes = 3`, `ignore_alpha = 0.45`) on the 6 visible `sysmenu-*` panels (`power`, `launcher`, `clipboard`, `keybinds`, `screenshot`, `alttab`) so their borderless `~0.55` alpha cards render as frosted glass while leaving the lighter `0.22` dim backdrop unblurred.
  - Floats `opensnitch_ui` prompts in the top-right under Waybar (`y = 52` for rounded, patched to `46` for flush) and centers `gufw` and `nm-connection-editor`.
  - `hypridle.conf` locks at `300s`, turns off eDP DPMS at `330s`, and suspends at `900s`.
  - `hyprlock.conf` blurs a live desktop screenshot with Mauve date text and a centered password pill.

---

## 3. Unified System Menus Daemon (`sysmenu-daemon`)

- **File:** `bin/sysmenu-daemon` (Python 3 + GTK4 + `gtk4-layer-shell`)
- **Why it exists:** Spawning separate GTK windows or shell scripts per menu creates launch latency. Keeping all six overlays pre-built in one hidden process uses **0% idle CPU**, shares one icon/app cache, and renders any menu within milliseconds.
- **Internal pieces inside `sysmenu-daemon`:**
  - **`SysMenuCoordinator`:** Owns the GTK `Application`, loads the Catppuccin Mocha CSS theme from `~/.config/sysmenu/style` (`glass` default: borderless frosted `rgba(24, 24, 37, 0.52–0.55)` with compositor blur; `original`: classic 2px `#cba6f7` bordered cards at `0.84–0.92` alpha; live-switchable via `sysmenu style`), enforces **mutual exclusion** (opening one panel hides any other active panel), wraps panel callbacks in `safe_call` (auto-hides and resets Hyprland's submap if anything errors), and runs two background listeners:
    1. A non-blocking **FIFO reader thread** on `$XDG_RUNTIME_DIR/sysmenu.fifo` dispatching commands onto the GLib main loop.
    2. A **Hyprland `.socket2.sock` event listener** that auto-closes the Waybar tray drawer when you switch workspaces or focus another window.
  - **`DesktopCache`:** Scans `.desktop` files once at startup (and refreshes asynchronously when directory mtimes change or on `sysmenu reload-apps`), powering both the App Launcher and Alt+Tab window icons.
  - **`LauncherPanel` (`Super + D`):** Searchable application launcher (`_SearchPanelBase`) with fuzzy scoring, keyboard navigation (`Up`/`Down`/`Ctrl+N/P`/`Tab`/`Enter`/`Esc`), glowing mauve search focus, and `tty` badges for terminal apps.
  - **`ClipboardPanel` (`Super + V`):** Searchable `cliphist` history picker (`_SearchPanelBase`) supporting both `glass` and `original` styles, `img` / `#id` badges, `Enter`/click to copy via `cliphist decode | wl-copy`, `Ctrl+Del` / row trash button to delete entries, and `Ctrl+Shift+Del` to wipe history.
  - **`KeybindsPanel` (`Super + /`, `?`, `F1`):** Searchable cheatsheet displaying all 50 `KEYBINDS` entries with color-coded category badges. Passing `--print-keybinds` prints the exact list to stdout without starting GTK (used by `bin/keybinds --print`).
  - **`ScreenshotPanel` (`Super + S`):** Centered 7-action screenshot menu with single-key shortcuts (`f`, `c`, `r`, `s`, `w`, `3`, `5`). Spawns detached `bin/screenshot` workers after hiding so the menu itself never appears in captures.
  - **`PowerPanel` (`Super + X`):** 5-tile horizontal dock (`Lock`, `Suspend`, `Log out`, `Reboot`, `Shut down`) with single-key triggers and an inline confirmation view for `Reboot` and `Shut down`. On `Log out`, `PowerPanel` shuts down the FIFO/session files and schedules `app.quit()` (`0` exit) while spawning `hyprctl dispatch 'hl.dsp.exit()'` detached so `systemd --user` never trips `StartLimitBurst`.
  - **`AltTabPanel` (`Alt + Tab`):** MRU window switcher queried from `hyprctl clients -j` (ordered by `focusHistoryID`), using Hyprland's `alttab` submap so quick taps swap immediately without flicker (160ms popup delay) and releasing `Alt` commits focus + resets the submap.
  - **`TrayBackdropPanel` (`...` click):** Invisible (`0.01` alpha) fullscreen `TOP`-layer window spawned across active monitors whenever Waybar's tray drawer opens. Because it sits behind the `OVERLAY`-layer tray popup, clicking **anywhere** outside the tray icons (or pressing `Esc`) dismisses the drawer cleanly with no close (`X`) button needed.

---

## 4. Menu Controller, Watchdog & Client Shims

- **Files:** `bin/sysmenu`, `config/systemd/user/sysmenu.service`, `bin/{clipboard,power-menu,keybinds,alttab,screenshot}`
- **What it does:** Keeps `sysmenu-daemon` fast to trigger and easy to reset without touching open user windows.
- **How the pieces fit together:**
  - **Client shims & `tray-drawer-toggle`** validate the `flock` lock, FIFO, and `$XDG_RUNTIME_DIR/sysmenu.session` (`WAYLAND_DISPLAY` + `HYPRLAND_INSTANCE_SIGNATURE`) before writing `1` line (`<panel> <action>\n`) in ~1 ms (`bin/clipboard` also keeps `cliphist | fuzzel --dmenu` as a safety fallback). If the daemon is stopped or belongs to a previous compositor session, they invoke `sysmenu start` (serialized via `sysmenu-start.lock`) and retry once ready.
  - **`bin/sysmenu`** is the management CLI (`status`, `style [glass|original]`, `start`, `stop`, `restart`, `restart-ui`, `reload-apps`, `logs`, `close`). `sysmenu style` switches `~/.config/sysmenu/style`, syncs the `sysmenu-*` blur rules in `hyprland.lua` + `hyprctl reload`, and hot-reloads the CSS in `sysmenu-daemon` without disturbing open windows. `start_daemon_only()` verifies `sysmenu.session`, cleans stale runtimes, runs `systemctl --user reset-failed` + `restart` + `wait_for_fifo` (falling back cleanly to `sysmenu watchdog` if `systemd` fails), and `sysmenu restart` (**`Super + Ctrl + Shift + M`**) resets Hyprland's submap and restarts `sysmenu-daemon`, `mako`, and `tray-popup` together cleanly without disturbing open apps.
  - **`sysmenu.service`** includes a live Wayland socket `ExecCondition=` so `systemd --user` never spins against `StartLimitBurst=5` while sitting at `greetd` after logout, and `sysmenu-daemon`'s `.socket2.sock` watcher + `wayland_socket_alive()` probe perform a clean `0`-code exit whenever the compositor exits.
  - **`bin/screenshot`** also handles all direct capture modes (`full`, `full-copy`, `region`, `region-copy`, `window`, `delay <secs>`) via `grim`, `slurp`, `jq`, `wl-copy`, and `notify-send`.

---

## 5. Waybar & Expandable Tray Drawer

- **Files:** `config/waybar/{rounded,flush}/config.jsonc`, `config/waybar/{rounded,flush}/style.css`, `config/waybar/{rounded,flush}/tray-popup.jsonc`, `config/waybar/tray-popup.css`, `bin/tray-drawer-toggle`
- **What it does:** Renders a single top status bar with minimal visual clutter while still keeping background tray icons accessible.
- **How it works:**
  - **Main bar (`rounded` default, or `flush`):** Shows workspaces (`1 2 ...`) + active window title on the left, clock centered, and text readouts (`VOL`, `LUX`, `WIFI`, `CPU`, `RAM`, `B0`, `B1`, `...`) on the right. Clicking `WIFI` opens `nm-connection-editor` (no separate `nm-applet` needed).
  - **Tray drawer (`tray-popup.jsonc`):** Runs as a second hidden Waybar instance (`start_hidden: true`) holding `udiskie`, `blueman-applet`, and `opensnitch-ui`.
  - **Toggle flow (`bin/tray-drawer-toggle`):** Clicking `...` updates `$XDG_RUNTIME_DIR/waybar-tray-open`, sends `SIGUSR1` to toggle visibility of the `tray-popup` Waybar, asks `sysmenu-daemon` to show/hide `TrayBackdropPanel`, and signals `SIGRTMIN+9` so the `...` button updates its highlight state.

---

## 6. Notifications, Hardware OSD, Battery Monitor & Recording

- **Files:** `config/mako/config`, `bin/osd`, `bin/battery-notify`, `bin/rec-toggle`
- **What each does:**
  - **`mako` (separate from `sysmenu-daemon`):** Runs as its own lightweight Catppuccin Mocha notification & progress-bar OSD daemon (`border-radius=10`, mauve `#cba6f7` border, `default-timeout=5000`). `sysmenu-daemon` does **not** render notifications—desktop binds `Super + N` / `Super + Shift + N` talk directly to `makoctl dismiss` / `makoctl restore`, while `bin/sysmenu` (`start`, `restart`, `status`) starts, resets, and monitors `mako` alongside the GTK4 daemon.
  - **`bin/osd`:** Triggered by ThinkPad volume, mute, mic-mute, and brightness keys. Adjusts PipeWire (`wpctl`) or `brightnessctl` and posts a synchronous `notify-send` bar (`x-canonical-private-synchronous:osd`) so rapid taps replace the same popup smoothly.
  - **`bin/battery-notify`:** Single-instance `flock` loop checking `/sys/class/power_supply/BAT*` every 60s. Averages `BAT0` and `BAT1` on the T480 and notifies once at `<= 15%` and critically at `<= 5%` when discharging.
  - **`bin/rec-toggle`:** Toggles `wf-recorder` (`Super + Shift + R` for `slurp` region, `Super + Ctrl + R` for full screen), saving timestamped MP4 files into `~/Videos`.

---

## 7. Terminal (`kitty`) & Optional Fallback Picker (`fuzzel`)

- **Files:** `config/kitty/kitty.conf`, `config/fuzzel/fuzzel.ini`
- **What it does:**
  - **`kitty`:** Configured with `JetBrains Mono` (`11.5pt`), `background_opacity 0.92`, zero close confirmation, and full Catppuccin Mocha 16-color palette.
  - **`fuzzel`:** Styled in Catppuccin Mocha and kept purely as an optional emergency dmenu fallback (`bin/clipboard` only invokes `cliphist list | fuzzel --dmenu` if `sysmenu-daemon` fails to start). All 7 main desktop menus—including `Super + V` clipboard history—run natively inside `sysmenu-daemon`.

---

## 8. Boot Splash & Graphical Login

- **Files:** `bin/apply-bootsplash`, `bin/apply-greeter`, `config/greetd/{config.toml,environments,t480-greeter,greeter.css,gtkgreet.css,launch-cage,launch-greeter}`
- **What each does:**
  - **`bin/apply-bootsplash`:** Opt-in script generating a pure-Python stdlib Catppuccin Mocha Plymouth theme (`STYLE=ring|dots|bar`, `BG=crust|mocha|black|wallpaper`, `LOGO=takkun|emblem|none|custom`) with LUKS passphrase dots, ACPI BGRT fade support, `ShowDelay=0`, quiet GRUB options, and deadlock-free `plymouth-quit-wait` / `greetd` systemd drop-ins. Reversible anytime with `apply-bootsplash --uninstall`.
  - **`bin/apply-greeter` & `config/greetd/*`:** Installs **`t480-greeter`** (a lightweight Python 3 + GTK4 `greetd-ipc` frontend) inside `cage` into `/etc/greetd/`. Unlike upstream `gtkgreet`—which splits `User` and `Password` across two sequential prompts—`t480-greeter` renders the clock, `User` (pre-filled from `/etc/greetd/default-user` or `/etc/passwd`), `Password`, `Session`, `Cancel`, and `Log in` in one centered, 1080p-scaled card without bottom caption text. Because `cage` has no compositor blur shader and GTK 4.18 lacks CSS `backdrop-filter`, `t480-greeter` uses `FrostedCardGlass` (`Gsk` `push_blur(28.0)` + rounded `push_rounded_clip` over the loaded wallpaper texture) for its borderless frosted-glass default (`MENU_STYLE=glass`), while honoring `MENU_STYLE=original` via `/etc/greetd/style`. `apply-greeter` copies `~/Pictures/wall.*`, validates Python + GTK4/GTK3 CSS, and preserves `gtkgreet` as fallback.

---

## 9. Firewall Stack (`ufw` / `gufw` + `OpenSnitch`)

- **File:** `bin/apply-firewall`
- **What it does:** Sets up both inbound and outbound firewalls tuned for Debian 13 + Wayland:
  - **`ufw` + `gufw-wayland`:** Enables `ufw` (`deny incoming`, `allow outgoing`) and generates `~/.local/bin/gufw-wayland` + a user `.desktop` override so launching **Firewall Configuration** from `Super + D` preserves Wayland/polkit variables (with automatic scoped XWayland retry if GTK3 WebKit fails under Wayland).
  - **`OpenSnitch`:** Seeds `allow-system-essentials.json` (NetworkManager, `systemd-resolved`, `apt`), forces `ProcMonitorMethod = "proc"` in `/etc/opensnitchd/default-config.json` (avoiding kernel 6.12 eBPF verifier rejections), aligns `settings.conf` combo-box indexes safely, and applies `QT_QPA_PLATFORMTHEME=qt5ct` so outbound prompts match Catppuccin Mocha and float top-right under Waybar.

---

## 10. Desktop Theming & AppImage Sync

- **Files:** `config/gtk/settings.ini`, `config/qt5ct/*`, `config/qt6ct/*`, `bin/apply-theme`, `sync-appimages`
- **What each does:**
  - **`apply-theme` & `config/{gtk,qt5ct,qt6ct}`:** Enforces `Adwaita-dark`, `Papirus-Dark` icons, and `Adwaita` 24px cursor across GTK3, GTK4, `gsettings`, Qt5 (`qt5ct` for OpenSnitch), and Qt6 (`qt6ct`).
  - **`sync-appimages`:** Watches `~/Applications/*.appimage`, verifies ELF and Type 2 AppImage magic bytes, extracts `.desktop` metadata and `.DirIcon` SVG/PNG assets, writes entries under `~/.local/share/applications/`, removes stale entries for deleted files, updates the desktop database, and sends a `notify-send` alert so AppImages appear in `Super + D`.
