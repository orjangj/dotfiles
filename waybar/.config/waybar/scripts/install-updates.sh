#!/bin/bash

# --refresh: the bar's check runs as the user, with its own dnf cache. Root's
# cache can be older and miss the upgrades the bar counted
cmd="sudo dnf upgrade --refresh"

run_in_terminal() {
    if command -v foot &>/dev/null; then
        foot -T "System Update" bash -c "echo ':: System Update'; echo 'Running: $1'; echo; $1; echo; read -rp 'Press Enter to close...'"
    elif command -v kitty &>/dev/null; then
        kitty -T "System Update" bash -c "echo ':: System Update'; echo 'Running: $1'; echo; $1; echo; read -rp 'Press Enter to close...'"
    else
        notify-send -u critical "Updates" "No supported terminal found (install foot or kitty)"
        exit 1
    fi
}

run_in_terminal "$cmd"

pkill -RTMIN+8 waybar
pkill -RTMIN+11 waybar
