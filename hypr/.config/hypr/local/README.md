# local/ — machine-local Hyprland config

This directory holds config for one machine only: work tools, a desk's monitor
layout, host-specific autostarts. Only this README is tracked in dotfiles. The
other files exist on the machine that needs them and nowhere else, so back them
up yourself if they matter.

## Lua files

`hyprland.lua` runs every `local/*.lua` in alphabetical order, after the modules
in `conf/`. A setting made here therefore overrides the tracked one. An empty
directory is fine.

Each file is plain Hyprland Lua and can use the tracked settings and colors:

```lua
-- local/work.lua
local s = require("conf.settings")

-- Float the VPN client's dialog.
hl.window_rule({ name = "forticlient", match = { class = "^FortiClient$" }, float = true })

-- A bind that only makes sense on this machine.
hl.bind(s.mod .. " + R", hl.dsp.exec_cmd("remmina"), { description = "Remote desktop" })
```

A bind made here shows in the keybindings list of the tools menu, but cannot be
run from it. Only the binds in `conf/keybindings.lua` can.

Run `hyprctl reload` after a change, then `hyprctl configerrors`.

## Tools menu entries

`scripts/tools_menu.sh` (`SUPER+T`) adds the entries it finds in `local/tools`
to its own. The file has one entry per line, a label and a command separated by
`|`:

```
Serial monitor|$HOME/.config/hypr/local/serial_menu.sh
```

The command runs through `sh -c`, so `$HOME` is expanded. The menu reads the
file each time it opens. Without the file it shows only the tracked entries.

## Other files

Scripts that a local bind or menu entry starts can live here too, like
`serial_menu.sh` above. Hyprland only loads files ending in `.lua`.
