# COSMIC のディスプレイ設定 (outputs.ron) の中身を返す。ユーザーと cosmic-greeter で共有する
{ lib }:
let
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
in
"(
    config: {
${lib.concatStringsSep "
" groups}
    },
)
"
