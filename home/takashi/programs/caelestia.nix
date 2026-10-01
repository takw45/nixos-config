{ config, options, pkgs, ... }:
let
  # caelestia がカラースキームを適用する際 (壁紙変更含む) に SCHEME_MODE=dark/light が渡されるので、
  # それに合わせて VS Code の settings.json の workbench.colorTheme を書き換える。
  # ビルトインテーマ (拡張機能不要) を使い、値が変わらない場合は書き込まない (無駄な reload を避ける)
  vscodeThemeSync = pkgs.writeShellScript "caelestia-vscode-theme-sync" ''
    set -euo pipefail
    settings="$HOME/.config/Code/User/settings.json"
    [ -f "$settings" ] || exit 0

    case "''${SCHEME_MODE:-dark}" in
      light) theme="Default Light Modern" ;;
      *) theme="Default Dark Modern" ;;
    esac

    current=$(${pkgs.jq}/bin/jq -r '."workbench.colorTheme" // empty' "$settings")
    if [ "$current" != "$theme" ]; then
      tmp=$(mktemp)
      ${pkgs.jq}/bin/jq --arg theme "$theme" '.["workbench.colorTheme"] = $theme' "$settings" > "$tmp" && mv "$tmp" "$settings"
    fi
  '';
in
{
  programs.caelestia = {
    enable = true;
    cli.enable = true;
    cli.settings.theme.postHook = "${vscodeThemeSync}";
    settings.paths.wallpaperDir = "${config.home.homeDirectory}/Pictures/wallpapers";
    settings.appearance.transparency.enabled = true;
    # 正規表現として扱われるのは ^...$ の形のエントリだけ (それ以外は id の完全一致)
    # Hyprland (Caelestia) のランチャーには COSMIC のアプリを出さない (COSMIC セッションでは Caelestia が起動しないので影響しない)
    settings.launcher.hiddenApps = [ "^com\\.system76\\.Cosmic.*$" ];
    # ダッシュボード (メディア) と電源メニューの GIF アニメーションを無効化 (空パスで非表示)
    settings.paths.mediaGif = "";
    settings.paths.sessionGif = "";
    # 電源メニュー中央の GIF 枠が空白として残るので、QML から GIF 要素ごと取り除いて詰める
    package = options.programs.caelestia.package.default.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        sed -i '/^    AnimatedImage {/,/^    }/d' modules/session/Content.qml
      '';
    });
    # Qt に GTK の設定 (icon-theme) を参照させる。未設定だと hicolor しか見えず、
    # ランチャー等のアイコンが欠落テクスチャ (紫/黒の格子) になる
    systemd.environment = [ "QT_QPA_PLATFORMTHEME=gtk3" ];
  };

  # COSMIC / niri セッションでは Caelestia (quickshell) を起動しない (niri では Noctalia を使う)。
  # XDG_CURRENT_DESKTOP は "pop:COSMIC" のようにコロン区切りなので ExecCondition で判定する
  # (終了コード 1 ならユニットは失敗扱いにならずスキップされる)
  systemd.user.services.caelestia.Service.ExecCondition = pkgs.writeShellScript "not-cosmic-or-niri" ''
    case ":$XDG_CURRENT_DESKTOP:" in
      *:COSMIC:*|*:niri:*) exit 1 ;;
    esac
  '';

  gtk = {
    enable = true;
    theme = {
      # Caelestia が生成する gtk.css は libadwaita 形式の @define-color を使うので、それを解釈する adw-gtk3 を使う
      # (Adwaita-dark だと文字色が反映されず、暗い背景に暗い文字になる)
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  # Plasma が書き出した既存ファイルを置き換える
  xdg.configFile."gtk-3.0/settings.ini".force = true;
  xdg.configFile."gtk-4.0/settings.ini".force = true;
}
