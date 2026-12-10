# Changelog & Maintainer History

A structured log of what was added, changed, removed, and fixed across the **ThinkPad T480 — Debian 13 & Hyprland** codebase.

> **Before editing any code:** Read [`GUARDRAILS.md`](./GUARDRAILS.md) for the non-negotiable architectural rules and the running **Mistake Log** (append new lessons there so future AI sessions do not repeat mistakes).

---

## [2026-12-09] — Logout / Re-Login `sysmenu` Lifecycle Audit & Bugfixes

### Fixed
- **`config/systemd/user/sysmenu.service`:** Added `ExecCondition=` verifying a live `WAYLAND_DISPLAY` socket before starting/restarting `sysmenu-daemon` so logging out to `greetd` never triggers `Restart=on-failure` bursts or locks the unit in `start-limit-hit`. Added `KillMode=mixed`, `TimeoutStopSec=3`, and `XDG_CONFIG_HOME`/`XDG_DATA_DIRS`/`PATH` in `PassEnvironment=`.
- **`bin/sysmenu-daemon`:**
  - Added `$XDG_RUNTIME_DIR/sysmenu.session` tracking (`WAYLAND_DISPLAY`, `HYPRLAND_INSTANCE_SIGNATURE`, PID) and `wayland_socket_alive()` (`AF_UNIX` `connect()` probe) to exit `0` immediately when no compositor is listening.
  - Updated `PowerPanel` logout actions (`hyprctl dispatch hl.dsp.exit()` / `loginctl terminate-user`) to shut down FIFO/session files cleanly and quit `0` immediately while spawning exit detached, and updated `start_hypr_socket_watcher()` to trigger a clean `0`-code exit (with a 300ms `os._exit(0)` fallback) if Hyprland exits (`Super + Shift + E` or crash).
- **`bin/sysmenu`:**
  - Added `session_matches()` to `daemon_alive()` so daemons bound to a previous Hyprland session are treated as stale and replaced cleanly.
  - Serialized `start_daemon_only()` with `flock` (`sysmenu-start.lock`) so concurrent `sysmenu start` calls from `hyprland.lua`, `tray-drawer-toggle`, and fast keypresses cannot kill each other mid-boot.
  - Replaced blind `Type=simple` `systemctl --user start && return 0` with `reset-failed` + `restart` + `wait_for_fifo` (3.0s cold-boot budget) so the `sysmenu watchdog` fallback actually triggers if `systemd` fails.
  - Fixed `run_watchdog()` empty-array `unbound variable` crashes under `set -euo pipefail` (`${kept[@]+"${kept[@]}"}`) and added a restart hint (`sysmenu restart` / `Super + Ctrl + Shift + M`) to `sysmenu status` when unhealthy.
- **Client shims & helpers (`bin/{clipboard,power-menu,keybinds,alttab,screenshot,tray-drawer-toggle,battery-notify,rec-toggle}`):**
  - Validated `sysmenu.session` before fast-path FIFO writes in all 6 client shims and `tray-drawer-toggle`, added `set -euo pipefail` to `power-menu` and `alttab`, made `battery-notify` exit cleanly once its Wayland socket disappears on logout, and scoped `rec-toggle` `pgrep`/`pkill` to `-u "$(id -un)"`.

---

## [2026-12-09] — Unified `sysmenu` Clipboard History (`Super + V` / `ClipboardPanel`)

