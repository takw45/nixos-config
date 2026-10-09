{ config, pkgs, lib, ... }:
{  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      jetbrains-mono
      hackgen-nf-font
    ];
  };
  fonts.fontconfig.enable = true;
}
