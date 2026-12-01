#!/bin/bash

entries=" Lock\n⇠ Logout\n⏾ Suspend\n Reboot\n⏻ Shutdown"

selected=$(echo -e "$entries" | wofi -p "Power Menu" --width 270 --height 270 --dmenu --cache-file /dev/null --insensitive | awk '{print tolower($2)}')

case $selected in
  lock)
    hyprlock ;;
  logout)
    # Stop session services (portals) with the session: Hyprland does not stop
    # the target on exit yet (https://github.com/hyprwm/Hyprland/pull/17098)
    systemctl --user stop hyprland-session.target
    hyprctl dispatch 'hl.dsp.exit()' ;;
  suspend)
    exec systemctl suspend ;;
  reboot)
    exec systemctl reboot ;;
  shutdown)
    exec systemctl poweroff ;;
esac
