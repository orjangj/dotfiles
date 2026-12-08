#!/bin/bash
# Waybar custom/failed module: shows a warning glyph and a count when systemd
# units have failed, and nothing otherwise, which hides the module. The
# tooltip names the units.
#
# It checks both the system manager and your user manager, so it catches a
# failed system service or timer as well as a crashed session service such
# as swaync, hypridle or waybar itself.
#
# Example: hypridle crashes; the glyph shows "1" with the tooltip
# "user: hypridle.service". After `systemctl --user restart hypridle` or
# `systemctl --user reset-failed`, it disappears at the next check.
#
# Waybar runs this every minute.

glyph=$'\U000F0026' # md-alert

units() { # systemctl scope flag ("" or --user), label for the tooltip
    # shellcheck disable=SC2086 # empty $1 must vanish, not become ""
    systemctl $1 --failed --no-legend --plain | awk -v label="$2" '{print label ": " $1}'
}

failed=$( (units "" system; units --user user) | grep -v '^$')

if [[ -n "$failed" ]]; then
    count=$(wc -l <<< "$failed")
    jq -cn --arg text "$glyph $count" --arg units "$failed" \
        '{text: $text, tooltip: $units, class: "failed"}'
else
    printf '{"text": "", "class": "ok"}\n'
fi
