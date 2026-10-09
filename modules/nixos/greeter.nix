{ config, pkgs, lib, inputs, ... }:
{
  imports = [ inputs.noctalia-greeter.nixosModules.default ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
      appearance = {
        # ビルトインの Catppuccin の dark は Mocha の配色
        scheme = "Catppuccin";
        theme_mode = "dark";
        wallpaper = {
          path = "${../../assets/wallpapers/wallpaper.jpg}";
          fill_mode = "crop";
        };
      };
    };
  };
}
