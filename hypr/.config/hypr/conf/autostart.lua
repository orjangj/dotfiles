local function installed(cmd)
    for dir in os.getenv("PATH"):gmatch("[^:]+") do
        local f = io.open(dir .. "/" .. cmd)
        if f then
            f:close()
            return true
        end
    end
    return false
end

hl.on("hyprland.start", function()
    -- Workaround: Hyprland starts hyprland-session.target itself, but installs it
    -- where systemd never looks, so the copy in ~/.config/systemd/user is started
    -- here (portals need graphical-session.target). Drop this line once fixed:
    -- https://github.com/hyprwm/Hyprland/discussions/16312
    -- Restart, not start: a quick re-login can find the previous session's target
    -- still active.
    hl.exec_cmd("systemctl --user restart hyprland-session.target")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hyprctl setcursor Nordzy-cursors 24")
    hl.exec_cmd("hypridle")
    -- Clipboard history: store each new selection (text and images)
    hl.exec_cmd("wl-paste --watch cliphist store")
    -- Pairing agent; also saves blueman-manager starting it on each open
    if installed("blueman-applet") then
        hl.exec_cmd("blueman-applet")
    end
    -- Wi-Fi/VPN password agent; --indicator for the SNI tray, XEmbed does not work on Wayland
    if installed("nm-applet") then
        hl.exec_cmd("nm-applet --indicator")
    end
end)
