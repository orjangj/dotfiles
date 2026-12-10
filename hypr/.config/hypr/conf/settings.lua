-- Programs and commands referenced by other modules: local s = require("conf.settings")
local s = {}

s.mod = "SUPER"

s.shell = "bash"
s.terminal = "foot"
s.browser = "xdg-open https://"
s.statusbar = "waybar"
s.menu = "rofi -show drun"
s.screenshot = "$HOME/.config/hypr/scripts/screenshot.sh"
-- cliphist lists "id<TAB>text"; rofi shows only the text column
s.clipboard = [[cliphist list | rofi -dmenu -i -p Clipboard -display-columns 2 | cliphist decode | wl-copy]]
s.screenlock = "hyprlock"
s.notifications = "swaync-client --toggle-panel --skip-wait"

-- tinker opens the tmux workspace (nvim, claude, shell) of a repository in
-- ~/projects/git. The fzf picker runs in a floating terminal (window rule
-- "tinker-picker" in conf/window.lua), which then starts the workspace in a
-- normal, tiled terminal and closes.
s.workspace = s.terminal
    .. [[ --app-id tinker-picker -- ]]
    .. s.shell
    .. [[ -c 'repo=$($HOME/.local/bin/tinker --pick); [ -n "$repo" ] && setsid -f ]]
    .. s.terminal
    .. [[ --title tinker -- $HOME/.local/bin/tinker "$repo" >/dev/null 2>&1']]
s.filemngr = "thunar"

s.statusbar_toggle = "killall -SIGUSR1 " .. s.statusbar

s.keybindings = "$HOME/.config/hypr/scripts/keybindings.sh"
s.tools_menu = "$HOME/.config/hypr/scripts/tools_menu.sh"
s.power_menu = "$HOME/.config/hypr/scripts/power_menu.sh"

return s
