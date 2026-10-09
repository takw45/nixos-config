{ config, pkgs, lib, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    # Wayland ネイティブアプリは text-input / input-method プロトコル経由で入力させる
    # (GTK_IM_MODULE / QT_IM_MODULE を設定しない。XWayland アプリ向けの XMODIFIERS は残る)
    fcitx5.waylandFrontend = true;
    # UI (classicui): システムのライト/ダーク配色に従う
    fcitx5.settings.addons.classicui.globalSection.UseDarkTheme = "True";
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
    ];
  };
}
