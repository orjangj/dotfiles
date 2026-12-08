#!/bin/bash
# Waybar custom/reboot module: shows a restart glyph after an update that
# only takes effect on reboot, and nothing otherwise, which hides the module.
# The tooltip lists the updated packages.
#
# dnf decides: `dnf needs-restarting -r` compares the install time of core
# packages (kernel, glibc, systemd, dbus, the NVIDIA kmod, ...) with the boot
# time, and exits 1 when one is newer.
#
# Example: `dnf upgrade` installs kernel 7.3.9 while 7.3.8 runs; the glyph
# appears with the tooltip "kernel-core". After the reboot it is gone.
#
# Waybar runs this every hour, and install-updates.sh signals it (RTMIN+11)
# after an upgrade, so the glyph shows up right away. The check needs only the
# rpm database, so all repos are disabled: it takes half a second, and a repo
# without a local cache cannot make it fail.

glyph=$'\U000F0453' # md-restart

# dnf also exits 1 on errors, so match the verdict instead of the exit status
output=$(dnf -q --disablerepo='*' needs-restarting -r 2>/dev/null)

if grep -q 'Reboot is required' <<< "$output"; then
    # dnf lists the packages as "  * name" lines
    packages=$(sed -n 's/^ *\* //p' <<< "$output" | paste -sd ',' | sed 's/,/, /g')
    jq -cn --arg glyph "$glyph" --arg packages "$packages" \
        '{text: $glyph, tooltip: "Reboot to apply: \($packages)", class: "needed"}'
else
    printf '{"text": "", "class": "not-needed"}\n'
fi
