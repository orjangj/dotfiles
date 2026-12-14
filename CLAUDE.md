# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal configs for a Fedora + Hyprland workstation, managed with GNU Stow. `README.md` describes the layout,
install and daily use.

Each top-level directory is a stow package that mirrors the paths under `$HOME`: `hypr/.config/hypr/hyprland.lua`
is linked to `~/.config/hypr/hyprland.lua`. `.stowrc` sets `--target=~` and `--no-folding`, so every tracked file
is a symlink of its own and directories stay real.

- Edit files in the repo. The path under `$HOME` is a link to the same file.
- After adding, moving or removing a file, run `stow -R <pkg>` in the repo root. `config check`
  (`bin/.local/bin/config`) lists broken links and conflicts.
- Machine-local files live next to the links and are not tracked: `~/.config/hypr/local/*`, `~/.config/tinker/*`,
  `~/.config/bash/50-local.bash`.
- Commits go straight to `master`, one per topic.
- There are no build or test steps. Run `shellcheck` on changed shell scripts.

## Hyprland (`hypr/.config/hypr`)

The paths in this section are relative to `hypr/.config/hypr`.

The config is Lua (`hyprland.lua` + `conf/*.lua` + `local/*.lua`). It requires Hyprland >= 0.57, which no longer
reads `hyprland.conf`. Changes take effect by reloading the compositor.

### Applying Changes

```bash
Hyprland --verify-config --config ~/.config/hypr/hyprland.lua  # Check for errors without starting
hyprctl reload                      # Reload hyprland.lua and all required modules
hyprctl configerrors                # Show errors from the running config
hyprctl dispatch 'hl.dsp.exit()'    # dispatch takes a Lua expression (hl.dsp.*)
```

Scripts in `scripts/` are plain shell scripts with no dependencies to install.

### Architecture

`hyprland.lua` is the entry point. It loads the modules in `conf/` with `require("conf.<name>")`, then every
`local/*.lua` (machine-local overrides, alphabetical, loaded last). `local/README.md` documents that directory.

`conf/settings.lua` and `conf/colors.lua` return tables; other modules use them with
`local s = require("conf.settings")` / `local c = require("conf.colors")`.

### Key Settings (conf/settings.lua)

- `s.mod` — modifier key (SUPER)
- `s.terminal` — `foot`
- `s.workspace` — `tinker --pick` in a floating terminal (`fzf` project selection from `~/projects/git` and the
  directories in `~/.config/tinker/projects`), then `tinker <repo>` in a tiled terminal: the repo's tmux workspace
  (nvim, claude, shell). `tinker` is `bin/.local/bin/tinker` in the repo root
- `s.browser`, `s.menu`, `s.tools_menu`, `s.screenlock` — application/script shortcuts

### Modular Config Responsibilities

| File | Purpose |
|------|---------|
| `conf/keybindings.lua` | All keyboard/mouse shortcuts; every bind has a `description` (shown by `scripts/keybindings.sh`) |
| `conf/window.lua` | Border colors, gaps, and window rules (sizes are expressions, e.g. `monitor_w*0.8 monitor_h*0.8`) |
| `conf/autostart.lua` | Programs launched on `hyprland.start` |
| `conf/input.lua` | Keyboard (US/NO layouts, caps→esc), mouse, touchpad |
| `conf/monitor.lua` | Display resolution and positioning |
| `conf/environment.lua` | Env vars (Wayland flags, NVIDIA, cursor size) |
| `conf/misc.lua` | One-off Hyprland toggles |
| `conf/animation.lua`, `conf/decoration.lua`, `conf/cursor.lua`, `conf/layout.lua` | Look and feel, master layout |

### Scripts

- `scripts/power_menu.sh` — `rofi` menu for lock/logout/suspend/reboot/shutdown
- `scripts/tools_menu.sh` — `rofi` menu for rarely used tools (`SUPER+T`): btop, calculator, network, bluetooth,
  volume, VMs, keybindings. A machine adds its own entries in `local/tools`, one `Label|command` per line
- `scripts/vm_menu.sh` — `rofi` menu to start/stop quickemu VMs (swaync panel VM button)
- `scripts/keybindings.sh` — `rofi` list of binds from `hyprctl binds -j` (binding + description); Enter runs the
  bind through the `dispatchers` table that `conf/keybindings.lua` returns
- `scripts/hyprlock_battery_status.sh` — outputs battery string for `hyprlock` display (returns empty on desktop)

### Lock Screen & Idle

- `hypridle.conf` — locks at 3 min idle, turns off displays at 4 min; suspend is commented out (NVIDIA
  incompatibility)
- `hyprlock.conf` — Nord-themed lock screen; battery status is refreshed every 5 seconds via
  `hyprlock_battery_status.sh`

hyprpaper, hyprlock and hypridle still use the hyprlang (`.conf`) format. `hyprpaper.conf` picks a random wallpaper
from `~/.local/share/backgrounds/wallpapers/nord/` at startup.

### Color Theme

Nord palette is used consistently throughout (`conf/colors.lua`). Key values:
- Background: `#2e3440` / `#3b4252`
- Foreground/text: `#eceff4`
- Accent (borders): `rgb(88c0d0)` → `rgb(4c566a)` gradient at 45°
- Shadow: `0xee1a1a1a`

### Window Rules

Defined in `conf/window.lua`. Currently floating: `btop`, `nmtui` (foot titles), Qalculate!, the `tinker` picker
(foot app-id `tinker-picker`), Volume Control, file dialogs, update windows, VNC. QEMU and virt-viewer windows go to
workspace 4, Slack to workspace 3.

## Waybar (`waybar/.config/waybar`)

The GTK theme (Nordic) styles widgets by class. `warning` is a GTK style class, so a module in that state gets the
theme's background fill unless `style.css` resets it. Reload with `killall -SIGUSR2 waybar`.
