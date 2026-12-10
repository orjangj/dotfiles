#!/bin/bash
# rofi menu of tools that are not used often enough for a key of their own.
# The foot titles match the floating window rules in conf/window.lua.
#
# A machine can add entries of its own in ~/.config/hypr/local/tools, one per
# line as "Label|command":
#
#   Serial monitor|$HOME/.config/hypr/local/serial_menu.sh

scripts="$HOME/.config/hypr/scripts"
local_tools="$HOME/.config/hypr/local/tools"

tools=(
    "Todo|foot --title todo -- bash -i -c \"nvim -c ':cd ~/notes' -c ':edit ~/notes/todo.md'\""
    "Notes|foot --title notes -- bash -i -c 'cd ~/notes && nvim'"
    "System monitor|foot --title btop -- bash -i -c btop"
    "Calculator|qalculate-gtk"
    # nmtui centers its dialog once; start it after the float rule has resized the window
    "Network|foot --title nmtui -- sh -c 'sleep 0.2; exec nmtui'"
    "Bluetooth|blueman-manager"
    "Volume|pavucontrol"
    "Virtual machines|$scripts/vm_menu.sh"
    "Keybindings|$scripts/keybindings.sh"
)
if [ -f "$local_tools" ]; then
    while IFS= read -r line; do
        case $line in
        *"|"*) tools+=("$line") ;;
        esac
    done <"$local_tools"
fi

selected=$(printf '%s\n' "${tools[@]%%|*}" |
    rofi -dmenu -i -p "Tools" -theme-str "window { width: 270px; } listview { lines: ${#tools[@]}; }")

for tool in "${tools[@]}"; do
    if [ "${tool%%|*}" = "$selected" ]; then
        exec sh -c "${tool#*|}"
    fi
done
