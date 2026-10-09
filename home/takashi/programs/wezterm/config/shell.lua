local wezterm = require("wezterm")

local shell = {}

-- ウィンドウは 80x24 で開いてから niri に最大化されるので、リサイズ (SIGWINCH) を最大 1 秒待ってから fastfetch を実行する
-- (すぐ実行すると 80 桁で描画されて右側が切れる)
local fastfetch_after_resize = [=[
resized=0
trap 'resized=1' WINCH
for _ in {1..20}; do
  [[ $resized = 1 ]] && break
  sleep 0.05
done
trap - WINCH
# 連続でリサイズが来ることがあるので少しだけ落ち着くのを待つ
sleep 0.05
fastfetch
exec zsh -l
]=]

function shell.apply_to_config(config)
    -- OSで設定を分ける
    if wezterm.target_triple == "x86_64-pc-windows-msvc" then
        config.default_prog = { 'pwsh.exe' }
    else
        -- 既存プロセス経由で開いたウィンドウでは gui-startup が呼ばれないので、ここで fastfetch を実行する
        config.default_prog = { "zsh", "-lc", fastfetch_after_resize }
    end
end

return shell
