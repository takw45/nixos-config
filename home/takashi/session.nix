{ ... }:
{
  home.sessionVariables = {
    LSCOLORS = "exfxcxdxbxegedabagacad";
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "bat";
    TERMINAL = "wezterm";
    BROWSER = "Ladybird";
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

      "text/html" = "org.ladybird.Ladybird.desktop";
      "application/xhtml+xml" = "org.ladybird.Ladybird.desktop";
      "x-scheme-handler/http" = "org.ladybird.Ladybird.desktop";
      "x-scheme-handler/https" = "org.ladybird.Ladybird.desktop";

      "x-scheme-handler/mailto" = "io.github.c9dev.PenguinMail.desktop";
    };
  };

  dconf.enable = true;
  # color-scheme は Caelestia がスキーム適用のたびに dconf へ書き込むので、ここでは固定しない
  # (固定すると rebuild のたびに現在のスキームと不整合な値に戻ってしまう)
  dconf.settings."org/gnome/desktop/interface" = {
    icon-theme = "Papirus-Dark";
  };

  xdg.userDirs = {
    enable = true;
    documents = "Documents";
    music = "Music";
    pictures = "Pictures";
    videos = "Videos";
  };
}
