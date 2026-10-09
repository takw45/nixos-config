{ pkgs, ... }:
let
  # モニター毎に独立したワークスペース: モニター id * 10 + N を実ワークスペース番号にする
  wsCmd = pkgs.writeShellScript "hypr-monitor-ws" ''
    id=$(${pkgs.hyprland}/bin/hyprctl monitors -j | ${pkgs.jq}/bin/jq '.[] | select(.focused) | .id')
    exec ${pkgs.hyprland}/bin/hyprctl dispatch "$1" $((id * 10 + $2))
  '';

  # フォーカス中のモニター内で前後のワークスペース (1〜9, ループ) へ切り替える/ウィンドウを移す。
  # 引数: workspace|movetoworkspace と 1 (次) / -1 (前)
  cycleWsCmd = pkgs.writeShellScript "hypr-cycle-ws" ''
    read -r mon ws < <(${pkgs.hyprland}/bin/hyprctl monitors -j | ${pkgs.jq}/bin/jq -r '.[] | select(.focused) | "\(.id) \(.activeWorkspace.id)"')
    n=$(( (ws - mon * 10 - 1 + $2 + 9) % 9 + 1 ))
    exec ${pkgs.hyprland}/bin/hyprctl dispatch "$1" $((mon * 10 + n))
  '';

  # クラムシェル制御: 外部ディスプレイ接続中に蓋を閉じたら内蔵ディスプレイを無効化し、
  # 内蔵側のウィンドウを外部ディスプレイのワークスペースへ移す。それ以外は内蔵を有効化する
  internal = "eDP-1";
  # 4K 外部は倍率 1.5 で論理 2560x1440。MSI (左上) の真下に内蔵 (1920x1200) を中央寄せで置く: (2560-1920)/2 = 320
  internalPos = "320x1440";
  clamshell = pkgs.writeShellScript "hypr-clamshell" ''
    hc=${pkgs.hyprland}/bin/hyprctl
    jq=${pkgs.jq}/bin/jq

    update() {
      lid=$(${pkgs.gawk}/bin/awk '{print $2; exit}' /proc/acpi/button/lid/*/state 2>/dev/null)
      mons=$($hc monitors all -j)
      ext=$(echo "$mons" | $jq -r '[.[] | select(.name != "${internal}")] | first | .name // empty')
      if [ "$lid" = closed ] && [ -n "$ext" ]; then
        in_id=$(echo "$mons" | $jq '.[] | select(.name == "${internal}") | .id')
        ex_id=$(echo "$mons" | $jq --arg n "$ext" '.[] | select(.name == $n) | .id')
        # 内蔵側のワークスペース N を外部側の同じ番号 N へ移動
        $hc clients -j | $jq -r --argjson i "$in_id" --argjson e "$ex_id" \
          '.[] | select(.monitor == $i) | "\(.address) \(.workspace.id - $i * 10 + $e * 10)"' |
          while read -r addr ws; do
            $hc dispatch movetoworkspacesilent "$ws,address:$addr"
          done
        $hc keyword monitor "${internal}, disable"
      else
        $hc keyword monitor "${internal}, preferred, ${internalPos}, 1"
      fi
    }

    update
    [ "$1" = once ] && exit 0
    ${pkgs.socat}/bin/socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" |
      while read -r line; do
        case "$line" in
          monitoradded*|monitorremoved*) update ;;
        esac
      done
  '';
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    # パッケージ本体は NixOS 側 (programs.hyprland) のものを使う
    package = null;
    # 26.05 の既定は lua だが、settings は hyprlang 記法 ($mod 等) で書いている
    configType = "hyprlang";
    portalPackage = null;
    settings = {
      "$mod" = "SUPER";

      # 座標を固定して MSI (左)・Dell (右)・eDP-1 (MSI の下) に並べる。DP-N はコネクタ名が再起動等で
      # 入れ替わるため、モニターを description (メーカー/型番/シリアル) で指定する。
      # 外部ディスプレイ (4K) だけ 1.5 倍に拡大し、内蔵は等倍のまま
      monitor = [
        "${internal}, preferred, ${internalPos}, 1"
        "desc:Dell Inc. DELL U2725QE JJ6X384, 3840x2160@60, 2560x0, 1.5"
        "desc:Microstep MAG 274U E16M CF0H175800143, 3840x2160@60, 0x0, 1.5"
        ", 3840x2160@60, auto-left, 1.5"
      ];

      # XDG autostart は走らないので fcitx5 を明示的に起動する
      exec-once = [
        "fcitx5 -d --replace"
        "${clamshell}"
      ];

      # 蓋の開閉時に判定し直す (接続/切断は clamshell スクリプトが socket2 で監視)
      bindl = [
        ", switch:Lid Switch, exec, ${clamshell} once"
      ];

      input = {
        kb_layout = "us";
        follow_mouse = 1;
      };

      decoration.rounding = 12;

      # ワークスペース切り替えを縦方向のスライドにする
      animations = {
        enabled = true;
        animation = [ "workspaces, 1, 4, default, slidevert" ];
      };

      # フルスクリーン表示のウィンドウがある間は idle inhibit してロック/スリープを防ぐ
      windowrule = [ "idle_inhibit fullscreen, match:class .*" ];

      bind = [
        "$mod, Return, exec, wezterm"
        "$mod, E, exec, thunar"
        "$mod, A, global, caelestia:launcher"
        "$mod, Q, killactive"
        "$mod SHIFT, E, exit"
        "$mod, F, fullscreen"
        "$mod, V, togglefloating"
        "$mod, L, exec, caelestia shell lock lock"
        "$mod, left, focusmonitor, l"
        "$mod, right, focusmonitor, r"
        "$mod, up, exec, ${cycleWsCmd} workspace -1"
        "$mod, down, exec, ${cycleWsCmd} workspace 1"
        "$mod SHIFT, up, exec, ${cycleWsCmd} movetoworkspace -1"
        "$mod SHIFT, down, exec, ${cycleWsCmd} movetoworkspace 1"
        "$mod SHIFT, left, movewindow, mon:l"
        "$mod SHIFT, right, movewindow, mon:r"
      ] ++ (builtins.concatLists (builtins.genList (i:
        let ws = toString (i + 1); in [
          "$mod, ${ws}, exec, ${wsCmd} workspace ${ws}"
          "$mod SHIFT, ${ws}, exec, ${wsCmd} movetoworkspace ${ws}"
        ]) 9));

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];
    };
  };
}
