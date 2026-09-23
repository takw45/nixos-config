{ pkgs, ... }:
{
  home.packages = [
    (pkgs.thunar.override {
      thunarPlugins = with pkgs; [ thunar-archive-plugin thunar-volman ];
    })
    pkgs.xarchiver
  ];
}
