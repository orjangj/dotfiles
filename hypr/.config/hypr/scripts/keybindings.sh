#!/bin/bash
# rofi list of the Hyprland binds. Enter runs the chosen bind.
#
# Lua binds (Hyprland >= 0.57) carry a description and an opaque dispatcher/arg
# (e.g. "HL.Dispatcher(exec_cmd)", "7"); hyprlang binds usually have no
# description, so fall back to "dispatcher arg".
#
# A bind is run through the table conf/keybindings.lua keeps of its
# dispatchers. Binds made elsewhere (local/*.lua) and mouse binds are listed
# but cannot be run from here.

selected=$(hyprctl binds -j | jq -r '
.[] |
select(.catch_all == false) |
(
  (if (.modmask / 64 | floor) % 2 == 1 then "SUPER+" else "" end) +
  (if (.modmask / 1  | floor) % 2 == 1 then "SHIFT+" else "" end) +
  (if (.modmask / 4  | floor) % 2 == 1 then "CTRL+"  else "" end) +
  (if (.modmask / 8  | floor) % 2 == 1 then "ALT+"   else "" end) +
  (.key | ascii_upcase)
) as $binding |
(if (.description // "") != "" then .description else "\(.dispatcher) \(.arg)" end) as $action |
"\($binding)\t\($action)"
' | rofi -dmenu -i -p "Keybindings" \
    -theme-str 'window { width: 700px; } listview { lines: 20; } element-text { tab-stops: [ 280px ]; }')

# The tab stop puts the actions in a column whatever the font.
binding=${selected%%$'\t'*}
[ -n "$binding" ] || exit 0

# Give the focus time to return from rofi to the window the bind acts on.
sleep 0.1
if ! hyprctl dispatch "require(\"conf.keybindings\").dispatchers[\"$binding\"]" >/dev/null; then
    notify-send "Keybindings" "$binding cannot be run from the menu"
fi
