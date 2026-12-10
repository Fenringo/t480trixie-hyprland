# AI & Maintainer Guardrails

Read this file at the start of any new maintenance or coding session before editing scripts, Waybar configs, Hyprland rules, or `sysmenu`. When a bug or regression is discovered, **append it to the Mistake Log at the bottom** so future sessions do not repeat it.

---

## Non-Negotiable Codebase Rules

### 1. Waybar Signals & Restarts
- **Never send `SIGRTMIN+9` or `SIGUSR1` blindly to `waybar`.**
  On Linux, both signals have a default action of **Terminate** until `waybar` finishes GTK initialization and registers its signal handlers.
  - Always check `/proc/<pid>/status` (`SigCgt` hex mask via `sig_caught`) before sending `SIGRTMIN+9` or `SIGUSR1`.
  - When restarting Waybar (`modules/03-waybar.sh`), close open overlays *before* stopping old Waybar instances, pre-seed `waybar-tray-open` to `0`, escalate to `SIGKILL` if old `waybar` hangs past 1s, and launch both bars with `nohup setsid`.
- **Never match `tray-popup` with bare `pkill -f`.**
  Match `pgrep -u "$ME" -x waybar` first (process `comm == waybar`) and filter `/proc/<pid>/cmdline` for `tray-popup.jsonc`. Unanchored `pkill -f` strings can accidentally kill parent shells (`bash -c`, `install.sh`) whose command line references `waybar/tray-popup.jsonc`.
- **Use bracketed `pkill -f` patterns for background helpers.**
  Always match `[l]ocal/bin/battery-notify` with `-u "$(id -un)"` so `pkill -f` never hits the invoking shell.

### 2. Daemon Separation (`sysmenu-daemon` vs `mako` vs `tray-popup`)
- **`bin/sysmenu-daemon`** only manages the **7 preloaded GTK4 + `gtk4-layer-shell` overlays**:
  1. `LauncherPanel` (`Super + D`)
  2. `ClipboardPanel` (`Super + V`)
  3. `KeybindsPanel` (`Super + /`, `?`, `F1`)
  4. `ScreenshotPanel` (`Super + S`)
  5. `PowerPanel` (`Super + X`)
  6. `AltTabPanel` (`Alt + Tab`)
  7. `TrayBackdropPanel` (fullscreen `0.01`-alpha click-to-dismiss backdrop behind the tray drawer)
- **Notifications and hardware OSDs are rendered by `mako`**, not `sysmenu-daemon`.
  Desktop binds (`Super + N`, `Super + Shift + N`) call `makoctl` directly, and `bin/osd` uses `notify-send`.
- **`bin/sysmenu`** is the supervisor CLI (`start`, `stop`, `restart`, `restart-ui`, `status`, `logs`) managing `sysmenu-daemon`, `mako`, and Waybar's `tray-popup` together cleanly without disturbing user app windows.

### 3. Hyprland 0.55 Native Lua Syntax
- `config/hypr/hyprland.lua` uses Hyprland 0.55 native Lua (`hl.config`, `hl.bind`, `hl.define_submap`, `hl.dsp.*`).
- Any shell script calling `hyprctl dispatch` (such as `bin/sysmenu` `reset_submap()`) must also use Lua syntax: `hyprctl dispatch 'hl.dsp.submap("reset")'`. Never reintroduce legacy `hyprland.conf` dispatcher strings.

### 4. Modular Installer & Bash Safety
- `rice-setup-custom.sh` is **retired**. All installation changes go into `install.sh`, `lib/common.sh`, `modules/01–07*.sh`, `config/*`, and `bin/*`. Do not re-add redundant monolithic fallbacks or bloat.
- Every script uses `set -euo pipefail`. Guard empty array expansions cleanly (`${arr[@]+"${arr[@]}"}`) and keep `$XDG_RUNTIME_DIR` fallback paths consistent (`${XDG_RUNTIME_DIR:-/tmp/sysmenu-$(id -u)}`).

### 5. Intentional Desktop UX Choices (Do Not "Fix" These)
- Default Waybar style is floating **`rounded`** (`flush` is optional via prompt or `WAYBAR_STYLE=flush`).
- NetworkManager UI is attached to the **`WIFI` text readout** (`nm-connection-editor`); do not add `nm-applet` back to the tray.
- The `...` tray popup intentionally has **no close (`X`) button**. Dismissing happens by clicking anywhere outside via `TrayBackdropPanel`, clicking `...` again, or switching workspace/window focus (`.socket2.sock`).
- **System menus (`sysmenu-daemon`) support `glass` (default) and `original` via `MENU_STYLE` / `~/.config/sysmenu/style` (`sysmenu style`).** Keep `glass` borderless frosted translucent (`border: none`, `~0.52–0.55` background alpha + Hyprland `blur = true`, `ignore_alpha = 0.45`) so it contrasts with bordered normal windows, while keeping `CSS_ORIGINAL_OVERRIDES` intact for `original`.

