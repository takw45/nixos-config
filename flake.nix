{
  description = "NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 独自の nixpkgs(unstable) / quickshell を使うため follows しない
    #caelestia-shell.url = "github:caelestia-dots/shell";

    # Claude Desktop (公式 Windows 版を Linux 向けに再パッケージ。aaddrick/claude-desktop-debian)。独自の nixpkgs を使うため follows しない
    claude-desktop.url = "github:aaddrick/claude-desktop-debian";

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Penguin Mail (nixpkgs に無いので公式 flake を使う)。リリースタグで固定しているので、更新時はタグを書き換える
    penguin-mail = {
      url = "github:c9dev/penguin-mail/v1.1.4";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, disko, home-manager, claude-desktop, noctalia-greeter, ... }@inputs:
    let
      system = "x86_64-linux";

      # laptop / vm 共通（common + workstation + home-manager）
      mkHost = { modules ? [ ] }: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./modules/nixos/common.nix
          ./modules/nixos/workstation.nix

          # MCP サーバー (npx / uv / docker) を使えるよう FHS 版を導入
          { environment.systemPackages = [ claude-desktop.packages.${system}.claude-desktop-fhs ]; }

          { environment.systemPackages = [ inputs.penguin-mail.packages.${system}.penguin-mail ]; }

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            #home-manager.sharedModules = [ caelestia-shell.homeManagerModules.default ];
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
          ./hosts/laptop/hardware-configuration.nix
          ./hosts/laptop/installer.nix
          ./modules/nixos/common.nix
        ];
      };

      nixosConfigurations.laptop = mkHost {
        modules = [
          disko.nixosModules.disko
          ./hosts/laptop/disk-config.nix
          ./hosts/laptop/default.nix
          ./hosts/laptop/hardware-configuration.nix
          ./modules/nixos
        ];
      };

      nixosConfigurations.vm = mkHost {
        modules = [
          ./hosts/vm/default.nix
          ./hosts/vm/hardware-configuration.nix
          ./modules/nixos
        ];
      };
    };
}
