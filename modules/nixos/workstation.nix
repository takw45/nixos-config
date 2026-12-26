{ config, pkgs, lib, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  nixpkgs.config.allowUnfree = true;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };

  programs.hyprland.enable = true;
  # niri (シェルは home-manager 側で Noctalia を起動する)
  programs.niri.enable = true;

  # Hyprland には Secret Service 提供元が無いので gnome-keyring を使い、
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;
  services.udev.extraHwdb = ''
    evdev:input:*
      KEYBOARD_KEY_3a=leftctrl
  '';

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

  programs.dconf.enable = true;
  services.dbus.enable = true;

  # ファイルマネージャ (Thunar) 用: 設定保存・ゴミ箱/USB/ネットワークマウント・サムネイル
  programs.xfconf.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  programs.ladybird.enable = true;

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

    # niri は X11 アプリ (Steam 等) の表示に PATH 上の xwayland-satellite を使う
    xwayland-satellite

    papirus-icon-theme
    # fcitx5 (英字キーボード時) のトレイアイコン "input-keyboard-symbolic" は
    # Caelestia が参照する hicolor に無く、欠落テクスチャになるため補う
    (runCommand "fcitx-tray-icon-fallback" { } ''
      d=$out/share/icons/hicolor/scalable/devices
      mkdir -p $d
      cp ${papirus-icon-theme}/share/icons/Papirus/16x16/symbolic/actions/fcitx-kbd-symbolic.svg $d/input-keyboard-symbolic.svg
    '')
    fluent-icon-theme

    glib
    gsettings-desktop-schemas

    # 既定のブラウザは Ladybird (home/takashi/session.nix)。開発途中なので Vivaldi を予備に残す
    vivaldi

    spotify

    android-studio
    android-tools
    # XDG_CURRENT_DESKTOP=Hyprland だと Electron がキーリングを判別できないので gnome-keyring (libsecret) を明示する
    (vscode.override { commandLineArgs = "--password-store=gnome-libsecret"; })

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
