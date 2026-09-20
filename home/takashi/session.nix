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

  # 壁紙 (assets/wallpapers 以下を ~/Pictures/wallpapers に展開。Caelestia がここを参照する)
  home.file."Pictures/wallpapers".source = ../../assets/wallpapers;
  home.file."Pictures/wallpapers".recursive = true;

  # プロフィール画像 (Caelestia / SDDM / KDE などが ~/.face を参照する)
  home.file.".face".source = ../../assets/avatar.jpeg;
  home.file.".face.icon".source = ../../assets/avatar.jpeg;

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
