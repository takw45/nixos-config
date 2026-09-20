{ ... }:
{
  programs.kitty = {
    enable = true;
    themeFile = "Catppuccin-Mocha";

    font = {
      name = "HackGen Console NF";
      size = 14;
    };

    settings = {
      background_opacity = "0.85";
      scrollback_lines = 20000;
      cursor_beam_thickness = "2.0";
      modify_font = "cell_height 105%";

      enable_audio_bell = false;
      confirm_os_window_close = 0;
      update_check_interval = 0;

      # 起動直後にfastfetchを表示してからログインシェルへ
      shell = "zsh -lc 'fastfetch; exec zsh -l'";
    };

    keybindings = {
      "alt+enter" = "toggle_fullscreen";
      "ctrl+plus" = "change_font_size all +1.0";
      "ctrl+minus" = "change_font_size all -1.0";
      "ctrl+0" = "change_font_size all 0";

      "ctrl+a>t" = "new_tab";
      "ctrl+a>w" = "close_tab";
      "ctrl+a>1" = "send_text all zellij --layout terminal-ide\\n";
      "ctrl+a>2" = "send_text all zellij\\n";
    };
  };
}
