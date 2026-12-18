-- Custom window / layer rules
-- Enable background blur for Kitty (overrides global no_blur = true in hyprland/rules.lua)
hl.window_rule({ match = { class = "^(kitty)$" }, no_blur = false })
-- Increase Kitty inactive opacity by ~10% (from global inactive_opacity 0.9 to 1.0)
hl.window_rule({ match = { class = "^(kitty)$" }, opacity = "1.0 override .7 override" })
