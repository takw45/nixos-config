{ config, pkgs, lib, ... }:
{
  nixpkgs.config.allowUnfree = true;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };

  services.desktopManager.cosmic.enable = true;

  programs.hyprland.enable = true;

  # Hyprland には Secret Service 提供元が無いので gnome-keyring を使い、
  # greetd (cosmic-greeter) ログイン時のパスワードで自動解錠する
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.cosmic-greeter.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  services.displayManager.cosmic-greeter.enable = true;

  environment.cosmic.excludePackages = with pkgs; [
    cosmic-edit
  ];

  services.udev.extraHwdb = ''
    evdev:input:*
      KEYBOARD_KEY_3a=leftctrl
  '';

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
    ];
  };

  fonts = {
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

  security.sudo = {
    enable = true;
    wheelNeedsPassword = false;
  };

  programs.zsh.enable = true;

  users.users.takashi = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "adbusers"
      "libvirtd"
      "kvm"
    ];
    shell = pkgs.zsh;
    initialPassword = "passwd";
  };

  # AccountsService 経由のプロフィール画像 (ログイン画面・設定アプリ用)
  services.accounts-daemon.enable = true;
  systemd.tmpfiles.rules = let
    greeterBg = "/var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicBackground/v1";
    greeterWallpaper = ../../assets/wallpapers/sunken-tower.png;
    greeterOutputs = pkgs.writeText "cosmic-outputs.ron" (import ../../home/takashi/programs/cosmic-outputs.nix { inherit lib; });
  in [
    # cosmic-greeter の壁紙
    "d /var/lib/cosmic-greeter/.config 0755 cosmic-greeter cosmic-greeter - -"
    "d /var/lib/cosmic-greeter/.config/cosmic 0755 cosmic-greeter cosmic-greeter - -"
    "d /var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicBackground 0755 cosmic-greeter cosmic-greeter - -"
    "d ${greeterBg} 0755 cosmic-greeter cosmic-greeter - -"
    "f+ ${greeterBg}/same-on-all 0644 cosmic-greeter cosmic-greeter - true"
    "f+ ${greeterBg}/all 0644 cosmic-greeter cosmic-greeter - (output: \"all\", source: Path(\"${greeterWallpaper}\"), filter_by_theme: false, rotation_frequency: 300, filter_method: Lanczos, scaling_mode: Zoom, sampling_method: Alphanumeric)"

    # cosmic-greeter のディスプレイ配置 (ユーザーと同じ固定設定。接続する全ディスプレイに壁紙が出るようにする)
    "d /var/lib/cosmic-greeter/.local 0755 cosmic-greeter cosmic-greeter - -"
    "d /var/lib/cosmic-greeter/.local/state 0755 cosmic-greeter cosmic-greeter - -"
    "d /var/lib/cosmic-greeter/.local/state/cosmic-comp 0755 cosmic-greeter cosmic-greeter - -"
    "C+ /var/lib/cosmic-greeter/.local/state/cosmic-comp/outputs.ron 0644 cosmic-greeter cosmic-greeter - ${greeterOutputs}"

    "L+ /var/lib/AccountsService/icons/takashi - - - - ${../../assets/avatar.jpeg}"
    "f+ /var/lib/AccountsService/users/takashi 0600 root root - [User]\\nIcon=/var/lib/AccountsService/icons/takashi\\n"
  ];

  programs.dconf.enable = true;
  services.dbus.enable = true;

  # ファイルマネージャ (Thunar) 用: 設定保存・ゴミ箱/USB/ネットワークマウント・サムネイル
  programs.xfconf.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  programs.steam.enable = true;
  programs.gamemode.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  environment.systemPackages = with pkgs; [
    wget
    git
    gh
    direnv
    nix-direnv

    wezterm

    papirus-icon-theme
    # fcitx5 (英字キーボード時) のトレイアイコン "input-keyboard-symbolic" は
    # Caelestia が参照する hicolor に無く、欠落テクスチャになるため補う
    (runCommand "fcitx-tray-icon-fallback" { } ''
      d=$out/share/icons/hicolor/scalable/devices
      mkdir -p $d
      cp ${papirus-icon-theme}/share/icons/Papirus/16x16/symbolic/actions/fcitx-kbd-symbolic.svg $d/input-keyboard-symbolic.svg
    '')
    fluent-icon-theme

    # COSMIC ドックにピン留めするアプリの既定値 (cosmic-applets 同梱の favorites を上書きする)
    (lib.hiPrio (runCommand "cosmic-dock-favorites" { } ''
      d=$out/share/cosmic/com.system76.CosmicAppList/v1
      mkdir -p $d
      cat > $d/favorites <<'EOF'
      [
          "vivaldi-stable",
          "com.system76.CosmicFiles",
          "code",
          "kitty",
          "com.anthropic.Claude",
          "steam",
          "com.system76.CosmicSettings",
      ]
      EOF
    ''))

    glib
    gsettings-desktop-schemas

    vivaldi

    android-studio
    android-tools
    vscode

    mangohud
    gamescope
    protonup-qt
    vulkan-tools
  ];

  nixpkgs.config.android_sdk.accept_license = true;

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = false;
    };
  };

  programs.virt-manager.enable = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      openssl
      curl
      icu
    ];
  };
}