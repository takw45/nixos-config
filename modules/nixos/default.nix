{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    ./common.nix
    ./workstation.nix
    ./fonts.nix
    ./inputMethod.nix
    ./greeter.nix
  ];
}
