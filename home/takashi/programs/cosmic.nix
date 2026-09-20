{ lib, osConfig, ... }:
let
  cfg = name: "cosmic/${name}/v1";

  # Hyprland (hyprland.nix) と同じ配置。座標は論理ピクセル (倍率適用後)
  #   MSI (左上, 0x0) / Dell (右, 2560x0) / 内蔵 eDP-1 (MSI の下で中央寄せ, 320x1440)
  # COSMIC は接続中の出力の組ごとに設定を保存し、DP-N はコネクタ名が入れ替わるため、
  # 取りうる組み合わせを全て書き出す
  msi = { make = "Microstep"; model = "MAG 274U E16M"; mode = "((3840, 2160), Some(60000))"; scale = "1.5"; position = "(0, 0)"; primary = true; vrr = false; };
  dell = { make = "Dell Inc."; model = "DELL U2725QE"; mode = "((3840, 2160), Some(59997))"; scale = "1.5"; position = "(2560, 0)"; primary = false; vrr = false; };
  edp = { make = "BOE"; model = "NV140WUM-N4H"; mode = "((1920, 1200), Some(60002))"; scale = "1.0"; position = "(320, 1440)"; primary = false; vrr = true; };

  ronBool = b: "r#${lib.boolToString b}";
  entry = connector: o: {
    inherit connector;
    key = ''
      (
                      connector: "${connector}",
                      make: "${o.make}",
                      model: "${o.model}",
                  )'';
    value = ''
      (
                  mode: ${o.mode},
                  vrr: ${ronBool o.vrr},
                  scale: ${o.scale},
                  transform: Normal,
                  position: ${o.position},
                  enabled: r#true,
                  max_bpc: Some(12),
                  xwayland_primary: ${ronBool o.primary},
              )'';
  };

  ports = [ "DP-1" "DP-2" "DP-3" "DP-4" ];
  externalPairs = lib.concatMap (m: map (d: { inherit m d; }) (lib.filter (d: d != m) ports)) ports;
  group = es:
    let sorted = lib.sort (a: b: a.connector < b.connector) es;
    in "        [\n${lib.concatMapStringsSep "\n" (e: "            ${e.key},") sorted}\n        ]: [\n${lib.concatMapStringsSep "\n" (e: "            ${e.value},") sorted}\n        ],";
  groups =
    (lib.concatMap (p: [
      (group [ (entry p.m msi) (entry p.d dell) ])
      (group [ (entry p.m msi) (entry p.d dell) (entry "eDP-1" edp) ])
    ]) externalPairs)
    ++ [ (group [ (entry "eDP-1" (edp // { position = "(0, 0)"; primary = true; })) ]) ];

  bind = mods: key: action: "    (modifiers: [${mods}], key: \"${key}\"): ${action},";
  shortcuts = ''
    {
    ${bind "Super" "Return" "System(Terminal)"}
    ${bind "Super" "t" "System(Terminal)"}
    ${bind "Super" "l" "System(LockScreen)"}
    ${bind "Super" "Escape" "Disable"}
    ${bind "Super" "h" "Disable"}
    ${bind "Super" "j" "Disable"}
    ${bind "Super" "k" "Disable"}
    ${bind "Super" "Left" "SwitchOutput(Left)"}
    ${bind "Super" "Right" "SwitchOutput(Right)"}
    ${bind "Super, Shift" "Left" "MoveToOutput(Left)"}
    ${bind "Super, Shift" "Right" "MoveToOutput(Right)"}
    ${bind "Super" "Up" "PreviousWorkspace"}
    ${bind "Super" "Down" "NextWorkspace"}
    ${bind "Super, Shift" "Up" "MoveToPreviousWorkspace"}
    ${bind "Super, Shift" "Down" "MoveToNextWorkspace"}
    }
  '';
  font = family: ''
    (
        family: "${family}",
        weight: Normal,
        stretch: Normal,
        style: Normal,
    )
  '';
  # 外観 (テーマ)。Builder は設定アプリの入力、無印はそこから導出された値で、両方に同じ値を書く
  # 角の丸み「少し丸い」
  cornerRadii = ''
    (
        radius_0: (0.0, 0.0, 0.0, 0.0),
        radius_xs: (2.0, 2.0, 2.0, 2.0),
        radius_s: (8.0, 8.0, 8.0, 8.0),
        radius_m: (8.0, 8.0, 8.0, 8.0),
        radius_l: (8.0, 8.0, 8.0, 8.0),
        radius_xl: (8.0, 8.0, 8.0, 8.0),
    )
  '';
  # インターフェース密度「狭い」
  spacing = ''
    (
        space_none: 0,
        space_xxxs: 4,
        space_xxs: 4,
        space_xs: 8,
        space_s: 8,
        space_m: 16,
        space_l: 24,
        space_xl: 32,
        space_xxl: 48,
        space_xxxl: 72,
    )
  '';
  # アクセントカラー #A5B4C4 (sRGB を 0〜1 に換算)
  accent = ''
    Some((
        red: 0.64705884,
        green: 0.7058824,
        blue: 0.76862746,
    ))
  '';
  themes = lib.concatMap (n: [ "com.system76.CosmicTheme.${n}" "com.system76.CosmicTheme.${n}.Builder" ]) [ "Dark" "Light" ];
in
{
  xdg.configFile = {
    "${cfg "com.system76.CosmicTk"}/interface_density".text = "Compact";
    "${cfg "com.system76.CosmicTheme.Dark.Builder"}/accent".text = accent;
    "${cfg "com.system76.CosmicTheme.Light.Builder"}/accent".text = accent;
  } // lib.listToAttrs (lib.concatMap (t: [
    { name = "${cfg t}/corner_radii"; value.text = cornerRadii; }
    { name = "${cfg t}/spacing"; value.text = spacing; }
  ]) themes) // {
    # フォント (システム / 等幅)
    "${cfg "com.system76.CosmicTk"}/interface_font".text = font "Noto Sans CJK JP";
    "${cfg "com.system76.CosmicTk"}/monospace_font".text = font "HackGen Console NF";

    # ドックと画面端の間に隙間を空ける
    "${cfg "com.system76.CosmicPanel.Dock"}/anchor_gap".text = "true";

    # 標準ターミナルを kitty に (Super+T / Super+Enter が参照する)
    "${cfg "com.system76.CosmicSettings.Shortcuts"}/system_actions".text = ''
      {
          Terminal: "kitty",
      }
    '';
    # ワークスペース 1〜9 の Super+N / Super+Shift+N は COSMIC 既定で Hyprland と同じ
    "${cfg "com.system76.CosmicSettings.Shortcuts"}/custom".text = shortcuts;

    # 壁紙 (全ディスプレイ共通)
    "${cfg "com.system76.CosmicBackground"}/same-on-all".text = "true";
    "${cfg "com.system76.CosmicBackground"}/all".text = ''(output: "all", source: Path("${../../../assets/wallpapers/corals-fish-underwater.jpg}"), filter_by_theme: false, rotation_frequency: 300, filter_method: Lanczos, scaling_mode: Zoom, sampling_method: Alphanumeric)'';
  };

  # ディスプレイ設定 (cosmic-comp が状態として保存するファイル)
  xdg.stateFile."cosmic-comp/outputs.ron" = {
    force = true;
    text = "(\n    config: {\n${lib.concatStringsSep "\n" groups}\n    },\n)\n";
  };

  # COSMIC では XDG autostart から fcitx5 が起動しないため、グラフィカルセッションに紐づく user service で起動する
  # (Hyprland は exec-once で `fcitx5 --replace` するので、こちらが先に起動していても置き換わる)
  systemd.user.services.fcitx5 = {
    Unit = {
      Description = "Fcitx5 input method";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${osConfig.i18n.inputMethod.package}/bin/fcitx5";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
