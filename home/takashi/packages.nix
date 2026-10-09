{ pkgs, ... }:
{
  # zellij / yazi は programs.* 側で導入
  home.packages = with pkgs; [
    obsidian
    celluloid
    kdePackages.gwenview
    gimp
    inkscape
    neovim
    ripgrep
    fd
    fzf
    bat
    eza
    zoxide
    lazygit
    lazydocker
    lazysql
    btop
    jq
    tree
    wl-clipboard
    xclip
    docker-client
    docker-compose
    gitui
    claude-code
    delta
    fastfetch
    cmatrix
    zip
    unzip
    p7zip
    unrar
    zed-editor
  ];
}
