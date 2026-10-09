{ ... }:
{
  programs.alacritty = {
    enable = true;

    settings.terminal = {
      shell = {
        program = "zsh";
        args = ["-lc" "fastfetch; exec zsh -l"];
      };
    };

    settings.window = {
      decorations = "None";
      opacity = 0.75;
      padding = { x = 10; y = 10; };
      blur = true;
      startup_mode = "Maximized";
      dynamic_title = false;
      decorations_theme_variant = "None";
    };

    settings.font ={
      normal = {
        family = "HackGen Console NF";
        style ="Regular";
      };
      size = 14;
    };

    settings.colors.primary = {
      # hard contrast backbround = "#1d2021";
      background = "#282828";
      # soft contrast background = "#32302f";
      foreground = "#ebdbb2";
    };
  };
}
