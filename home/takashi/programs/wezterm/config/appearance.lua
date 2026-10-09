local wezterm = require("wezterm")

local apperance = {}

function apperance.apply_to_config(config)
    -- 背景透過
    config.window_background_opacity = 0.75
    config.color_scheme = 'Catppuccin Mocha'

    config.window_decorations = "NONE"
    config.hide_tab_bar_if_only_one_tab = true
    config.use_fancy_tab_bar = false

    config.window_padding = {
        left = 6,
        right = 6,
        top = 6,
        bottom = 45,
    }

    config.font = wezterm.font("Hackgen Console NF")
    config.font_size = 14.0
    config.line_height = 1.05
    config.cursor_thickness = "2pt"
    config.adjust_window_size_when_changing_font_size = false
    config.animation_fps = 60
end

return apperance