### Added & Changed
- **`bin/sysmenu-daemon` (`ClipboardPanel`, `sysmenu-clipboard`):** Added a 7th preloaded GTK4 + `gtk4-layer-shell` overlay built on `_SearchPanelBase`, supporting both borderless frosted **`glass`** (default) and bordered **`original`** styles. Reads `cliphist list` dynamically on open, supports fuzzy token search, binary `img` vs `#id` badges, `Enter`/click to copy via `cliphist decode | wl-copy`, `Ctrl+Del` / row trash button to remove entries, and `Ctrl+Shift+Del` to wipe history.
- **`bin/clipboard`, `bin/sysmenu`, `config/hypr/hyprland.lua`:** Created `~/.local/bin/clipboard` (`sysmenu` FIFO client shim with optional `fuzzel --dmenu` fallback if daemon isn't running), rebound `Super + V` to `~/.local/bin/clipboard`, added `sysmenu-clipboard` Hyprland Kawase blur layer rule (`blur = true, ignore_alpha = 0.45`), and updated `bin/sysmenu`'s `open` & `set_menu_style()` regex.
- **`modules/05-scripts.sh`, `lib/common.sh`, `install.sh`:** Installed `bin/clipboard` with `sysmenu` / `scripts` and updated installer descriptions to clarify `fuzzel` is now an optional fallback.
- **`src/components/{DesktopSimulator.tsx,InstallGuide.tsx}`, `src/data/repoData.ts`, & docs:** Added an interactive `Super + V (Clipboard)` overlay to the desktop simulator reflecting both `Glass` and `Original` styles and synced `COMPONENTS.md`, `MODULAR_STRUCTURE.md`, `KEYBINDS.md`, `README.md`, `Debian_13_and_Hyprland_on_ThinkPad_T480.md`, and `GUARDRAILS.md`.

---

## [2026-12-09] — Borderless Frosted-Glass Blurred Boot Login (`t480-greeter`)

### Changed & Removed
- **`config/greetd/t480-greeter` & `config/greetd/greeter.css`:** Extended the borderless frosted-glass `glass` look to the boot login card (`background-color: rgba(24, 24, 37, 0.52)`, `border: none`, translucent inputs/buttons). Implemented GPU-native frosted card blur (`FrostedCardGlass` using GTK4 `Gsk.Snapshot.push_blur` + rounded `push_rounded_clip` aligned to `ContentFit.COVER` wallpaper coordinates) because `cage` has no compositor blur shader and Debian 13's GTK 4.18 lacks CSS `backdrop-filter`.
- **`bin/apply-greeter`, `install.sh`, `config/greetd/gtkgreet.css`:** Persisted `MENU_STYLE` (`glass` default vs `original`) to `/etc/greetd/style` (and triggered `MENU_STYLE` prompts for `--only greeter`/`greeter-apply`), updated `gtkgreet.css` fallback to borderless translucent card styling, and removed the bottom gray `"cage + t480-greeter (Mocha Card)"` caption text.
- **`src/components/DesktopSimulator.tsx`, `COMPONENTS.md`, `GUARDRAILS.md`:** Updated the web simulator greeter preview with a translucent twilight scrim, borderless `backdrop-blur-md` card in `Glass` mode, bordered card in `Original` mode, removed the bottom gray caption, and documented the `Gsk` blur pattern.

---

## [2026-12-09] — Selectable `glass` vs `original` System Menu Style Option

### Added
- **Installer option (`MENU_STYLE=glass|original`, default `glass`):** Added interactive prompt (`prompt_menu_options` in `lib/common.sh`) and env override in `install.sh` whenever installing `hyprland`, `scripts`, or `sysmenu`. Persists selection to `~/.config/sysmenu/style` and automatically syncs `sysmenu-*` layer blur rules in `modules/01-hyprland.sh`.
- **Live style switcher (`bin/sysmenu` & `bin/sysmenu-daemon`):** Added `CSS_ORIGINAL_OVERRIDES` plus live `reload-style` FIFO command in `sysmenu-daemon`, and `sysmenu style [glass|original]` (plus style readout in `sysmenu status`) in `bin/sysmenu` to switch themes and sync Hyprland blur rules instantly without rebooting or disturbing open windows.
- **Web simulator toggle (`DesktopSimulator.tsx`):** Added a `Menus: Glass | Original` switcher in the preview toolbar across `Launcher`, `Keybinds`, `Screenshot`, `Alt+Tab`, and `Power` overlays.

---

## [2026-12-09] — Borderless Frosted-Glass System Menus & Layer Blur

### Changed
- **`bin/sysmenu-daemon`:** Removed the pink (`#cba6f7`) outer edge borders from all `sysmenu` overlay cards (`box.sm-card`, `box.pwr-dock`, `box.alttab-card`) to contrast cleanly with bordered normal windows, and dropped panel opacity significantly (`rgba(24, 24, 37, 0.52–0.55)` with `0.22` backdrop dim and translucent inputs/rows) for visible transparency.
- **`config/hypr/hyprland.lua`:** Increased compositor Kawase blur (`size = 7, passes = 3`) and added `blur = true, ignore_alpha = 0.45` to `sysmenu-power`, `sysmenu-launcher`, `sysmenu-keybinds`, `sysmenu-screenshot`, and `sysmenu-alttab` layer rules so only the cards blur cleanly without blurring the fullscreen dim layer.
- **`DesktopSimulator.tsx`, `COMPONENTS.md`, `GUARDRAILS.md`:** Synced the web simulator previews (`backdrop-blur-md`, borderless `55%` cards) and documented the design rule + `ignore_alpha` tuning.

---

## [2026-12-09] — Unified 1080p Boot Login Screen (`t480-greeter`)

### Changed & Added
- **`config/greetd/t480-greeter` & `config/greetd/greeter.css`:** Replaced the two-step sequential `gtkgreet` screen with a unified GTK4 `greetd-ipc` login card inside `cage`, displaying a dead-center clock, pre-filled `User` (from `/etc/greetd/default-user` or `/etc/passwd`), `Password` (auto-focused, single-Enter login), `Session`, `Cancel`, and `Log in` in one centered Catppuccin Mocha card proportioned for `1920x1080` at `1.0x` scale (`540px` card width, `68px` clock, `15px` JetBrains Mono, `44px` tall inputs), matching the web preview.
- **`config/greetd/launch-greeter` & `config/greetd/gtkgreet.css`:** Launches `t480-greeter` with automatic fallback to `GTK_CSD=0 gtkgreet` (also centered and scaled up to `520px` / `68px` clock) if GTK4 is absent or exits non-zero.
- **`bin/apply-greeter`, `modules/02-greeter.sh`, `modules/07-system.sh`, `lib/common.sh`:** Installs `python3-gi` + `gir1.2-gtk-4.0`, writes `/etc/greetd/default-user`, compiles/checks both GTK4 and GTK3 CSS syntax, and tracks `t480-greeter` + `greeter.css` sync state.

---

## [2026-12-09] — Standalone Guardrails & Mistake Log

### Added
- **`GUARDRAILS.md`:** Extracted architectural guardrails into its own top-level document and added a structured **Mistake Log** so future AI sessions and maintainers can read known pitfalls upfront and append new lessons as the project evolves.

### Changed
- **`CHANGELOG.md` & `README.md`:** Focused `CHANGELOG.md` purely on chronological change history and linked `GUARDRAILS.md` from both files.

---

## [2026-12-09] — Waybar Signal-Race Fix & Codebase Audit

### Fixed
- **Waybar dying immediately after running the installer or `sysmenu restart`:**
  - **`modules/03-waybar.sh`:** Moved `sysmenu send close-all` *before* stopping old Waybar instances (previously `sysmenu close` ran right after spawning `waybar`, triggering `pkill -RTMIN+9 -x waybar` and killing both freshly launched bars). Added `SIGKILL` escalation if old Waybar stalls past 1s, pre-seeded `waybar-tray-open` to `0`, launched both bars with `nohup setsid`, and verified both PIDs remain alive.
  - **`bin/sysmenu` (`restart_tray_popup`):** Replaced blind `pkill -RTMIN+9 -x waybar` with `sig_caught()` checking `/proc/<pid>/status` `SigCgt` so newly spawned `tray-popup` and main `waybar` processes only receive `SIGRTMIN+9` once their signal handlers are registered. Added `SIGKILL` escalation for stalled `tray-popup` exits.
  - **`bin/tray-drawer-toggle`:** Replaced the fixed `0.1s` sleep + blind `pkill -USR1` / `pkill -RTMIN+9` with `SigCgt` readiness waits (`wait_sig_caught`, `signal_popup_usr1`, `signal_bars`). Updated `hide_popup_only()` so `signal_bars` still clears main Waybar's `.open` state if `waybar-tray-open` was `1` even when `tray-popup` was no longer running, while avoiding redundant signals when already closed.
- **Unsafe `pkill -f` matching parent shells:**
  - Anchored `tray-popup` detection (`tray_popup_pids` / `popup_pids`) to `pgrep -u "$ME" -x waybar` plus `/proc/<pid>/cmdline` inspection in `bin/sysmenu`, `bin/tray-drawer-toggle`, and `modules/03-waybar.sh`.
  - Updated `battery-notify` restarts in `modules/01-hyprland.sh`, `modules/05-scripts.sh`, and `lib/common.sh` to `pkill -u "$(id -un)" -f '[l]ocal/bin/battery-notify'`.
- **Installer & startup edge cases:**
  - Guarded empty bash array expansions (`SKIPPED_SECTIONS`, `RUN_LIST`) in `install.sh` under `set -euo pipefail`.
  - Aligned `config/hypr/hyprland.lua` startup reset path (`${XDG_RUNTIME_DIR:-/tmp/sysmenu-$(id -u)}/waybar-tray-open`) with `bin/sysmenu` and `bin/tray-drawer-toggle`.

### Added
- **`CHANGELOG.md`:** Documented architectural guardrails and full change history for future maintainers and AI sessions.

---

## [2026-12-09] — Modular Architecture, Selective Installer & Unified `sysmenu-daemon`

### Added
- **Modular repository structure (`t480trixie-hyprland-modularbestsave/`):** Split installer logic into `install.sh`, `lib/common.sh`, `modules/01-hyprland.sh`–`07-system.sh`, standalone `config/*` files, and `bin/*` scripts.
- **Selective section/component installer:** Added `--only`, `--skip`, `--select`, `--list`, `--remote`, `--repo`, `--branch`, and `--subdir` flags in `install.sh` alongside `run_component()` in `lib/common.sh` (`sysmenu`, `helpers`, `mako`, `kitty`, `fuzzel`, `gtk`, `qt`, `greeter-apply`, `bootsplash`, `firewall`, `sync-appimages`).
- **Unified GTK4 system menus daemon (`bin/sysmenu-daemon`):** Consolidated App Launcher (`Super + D`), Keybind Cheatsheet (`Super + /` / `?` / `F1`), Screenshot Menu (`Super + S`), Power Dock (`Super + X`), MRU `Alt + Tab`, and `TrayBackdropPanel` into one 0%-idle-CPU process with `DesktopCache`, `safe_call` error recovery, FIFO IPC, and Hyprland `.socket2.sock` auto-dismissal.
- **Lifecycle controller & shims:** Added `bin/sysmenu` (`start`, `stop`, `restart`, `restart-ui`, `status`, `logs`, `reload-apps`, `watchdog`), `config/systemd/user/sysmenu.service`, and fast FIFO shims (`bin/power-menu`, `bin/keybinds`, `bin/alttab`, `bin/screenshot`).
- **Maintainer & user documentation:** Added `COMPONENTS.md` (plain-language component handbook), `MODULAR_STRUCTURE.md` (directory map + ASCII `sysmenu` architecture diagram), updated `README.md`, and clarified `mako` vs `sysmenu` supervision.
- **AppImage sync helper (`bin/sync-appimages` / `sync-appimages`):** Watches `~/Applications/*.appimage`, validates ELF/Type 2 AppImage signatures, extracts `.desktop` + icons, and triggers `sysmenu reload-apps`.

### Changed
- **Waybar & tray UX:** Moved `nm-connection-editor` onto the `WIFI` readout (`rounded` default style, `flush` optional), separated tray icons (`udiskie`, `blueman-applet`, `opensnitch-ui`) into `tray-popup.jsonc` triggered by `...`, styled Catppuccin Mocha hover/active glows in `tray-popup.css`, and replaced close buttons with click-anywhere backdrop dismissal.
- **Boot & firewall tooling:** Added `bin/apply-bootsplash` (pure-Python Plymouth generator with Takkun logo and LUKS support), `bin/apply-greeter` (`cage` + `gtkgreet`), and `bin/apply-firewall` (`ufw`, `gufw-wayland`, and Catppuccin Qt5 `OpenSnitch` with `ProcMonitorMethod=proc`).
- **Web companion app (`src/`):** Synced desktop previewer to match the single real config (`rounded` Waybar, tray drawer, live overlays), replaced the broken 10 KB proxy download with verified `Blob`/`fflate` `.zip` archives (`t480trixie-hyprland-development.zip` and `t480trixie-hyprland-code-only.zip`), and added an interactive `--only` command builder.

### Removed
- **Monolithic installer:** Retired `rice-setup-custom.sh` in favor of `install.sh` + `modules/*.sh`.
- **Legacy standalone menu processes & fallbacks:** Removed `power-menu-daemon`, `alttab-daemon`, `tray-backdrop`, and `window-switcher` (automatically cleaned from `~/.local/bin` during upgrades) as well as redundant config fallbacks.
