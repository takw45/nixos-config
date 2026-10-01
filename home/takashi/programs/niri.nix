{ pkgs, ... }:
{
  # niri 本体は NixOS 側 (programs.niri) のものを使い、ここでは設定ファイルだけ置く
  xdg.configFile."niri/config.kdl".source = ./niri/config.kdl;

  home.packages = [ pkgs.noctalia-shell ];

  # Noctalia は niri セッションでのみ起動する。
  # niri --session は XDG_CURRENT_DESKTOP=niri を systemd に import してから graphical-session.target に入るので
  # ExecCondition で判定する (終了コード 1 ならユニットは失敗扱いにならずスキップされる)
  systemd.user.services.noctalia-shell = {
    Unit = {
      Description = "Noctalia Shell";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecCondition = pkgs.writeShellScript "only-niri" ''
        case ":$XDG_CURRENT_DESKTOP:" in
          *:niri:*) exit 0 ;;
        esac
        exit 1
      '';
      ExecStart = "${pkgs.noctalia-shell}/bin/noctalia-shell";
      Restart = "on-failure";
      # Qt に GTK の設定 (icon-theme) を参照させる (Caelestia と同じ理由)
      Environment = [ "QT_QPA_PLATFORMTHEME=gtk3" ];
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
