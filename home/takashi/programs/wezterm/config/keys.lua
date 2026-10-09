local wezterm = require("wezterm")
local act = wezterm.action

local keys = {}

function keys.apply_to_config(config)
    config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

    config.keys = {
        { key = "Enter", mods = "ALT",    action = act.ToggleFullScreen },
        -- 新しいタブでは fastfetch を実行しない
        { key = "t",     mods = "LEADER", action = act.SpawnCommandInNewTab({ args = { "zsh", "-l" } }) },
        { key = "w",     mods = "LEADER", action = act.CloseCurrentTab({ confirm = true }) },
        { key = "+",     mods = "CTRL",   action = act.IncreaseFontSize },
        { key = "-",     mods = "CTRL",   action = act.DecreaseFontSize },
        { key = "0",     mods = "CTRL",   action = act.ResetFontSize },
        { key = "1",     mods = "LEADER", action = act.SendString("zellij --layout terminal-ide\n") },
        { key = "2",     mods = "LEADER", action = act.SendString("zellij\n") },
    }
end

return keys
