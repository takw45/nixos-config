{
  description = "NixOS (COSMIC + home-manager)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 独自の nixpkgs(unstable) / quickshell を使うため follows しない
    caelestia-shell.url = "github:caelestia-dots/shell";
  };

  outputs = { self, nixpkgs, disko, home-manager, caelestia-shell, ... }:
    let
      system = "x86_64-linux";

      # laptop / vm 共通（common + workstation + home-manager）
      mkHost = { modules ? [ ] }: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./modules/nixos/common.nix
          ./modules/nixos/workstation.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.sharedModules = [ caelestia-shell.homeManagerModules.default ];
            home-manager.users.takashi = import ./home/takashi;
          }
        ] ++ modules;
      };
    in
    {
      nixosConfigurations.laptop-installer = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          disko.nixosModules.disko
          ./hosts/laptop/disk-config.nix
          ./modules/nixos/common.nix
          ./hosts/laptop/hardware-configuration.nix
          ./hosts/laptop/installer.nix
        ];
      };

      nixosConfigurations.laptop = mkHost {
        modules = [
          disko.nixosModules.disko
          ./hosts/laptop/disk-config.nix
          ./hosts/laptop/default.nix
          ./hosts/laptop/hardware-configuration.nix
        ];
      };

      nixosConfigurations.vm = mkHost {
        modules = [
          ./hosts/vm/default.nix
          ./hosts/vm/hardware-configuration.nix
        ];
      };
    };
}
