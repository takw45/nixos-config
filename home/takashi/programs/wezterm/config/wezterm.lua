local wezterm = require("wezterm")

-- 起動時は最大化する (niri では効かないので niri 側の window-rule で最大化している)
wezterm.on('gui-startup', function(cmd)
    local _, _, window = wezterm.mux.spawn_window(cmd or {})
    window:gui_window():maximize()
end)

local config = wezterm.config_builder()

config.enable_wayland = true
config.audible_bell = "Disabled"
config.check_for_updates = false
config.scrollback_lines = 20000

require("appearance").apply_to_config(config)
require("shell").apply_to_config(config)
require("keys").apply_to_config(config)

return config
