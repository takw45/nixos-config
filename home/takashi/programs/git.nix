{ pkgs, ... }:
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
      core.editor = "code --wait";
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
