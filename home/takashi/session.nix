{ ... }:
{
  home.sessionVariables = {
    LSCOLORS = "exfxcxdxbxegedabagacad";
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "bat";
    TERMINAL = "wezterm";
    FZF_DEFAULT_OPTS = "--reverse --no-sort --no-hscroll --preview-window=down";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  };

  # 壁紙
  home.file."Pictures/wallpaper.jpg".source = ../../assets/wallpaper.jpg;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/terminal" = "org.wezfurlong.wezterm.desktop";
      "application/x-terminal-emulator" = "org.wezfurlong.wezterm.desktop";
    };
  };

  dconf.enable = true;
  dconf.settings."org/gnome/desktop/interface".icon-theme = "Papirus-Dark";

  xdg.userDirs = {
    enable = true;
    documents = "Documents";
    music = "Music";
    pictures = "Pictures";
    videos = "Videos";
  };
}
