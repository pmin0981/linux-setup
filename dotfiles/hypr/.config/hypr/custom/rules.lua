-- Custom window / layer rules
-- Enable background blur for Kitty (overrides global no_blur = true in hyprland/rules.lua)
hl.window_rule({ match = { class = "^(kitty)$" }, no_blur = false })
