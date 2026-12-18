-- Custom keybinds for end4-pC fork
hl.bind("SUPER + I", hl.dsp.global("quickshell:settingsToggle"), {description = "Toggle settings"})

-- Override Super + F to maximize window instead of fullscreen
hl.unbind("SUPER + F")
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
    { description = "Window: Maximize" })
