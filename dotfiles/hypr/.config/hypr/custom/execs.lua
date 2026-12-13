-- Custom autostart / exec commands

-- Apply Rose Pine cursor sequentially, then load dynamic-cursors and reload config
-- so libhyprcursor does not race with dynamic-cursors' async loader at startup.
hl.on("hyprland.start", function ()
    hl.exec_cmd("bash -c 'sleep 1; hyprctl setcursor BreezeX-RosePine-Linux 40 >/dev/null 2>&1; hyprctl setcursor rose-pine-hyprcursor 40 >/dev/null 2>&1; hyprctl plugin load \"" .. HOME .. "/.local/share/hypr-dynamic-cursors/out/dynamic-cursors.so\" >/dev/null 2>&1; sleep 0.5; hyprctl reload >/dev/null 2>&1'")
end)
