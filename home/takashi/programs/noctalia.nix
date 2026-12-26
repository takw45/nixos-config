{ config, lib, ... }:
let
  wallpaperDir = "${config.home.homeDirectory}/Pictures/wallpapers";

  # ロック画面のログインボックス (2560x1440 の外部モニター用)
  loginBox = output: {
    type = "login_box";
    inherit output;
    box_height = 196.0;
    box_width = 810.0;
    cx = 1280.0;
    cy = 1258.0;
    placement_height = 1440.0;
    placement_width = 2560.0;
    rotation = 0.0;
    settings = {
      background_color = "surface_container";
      background_opacity = 0.88;
      background_radius = 12.0;
      center_password_text = false;
      input_opacity = 1.0;
      input_radius = 6.0;
      layout = "regular";
      show_caps_lock = true;
      show_keyboard_layout = true;
      show_login_button = true;
      show_media = true;
      show_media_controls = true;
      show_password_reveal = true;
      show_session_buttons = true;
      show_unlock_hint = true;
      show_weather = true;
    };
  };
in
{
  # 起動 (systemd ユーザーサービス) は niri.nix 側で定義する。
  # ここの設定は ~/.config/noctalia/config.toml (読み取り専用) になる。
  # GUI での変更は ~/.local/state/noctalia/settings.toml に保存され、こちらより優先される。
  # 今の設定は `noctalia config export` で確認できる
  programs.noctalia = {
    enable = true;
    settings = {
      bar.default = {
        position = "left";
        margin_ends = 0;
        scale = 1.5;
        thickness = 45;
      };

      dock = {
        enabled = true;
        auto_hide_reveal_delay_ms = 100;
        reserve_space = false;
        smart_auto_hide = true;
      };

      lockscreen_widgets = {
        enabled = false;
        schema_version = 2;
        widget_order = [ "lockscreen-login-box@DP-3" "lockscreen-login-box@DP-1" ];
        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };
        widget = lib.genAttrs' [ "DP-1" "DP-3" ] (
          output: lib.nameValuePair "lockscreen-login-box@${output}" (loginBox output)
        );
      };

      shell = {
        font_family = "Noto Sans CJK JP";
        lang = "ja";
        telemetry_enabled = true;
      };

      theme = {
        source = "wallpaper";
        wallpaper_scheme = "m3-tonal-spot";
      };

      wallpaper = {
        directory = wallpaperDir;
        default.path = "${wallpaperDir}/216f93efca95a8c000725a6ba9b0d4cd31c39921_high.webp";
      };
    };
  };
}
