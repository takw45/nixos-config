{ ... }:
{
  programs.fastfetch = {
    enable = true;
    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = {
        source = "${./nixos-logo.png}";
        type = "iterm";
        width = 50;
        padding = {
          top = 3;
          left = 3;
        };
      };
      modules = [
        "break"
        { type = "custom"; format = "[90m┌──────────────────────Hardware──────────────────────┐"; }
        { type = "host";             key = "󰌢  PC"; keyColor = "green"; }
        { type = "cpu";              key = "│ ├󰻠 "; keyColor = "green"; }
        { type = "gpu";              key = "│ ├󰍹 "; keyColor = "green"; }
        { type = "disk";             key = "└ └󰋊 "; keyColor = "green"; }
        { type = "custom"; format = "[90m└────────────────────────────────────────────────────┘"; }
        "break"
        { type = "custom"; format = "[90m┌──────────────────────Software──────────────────────┐"; }
        { type = "os";               key = "  OS"; keyColor = "yellow"; }
        { type = "kernel";           key = "│ ├󰌽 "; keyColor = "yellow"; }
        { type = "bios";             key = "│ ├󰖡 "; keyColor = "yellow"; }
        { type = "packages";         key = "│ ├󰏗 "; keyColor = "yellow"; }
        { type = "shell";            key = "└ └󰞷 "; keyColor = "yellow"; }
        "break"
        { type = "wm";               key = "󰧨  WM"; keyColor = "blue"; }
        { type = "lm";               key = "│ ├󰍁 "; keyColor = "blue"; }
        { type = "wmtheme";          key = "│ ├󰉦 "; keyColor = "blue"; }
        { type = "terminal";         key = "│ ├󰆍 "; keyColor = "blue"; }
        { type = "terminalfont";     key = "└ └ "; keyColor = "blue"; }
        { type = "custom"; format = "[90m└────────────────────────────────────────────────────┘"; }

        "break"
        { type = "custom"; format = "[90m┌────────────────────Uptime / Age / DT────────────────────┐"; }
        { type = "command";          key = "  ›  OS Age  "; keyColor = "magenta"; text = "birth_install=$(stat -c %W /); current=$(date +%s); time_progression=$((current - birth_install)); days_difference=$((time_progression / 86400)); echo $days_difference days"; }
        { type = "uptime";           key = "  ›  Uptime  "; keyColor = "magenta"; }
        { type = "datetime";         key = "  ›  DateTime  "; keyColor = "magenta"; }
        { type = "custom"; format = "[90m└─────────────────────────────────────────────────────────┘"; }
        "break"
        { type = "colors"; paddingLeft = 2; symbol = "circle"; }
      ];
    };
  };
}
