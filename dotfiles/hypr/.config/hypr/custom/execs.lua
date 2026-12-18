-- Custom autostart / exec commands

-- Apply ArchCursorComplete (size 48), then load dynamic-cursors and reload config
hl.on("hyprland.start", function ()
    hl.exec_cmd("bash -c 'sleep 1; hyprctl setcursor ArchCursorComplete 48 >/dev/null 2>&1; hyprctl plugin load \"" .. HOME .. "/.local/share/hypr-dynamic-cursors/out/dynamic-cursors.so\" >/dev/null 2>&1; sleep 0.5; hyprctl reload >/dev/null 2>&1'")
end)
