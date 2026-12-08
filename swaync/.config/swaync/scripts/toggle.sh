#!/bin/sh
# Control center toggle buttons.
#   toggle.sh <name> get   prints true or false for the button state
#   toggle.sh <name>       applies $SWAYNC_TOGGLE_STATE, set by swaync on click
#
# Each toggle defines get (exit status), on and off.

# tuned-ppd serves the power-profiles-daemon D-Bus API, without powerprofilesctl
ppd() { busctl "$1" net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile ${2:+s "$2"}; }

inhibitor='^systemd-inhibit --what=idle --who=swaync'

case $1 in
wifi)
    get() { [ "$(nmcli radio wifi)" = enabled ]; }
    on() { nmcli radio wifi on; }
    off() { nmcli radio wifi off; }
    ;;
bluetooth)
    get() { bluetoothctl show | grep -q "Powered: yes"; }
    on() { bluetoothctl power on; }
    off() { bluetoothctl power off; }
    ;;
dnd)
    get() { [ "$(swaync-client --get-dnd)" = true ]; }
    on() { swaync-client --dnd-on; }
    off() { swaync-client --dnd-off; }
    ;;
idle)
    # hypridle honours systemd idle inhibitors
    get() { pgrep -f "$inhibitor"; }
    # RTMIN+10 refreshes waybar's custom/idle module now instead of at its next poll;
    # the sleep gives systemd-inhibit time to take the lock
    on() { setsid -f systemd-inhibit --what=idle --who=swaync --why="Control center" sleep infinity; sleep 0.2; pkill -RTMIN+10 waybar; }
    off() { pkill -f "$inhibitor"; pkill -RTMIN+10 waybar; }
    ;;
power-saver | balanced | performance)
    get() { [ "$(ppd get-property)" = "s \"$1\"" ]; }
    on() { ppd set-property "$1"; }
    off() { ppd set-property balanced; }
    ;;
*)
    echo "unknown toggle: $1" >&2
    exit 1
    ;;
esac

if [ "$2" = get ]; then
    if get "$1" >/dev/null 2>&1; then echo true; else echo false; fi
elif [ "$SWAYNC_TOGGLE_STATE" = true ]; then
    on "$1" >/dev/null 2>&1
else
    off "$1" >/dev/null 2>&1
fi
