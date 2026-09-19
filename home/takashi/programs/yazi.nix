{ ... }:
{
  programs.yazi = {
    enable = true;
    settings = builtins.fromTOML ''
[opener]
edit = [
  { run = 'nvim --server /tmp/nvim.sock --remote "$@"', block = false }
]
    '';
    keymap = builtins.fromTOML ''
[[manager.prepend_keymap]]
on = ["o"]
run = "open"
desc = "Open file in nvim"
    '';
  };
}
