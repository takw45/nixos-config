{ config, pkgs, lib, ... }:

{
  # ノート実機はファームウェアが効く（Wi-Fi/Bluetoothなど）
  hardware.enableRedistributableFirmware = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # 電源管理
  systemd.services.battery-limit = {
    description = "Battery Charge Limit";
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      echo 80 > /sys/class/power_supply/BAT0/charge_control_start_threshold
      echo 95 > /sys/class/power_supply/BAT0/charge_control_end_threshold
    '';
  };

  services.udev.extraHwdb = ''
    evdev:input:*
      KEYBOARD_KEY_3a=leftctrl
  '';

  services.logind.settings.Login = {
    HandleLidSwitch="suspend";
    HandleLidSwitchDocked="ignore";
    HandleLidSwitchExternalPower="ignore";
    KillUserProcesses = false;
  };

  # 例：タッチパッドなど追加で調整したくなったらここに置く
  services.libinput.enable = true;

  services.power-profiles-daemon.enable = true;

  # バッテリー情報は UPower (D-Bus) 経由で取得する。Noctalia のバッテリー Widget もこれを参照する
  services.upower.enable = true;

  # 例：AMD GPU向けは通常自動。必要になったらここに追加。
  # services.xserver.videoDrivers = [ "amdgpu" ];

  # TPM2でLUKSを自動復号（このマシンのTPMチップに紐付くため、
  # ディスクだけ抜いて他機に挿しても自動解除できない＝パスフレーズ必須になる）
  security.tpm2.enable = true;
  boot.initrd.luks.devices."cryptroot".crypttabExtraOpts = [ "tpm2-device=auto" ];

  # ホスト名
  networking.hostName = "jormungandr";

  # resume設定
  swapDevices = [
    { device = "/dev/nvme0n1p2"; }
  ];

  boot.resumeDevice = "/dev/nvme0n1p2";

}
