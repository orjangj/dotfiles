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

s.editor = s.terminal
    .. [[ --title nvim -- ]]
    .. s.shell
    .. [[ -i -c "cd ~/projects/git; cd \$(ls | fzf --no-height --reverse --select-1 --exit-0 --preview 'tree -C {} | head -200'); nvim"]]
s.filemngr = "thunar"
s.todo = s.terminal .. [[ --title todo -- ]] .. s.shell .. [[ -i -c "nvim -c ':cd ~/notes' -c ':edit ~/notes/todo.md'"]]
s.btop = s.terminal .. [[ --title btop -- ]] .. s.shell .. [[ -i -c "btop"]]
s.calculator = s.terminal .. [[ --title qalc -- qalc]]
s.hyprconfig = s.terminal .. [[ --title hyprcfg -- ]] .. s.shell .. [[ -i -c "cd ~/.config/hypr; nvim"]]

s.statusbar_toggle = "killall -SIGUSR1 " .. s.statusbar

s.keybindings = s.terminal .. [[ --title keybindings -- bash -c "$HOME/.config/hypr/scripts/keybindings.sh"]]
s.power_menu = "$HOME/.config/hypr/scripts/power_menu.sh"

return s