### 6. Boot Login Greeter (`t480-greeter` + `cage` + `gtkgreet` Fallback)
- **`config/greetd/t480-greeter`** provides the unified `User` + `Password` + `Session` card via `greetd-ipc` (`GREETD_SOCK`). Do **not** revert `launch-greeter` back to bare `gtkgreet` alone—upstream `gtkgreet` forces sequential `User` -> `Password` prompts across two separate screens and renders tiny under `cage` at `1.0x` on 1080p unless CSS/layout compensates.
- Always preserve the `gtkgreet` fallback branch in `config/greetd/launch-greeter` (only triggered on non-zero exit or missing GTK4) so a Python/GTK regression can never lock out VT1 boot login.
- Size greeter cards explicitly for **`1920x1080` at `1.0x` scale** (`cage` does not apply Hyprland's `1.25` monitor scale): keep card width `>= 520px`, clock `>= 64px`, and inputs `>= 42px` tall.
- **`cage` has no blur shader & Debian 13 GTK 4.18 lacks CSS `backdrop-filter: blur()`.** Keep `FrostedCardGlass` (`Gsk` `push_blur` + `push_rounded_clip` behind `box.greeter-card` inside `card_shell` with `set_measure_overlay(card, True)`) for the borderless frosted-glass card, with `MENU_STYLE` synced to `/etc/greetd/style` via `apply-greeter`, and keep the bottom gray caption removed.

---

## Mistake Log (Append New Lessons Here)

Add an entry whenever a subtle bug or regression happens so future sessions can spot it immediately.

### 2026-12-09 — Signaling `waybar` Too Early Kills Newly Launched Bars
- **What happened:** Running the modular installer (`modules/03-waybar.sh` / `modules/05-scripts.sh`) or `sysmenu restart` caused main `waybar` and/or `tray-popup` to exit immediately.
- **Root cause:** `sysmenu close` (`tray-drawer-toggle close-quiet`) and `restart_tray_popup` executed `pkill -u "$ME" -RTMIN+9 -x waybar` milliseconds after launching `waybar` in the background. Before Waybar finishes initializing GTK and registering `"signal": 9`, `SIGRTMIN+9` terminates the process.
- **Rule added:** Always check `SigCgt` via `/proc/<pid>/status` before sending `SIGRTMIN+9` or `SIGUSR1`, and close overlays *before* restarting Waybar.

### 2026-12-09 — Unanchored `pkill -f` Killed Calling Shell Subprocesses
- **What happened:** Using `pkill -f 'waybar/tray-popup\.jsonc'` inside a test/subshell whose command line referenced that path terminated the calling shell (`exit 143`).
- **Root cause:** `pkill -f` matches against the full command string of all processes owned by the user, including parent shells running inline scripts.
- **Rule added:** Always restrict lookups with `pgrep -u "$ME" -x waybar` first and verify `tray-popup.jsonc` inside `/proc/<pid>/cmdline`.

### 2026-12-09 — Empty Bash Arrays & Runtime Fallback Path Drift
- **What happened:** Iterating unguarded empty arrays (`"${SKIPPED_SECTIONS[@]}"`, `"${RUN_LIST[@]}"`) risks `unbound variable` under `set -u` in older Bash builds, and `hyprland.lua` used `${XDG_RUNTIME_DIR:-/tmp}` while scripts used `${XDG_RUNTIME_DIR:-/tmp/sysmenu-$(id -u)}`.
- **Rule added:** Guard empty array expansions (`${arr[@]+"${arr[@]}"}`) and use identical runtime directory fallback paths everywhere.

### 2026-12-09 — `gtkgreet` Sequential Prompts & `1.0x` `cage` Scaling on 1080p
- **What happened:** On real `1920x1080` hardware under `cage`, `gtkgreet` rendered a small card (`360px`, `13px` font), pushed slightly off-center, and split `User` + `Password` across two separate sequential screens instead of matching the unified preview card.
- **Root cause:** Upstream `gtkgreet` C code only creates one `#input-field` and swaps it mid-PAM (`User:` -> `Password:`), while `cage` renders at `1.0x` scale rather than Hyprland's `1.25x` monitor scale.
- **Rule added:** Use the GTK4 `t480-greeter` IPC client inside a centered `Gtk.Overlay` sized for `1920x1080` (`540px` card, `68px` clock, `44px` controls) with `gtkgreet` kept purely as a safe fallback.

### 2026-12-09 — Missing `blur = true` on `gtk4-layer-shell` Rules
- **What happened:** Lowering `sysmenu-daemon` card alpha alone didn't blur behind system menus, and enabling layer blur without `ignore_alpha` blurs the entire fullscreen `.sm-backdrop` dim layer.
- **Root cause:** Hyprland skips blur on `layer_rule` surfaces unless `blur = true` is explicitly set per namespace, and `ignore_alpha` must sit between `.sm-backdrop` (`0.22`) and the card (`0.52–0.55`).
- **Rule added:** Always pair translucent `sysmenu-*` cards (`~0.52–0.55`) with `blur = true, ignore_alpha = 0.45` in `hyprland.lua` (never blur `sysmenu-tray-backdrop`).

### 2026-12-09 — `cage` Has No Layer Blur & GTK 4.18 Lacks CSS `backdrop-filter`
- **What happened:** Lowering `box.greeter-card` CSS opacity in `greeter.css` alone would leave a sharp dark tint under `cage` without frosted blur because `cage` is a minimal kiosk compositor and GTK 4.18 does not support `backdrop-filter: blur(...)`. Also, placing a custom widget directly in `Gtk.Overlay.add_overlay` without `set_measure_overlay(card, True)` can collapse card sizing.
- **Root cause:** Compositor-side blur is Hyprland-only (`layer_rule`), not available in `cage`, whereas GTK4 `Gtk.Snapshot.push_blur` renders GPU blur natively inside the widget tree.
- **Rule added:** Use `FrostedCardGlass(Gtk.Widget)` as the measured child behind `card` (`card_shell.set_measure_overlay(card, True)`) using `compute_bounds(root_overlay)` + `push_rounded_clip()` + `push_blur(28.0)` over the loaded wallpaper `Gdk.Texture`.

### 2026-12-09 — `sysmenu` Style Regex & `Gtk.PropagationPhase.CAPTURE` Key Handling
- **What happened / avoided:** Adding a new visible `sysmenu-*` overlay (`ClipboardPanel` / `sysmenu-clipboard`) requires updating BOTH `hyprland.lua` layer rules and `bin/sysmenu`'s `set_menu_style()` namespace regex (`sysmenu-(power|launcher|clipboard|keybinds|screenshot|alttab)`), otherwise `sysmenu style original|glass` misses the new panel's blur flag. Also, `_SearchPanelBase` attaches key handling at `Gtk.PropagationPhase.CAPTURE`, so trapping bare `Delete` unconditionally would block forward-delete while editing inside the search `Gtk.Entry`.
- **Rule added:** Keep `set_menu_style()` regex in `bin/sysmenu` synced with every `sysmenu-*` namespace in `hyprland.lua`, and gate `Delete` in `_SearchPanelBase` subclasses on `Ctrl` (or cursor at end of text).

### 2026-12-09 — Logout `StartLimitBurst` Lockup, `Type=simple` Silent No-Op & Watchdog `set -u` Crash
- **What happened:** After logging out (`Super + X` -> `Log out` or `hl.dsp.exit()`), returning via `greetd` left `sysmenu` unresponsive or dead on re-login.
- **Root cause:** (1) Exiting Hyprland without tearing down `systemd --user`'s `graphical-session.target` closed the Wayland display out from under GTK4 before `PowerPanel`'s delayed exit ran, crashing `sysmenu-daemon` non-zero and leaving stale runtime files while `Restart=on-failure` rapidly hit `StartLimitBurst=5` (`start-limit-hit`) at `greetd`; (2) `bin/sysmenu`'s `start_daemon_only()` trusted `systemctl --user start sysmenu.service && return 0` on a `Type=simple` unit without checking `sysmenu.session` or `wait_for_fifo` (so the watchdog fallback was dead code and stale-session units passed silently); (3) concurrent `sysmenu start` calls from `hyprland.lua`, `tray-drawer-toggle`, and rapid keybinds could kill each other mid-startup; and (4) `run_watchdog()` expanded empty `kept=()` under `set -euo pipefail`.
- **Rule added:** Always guard `sysmenu.service` with a Wayland socket `ExecCondition=`, shut down FIFO/session cleanly (`exit 0`) on logout or `.socket2.sock` EOF, serialize startup with `sysmenu-start.lock`, verify `$XDG_RUNTIME_DIR/sysmenu.session` (`WAYLAND_DISPLAY` + `HYPRLAND_INSTANCE_SIGNATURE`) in both `bin/sysmenu` and every client shim (`clipboard`, `power-menu`, `keybinds`, `alttab`, `screenshot`, `tray-drawer-toggle`), use `systemctl --user reset-failed` + `restart` + `wait_for_fifo`, and guard every Bash array expansion with `${arr[@]+"${arr[@]}"}`.

<!--
Template for future sessions:
### YYYY-MM-DD — Short Description of Mistake
- **What happened:** ...
- **Root cause:** ...
- **Rule added:** ...
-->
