#!/bin/bash
# Waybar module: number of pending dnf upgrades, package names in the tooltip

printf '{"text": "", "class": "checking"}\n'

# dnf check-upgrade exits 100 when upgrades are pending, 0 when none, 1 on error
output=$(dnf check-upgrade --quiet 2>/dev/null)
status=$?
packages=$(grep -E '^[a-zA-Z0-9]' <<< "$output" | awk '{print $1}')
count=$(grep -c . <<< "$packages")

if [[ "$status" -eq 1 ]]; then
    printf '{"text": " ?", "tooltip": "dnf check-upgrade failed", "class": "unsupported"}\n'
    exit
fi

if [[ "$count" -eq 0 ]]; then
    printf '{"text": "", "class": "up-to-date", "alt": "up-to-date"}\n'
    exit
fi

tooltip=$(head -25 <<< "$packages")
if [[ "$count" -gt 25 ]]; then
    tooltip+="\\n... and $((count - 25)) more"
fi
tooltip="${tooltip//$'\n'/\\n}"

printf '{"text": " %d", "tooltip": "%s", "class": "updates-available", "alt": "updates-available"}\n' \
    "$count" "$tooltip"
