{ config, pkgs, ... }:
{
  programs.caelestia = {
    enable = true;
    cli.enable = true;
    settings.paths.wallpaperDir = "${config.home.homeDirectory}/Pictures/wallpapers";
    # Qt に GTK の設定 (icon-theme) を参照させる。未設定だと hicolor しか見えず、
    # ランチャー等のアイコンが欠落テクスチャ (紫/黒の格子) になる
    systemd.environment = [ "QT_QPA_PLATFORMTHEME=gtk3" ];
  };

  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  # Plasma が書き出した既存ファイルを置き換える
  xdg.configFile."gtk-3.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/settings.ini".force = true;
}
