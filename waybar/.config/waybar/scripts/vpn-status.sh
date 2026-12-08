#!/bin/bash
# Waybar custom/vpn module: shows a VPN glyph while a VPN tunnel is up, and
# nothing otherwise, which hides the module. The tooltip names the tunnels.
#
# It works with any VPN client, because it looks at the network interfaces
# the kernel has, not at a client. A VPN counts as up when an interface of one
# of these kinds is up:
#
#   tun device in tun mode   FortiClient, OpenVPN, openconnect, Tailscale,
#                            most VPN apps
#   wireguard                WireGuard, wg-quick, NetworkManager WireGuard
#   ppp link                 PPTP, L2TP
#   xfrm or vti              route-based IPsec (strongSwan, libreswan)
#
# Example: connecting OpenVPN creates tun0, the glyph appears with the tooltip
# "VPN: tun0"; disconnecting removes tun0 and the glyph disappears.
#
# The script waits for `ip monitor link` events instead of polling, so the
# module changes as soon as a tunnel comes up or goes down.
#
# Limitations:
#
# - Policy-based IPsec creates no interface, so the module does not see it.
#   strongSwan and libreswan default to this unless set up with xfrm or vti
#   interfaces.
# - Every tunnel of these kinds counts, including ones you may not call a VPN,
#   such as Tailscale between your own machines or a ppp mobile modem link.
# - tun devices in tap mode are ignored: libvirt creates them for VMs (vnet0,
#   ...), and counting them would show the glyph whenever a VM runs. A VPN that
#   uses a tap device (OpenVPN with "dev tap", rare) is therefore not shown.

glyph=$'\U000F0582' # md-vpn

tunnels() {
    ip -d -j link show up | jq -r '.[] | select(
        .linkinfo.info_kind == "wireguard"
        or (.linkinfo.info_kind == "tun" and .linkinfo.info_data.type == "tun")
        or .link_type == "ppp"
        or .linkinfo.info_kind == "xfrm"
        or .linkinfo.info_kind == "vti"
    ) | .ifname' | paste -sd ' '
}

status() {
    local names
    names=$(tunnels)
    if [[ -n "$names" ]]; then
        printf '{"text": "%s", "tooltip": "VPN: %s", "class": "connected"}\n' "$glyph" "$names"
    else
        printf '{"text": "", "class": "disconnected"}\n'
    fi
}

status
# One link change can print several lines; each reprints the current state
ip monitor link | while read -r _; do
    status
done
