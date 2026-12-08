#!/bin/bash
# Waybar custom/idle module: shows a coffee cup while something keeps the
# screen from locking and blanking, and nothing otherwise, which hides the
# module. The tooltip names who holds the lock and why.
#
# hypridle locks the screen and turns it off only while nothing blocks idle.
# The main case is the "idle" toggle in the swaync control center, which holds
# a systemd-inhibit lock until switched off. Forgotten, it keeps the laptop
# awake and unlocked; this module makes it visible. Clicking the module
# switches the swaync toggle off.
#
# Example: switching on the swaync idle toggle shows the cup with the tooltip
# "swaync: Control center"; switching it off hides the cup within 5 seconds.
#
# The module counts every logind inhibitor that blocks idle, whoever holds
# it, so a video player or a script using systemd-inhibit shows up too.
#
# Limitation: apps can also block idle through Wayland's idle-inhibit
# protocol, which hypridle honours as well. Browsers do this during fullscreen
# video. Those locks never reach logind, so the module does not show them;
# they end with the video.
#
# logind sends no change signal for inhibitors, so waybar runs this script
# every 5 seconds (interval in modules.jsonc).

glyph=$'\U000F0176' # md-coffee

busctl --json=short call org.freedesktop.login1 /org/freedesktop/login1 \
    org.freedesktop.login1.Manager ListInhibitors |
    jq -c --arg glyph "$glyph" '
        # Each entry: [what, who, why, mode, uid, pid]; what is colon-separated
        [.data[0][] | select((.[0] | split(":") | index("idle")) and .[3] == "block")
            | "\(.[1]): \(.[2])"]
        | if length > 0
          then {text: $glyph, tooltip: join("\n"), class: "inhibited"}
          else {text: "", class: "idle"}
          end'
