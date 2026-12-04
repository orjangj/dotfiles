hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- newt TUIs (nmtui) default to a blue screen with gray dialogs; names map to foot's Nord palette
hl.env("NEWT_COLORS", table.concat({
    "root=white,default", "roottext=white,default", "helpline=white,default",
    "window=white,default", "border=cyan,default", "title=cyan,default", "shadow=default,default",
    "label=white,default", "textbox=white,default", "acttextbox=black,cyan",
    "entry=white,gray", "disentry=gray,default",
    "listbox=white,default", "actlistbox=black,cyan", "sellistbox=black,blue", "actsellistbox=black,cyan",
    "checkbox=white,default", "actcheckbox=black,cyan",
    "button=black,blue", "actbutton=black,cyan", "compactbutton=white,default",
    "emptyscale=,gray", "fullscale=,cyan",
}, ";"))
