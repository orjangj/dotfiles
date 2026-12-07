#!/bin/bash
# Screenshot into swappy (annotate, then save or copy)
#   screenshot.sh output   focused monitor
#   screenshot.sh region   area picked with slurp
#   screenshot.sh window   active window

case "$1" in
    output)
        grim -o "$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')" - | swappy -f -
        ;;
    region)
        geometry=$(slurp) || exit # Esc cancels
        grim -g "$geometry" - | swappy -f -
        ;;
    window)
        grim -g "$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')" - | swappy -f -
        ;;
    *)
        echo "usage: $0 output|region|window" >&2
        exit 2
        ;;
esac
