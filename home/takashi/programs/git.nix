{ lib, pkgs, ... }:
let
  # Zed の統合ターミナルでは Zed、それ以外 (VS Code の統合ターミナルや WezTerm など) では VS Code を開く
  # TERM_PROGRAM は各ターミナルが起動時に上書きするので、Zed から VS Code を起動した場合 (逆も) でも誤判定しない
  # (ZED_TERM は VS Code 側に引き継がれて残るため、判定には使わない)
  gitEditor = pkgs.writeShellScript "git-editor" ''
    case "$TERM_PROGRAM" in
      zed) exec ${lib.getExe' pkgs.zed-editor "zeditor"} --wait "$@" ;;
      *) exec code --wait "$@" ;;
    esac
  '';
in
{
  programs.git = {
    enable = true;
    signing = {
      signByDefault = true;
      key = "~/.ssh/id_github_signing.pub";
    };

    settings = {
      user = {
        name = "takashi";
        email = "3017297+takw45@users.noreply.github.com";
      };
      core.editor = "${gitEditor}";
      init.defaultBranch = "main";
      pull.rebase = false;
      gpg.format = "ssh";
      github.user = "takw45";

      credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      credential."https://gist.github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";

      color = {
        ui = true;
        branch = { current = "bold magenta"; local = "magenta"; remote = "cyan"; };
        status = { added = "green"; changed = "blue"; untracked = "magenta"; deleted = "red"; };
        diff = { meta = "cyan"; frag = "magenta"; old = "red"; new = "green"; };
        interactive.prompt = "magenta";
        grep.match = "bold blue";
        decorate = { branch = "magenta"; remoteBranch = "cyan"; tag = "yellow"; stash = "magenta"; };
      };
    };
  };
}
