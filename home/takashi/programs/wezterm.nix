{ pkgs, ... }:
let
  # ウィンドウは 80x24 で開いてから niri に最大化されるので、リサイズ (SIGWINCH) を最大 1 秒待ってから fastfetch を実行する
  # (すぐ実行すると 80 桁で描画されて右側が切れる)
  fastfetchAfterResize = pkgs.writeShellScript "fastfetch-after-resize" ''
    resized=0
    trap 'resized=1' WINCH
    for _ in $(seq 20); do
      [ "$resized" = 1 ] && break
      sleep 0.05
    done
    # 連続でリサイズが来ることがあるので少しだけ落ち着くのを待つ
    sleep 0.05
    fastfetch
  '';
in
{
  # wezterm 本体は modules/nixos/workstation.nix で導入済み
  xdg.configFile."wezterm/wezterm.lua".text = ''
local wezterm = require("wezterm")

-- 起動時は最大化する (niri では効かないので niri 側の window-rule で最大化している)
wezterm.on('gui-startup', function(cmd)
    local _, _, window = wezterm.mux.spawn_window(cmd or {})
    window:gui_window():maximize()
end)

local config = wezterm.config_builder()

-- 背景透過
config.window_background_opacity = 0.75

config.enable_wayland = true
config.audible_bell = "Disabled"
config.check_for_updates = false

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
config.scrollback_lines = 20000
config.adjust_window_size_when_changing_font_size = false
config.animation_fps = 60

-- OSで設定を分ける
if wezterm.target_triple == "x86_64-pc-windows-msvc" then
    config.default_prog = { 'pwsh.exe' }
else
    -- 既存プロセス経由で開いたウィンドウでは gui-startup が呼ばれないので、ここで fastfetch を実行する
    config.default_prog = { "zsh", "-lc", "${fastfetchAfterResize}; exec zsh -l" }
end
config.color_scheme = 'Catppuccin Mocha (Gogh)'


config.leader = {
  key = "a",
  mods = "CTRL",
  timeout_milliseconds = 1000,
}

config.keys = {
  {
    key = "Enter",
    mods = "ALT",
    action = wezterm.action.ToggleFullScreen,
  },
  {
    key = "t",
    mods = "LEADER",
    -- 新しいタブでは fastfetch を実行しない
    action = wezterm.action.SpawnCommandInNewTab({ args = { "zsh", "-l" } }),
  },
  {
    key = "w",
    mods = "LEADER",
    action = wezterm.action.CloseCurrentTab({ confirm = true }),
  },
  {
    key = "+",
    mods = "CTRL",
    action = wezterm.action.IncreaseFontSize,
  },
  {
    key = "-",
    mods = "CTRL",
    action = wezterm.action.DecreaseFontSize,
  },
  {
    key = "0",
    mods = "CTRL",
    action = wezterm.action.ResetFontSize,
  },
  {
    key = "1",
    mods = "LEADER",
    action = wezterm.action.SendString("zellij --layout terminal-ide\n"),
  },
  {
    key = "2",
    mods = "LEADER",
    action = wezterm.action.SendString("zellij\n"),
  },
}

return config
  '';
}
