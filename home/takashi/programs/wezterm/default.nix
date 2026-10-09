{ pkgs, ... }:
{
  # wezterm 本体は modules/nixos/workstation.nix で導入済み
  xdg.configFile."wezterm/" = {
    source = ./config;
    recursive = true;
  };
}
