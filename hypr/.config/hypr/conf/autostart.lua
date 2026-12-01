local s = require("conf.settings")

hl.on("hyprland.start", function()
    -- Workaround: Hyprland starts hyprland-session.target itself, but installs it
    -- where systemd never looks, so the copy in ~/.config/systemd/user is started
    -- here (portals need graphical-session.target). Drop this line once fixed:
    -- https://github.com/hyprwm/Hyprland/discussions/16312
    -- Restart, not start: a quick re-login can find the previous session's target
    -- still active.
    hl.exec_cmd("systemctl --user restart hyprland-session.target")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("dunst")
    hl.exec_cmd(s.statusbar)
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hyprctl setcursor Nordzy-cursors 24")
    hl.exec_cmd("hypridle")
end)
