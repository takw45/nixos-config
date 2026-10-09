{ ... }:
{
  programs.ssh = {
    enable = true;
    # 暗黙のデフォルト設定は使わない（非推奨）
    enableDefaultConfig = false;

    # GitHubへの接続はactivation.nixで生成したauth鍵だけを使う
    settings."github.com" = {
      HostName = "github.com";
      User = "git";
      IdentityFile = "~/.ssh/id_github_auth";
      IdentitiesOnly = true;
    };
  };
}
