{ ... }:
{
  imports = [
    ./activation.nix
    ./packages.nix
    ./programs
    ./session.nix
  ];

  home.username = "takashi";
  home.homeDirectory = "/home/takashi";

  # home-manager の世代管理用
  home.stateVersion = "26.11";
}
