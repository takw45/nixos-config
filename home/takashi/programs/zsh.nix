{ pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # 使い勝手系
    # defaultKeymap = "emacs"; # vim派なら "viins" など
    autocd = true;

    history = {
      size = 10000;
      save = 10000;
      share = true;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      expireDuplicatesFirst = false;
   };


    # aliasは必要最小限
    shellAliases = {
      ll = "ls -lah";
      gs = "git status";
      gd = "git diff";
      gds = "git diff --staged";
      gc = "git commit";
      gco = "git checkout";
      gl = "git log --oneline --decorate --graph -n 30";
      y = "yazi";
      lg = "lazygit";
      ld = "lazydocker";
      lsql = "lazysql";
      ide = "zellij --layout terminal-ide";
      devlogs = "docker compose logs -f --tail=100";
      dcu = "docker compose up -d";
      dcd = "docker compose down";
      dps = "docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'";
      dbui = "lazysql";
    };

    setOptions = [
      "AUTO_CD"
      "SHARE_HISTORY"
      "HIST_IGNORE_DUPS"
      "HIST_IGNORE_ALL_DUPS"
      "HIST_IGNORE_SPACE"
      "HIST_REDUCE_BLANKS"
      "PRINT_EIGHT_BIT"
      "NO_FLOW_CONTROL"
    ];

    # zshrc末尾にそのまま入れる（最小・安全）
    initContent = ''
      # Caelestia の配色を新規ターミナルにも適用する (kitty / VSCode 統合ターミナル)
      # (壁紙変更時は起動中の端末にしかエスケープシーケンスが送られないため、起動時に自前で流す)
      if [[ ( -n $KITTY_WINDOW_ID || $TERM_PROGRAM == vscode ) && -f ~/.local/state/caelestia/sequences.txt ]]; then
        cat ~/.local/state/caelestia/sequences.txt
      fi

      # bindkey
      bindkey -e
      bindkey '^[[1;5D' backward-word
      bindkey '^[[1;5C' forward-word

      # fzf history
      function fzf-select-history() {
        BUFFER=$(history -n -r 1 | awk '!seen[$0]++' | fzf --query "$LBUFFER")
        CURSOR=$#BUFFER
        zle reset-prompt
      }
      zle -N fzf-select-history
      bindkey '^r' fzf-select-history

      # cdr
      if [[ -n $(echo ''${^fpath}/chpwd_recent_dirs(N)) && -n $(echo ''${^fpath}/cdr(N)) ]]; then
          autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
          add-zsh-hook chpwd chpwd_recent_dirs
          zstyle ':completion:*' recent-dirs-insert both
          zstyle ':chpwd:*' recent-dirs-default true
          zstyle ':chpwd:*' recent-dirs-max 1000
      fi

      # fzf cdr
      function fzf-cdr() {
          local selected_dir=$(cdr -l | awk '{ print $2 }' | fzf)
          if [ -n "$selected_dir" ]; then
              BUFFER="cd ''${selected_dir}"
              zle accept-line
          fi
          zle clear-screen
      }
      zle -N fzf-cdr
      bindkey '^q' fzf-cdr

      # git branch selector
      user_name=$(git config user.name)
      fmt="\
      %(if:equals=$user_name)%(authorname)%(then)%(color:default)%(else)%(color:brightred)%(end)%(refname:short)|\
      %(committerdate:relative)|\
      %(subject)"

      function select-git-branch-friendly() {
        selected_branch=$(
          git branch --sort=-committerdate --format=$fmt --color=always \
          | column -ts'|' \
          | fzf --ansi --exact --preview='git log --oneline --graph --decorate --color=always -50 {+1}' \
          | awk '{print $1}'
        )
        BUFFER="''${LBUFFER}''${selected_branch}''${RBUFFER}"
        CURSOR=$((''${#LBUFFER} + ''${#selected_branch}))
        zle redisplay
      }
      zle -N select-git-branch-friendly
      bindkey '^b' select-git-branch-friendly

      # bat theme fallback
      export BAT_THEME="TwoDark"

      # yazi cwd sync helper
      function yy() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
          cd -- "$cwd"
        fi
        rm -f -- "$tmp"
      }
    '';
  };
}
