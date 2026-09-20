# NixOS Config
## インストール手順

1. 起動ディスクの作成
1. GitリポジトリのClone
1. ハードディスクのパーティション分割
1. OSインストール
1. 初回設定 (パスワード変更・TPM2有効化)

### 起動ディスクの作成
1. https://nixos.org/download/ からGraphical ISOイメージをダウンロード
1. USBメモリに焼く.
1. USBメモリをインストールするマシンに接続してマシンを起動

### GitリポジトリのClose
マシン起動後OSのインストーラが立ち上がるが閉じる.ターミナルを開いて,このリポジトリをClone

### ハードディスクのパーティション分割

```shell
sudo nix --extra-experimental-features "nix-command flakes" \
  run github:nix-community/disko/latest#disko -- \
  --mode destroy,format,mount \
  --flake .#laptop-installer
```
途中でディスク暗号化用のパスワード入力が求められるのでパスワードを入力する.

### OSインストール
```shell
sudo nixos-install --flake .#laptop-installer
```

通常起動後に `laptop` へ切り替える.

```shell
sudo nixos-rebuild switch --flake .#laptop
```

こちらも途中でroot用のパスワード入力が求められるのでパスワードを入力.

インストールが完了したら`reboot`する

### 初回設定
再起動後, 初期パスワード(`passwd`)でログインし, リポジトリ直下で次を実行する.
```shell
./scripts/first-boot.sh
```
以下が順に実行される.

1. ログインユーザーのパスワード変更 (`passwd`)
1. TPM2によるLUKS自動復号の登録 (`systemd-cryptenroll`, PCR7). ディスク暗号化用のパスフレーズ入力が求められる.

TPM2が使えない場合はBIOS/UEFIでTPM(fTPM/PTT)を有効にしてから再実行する. 完了後に`reboot`し, パスフレーズ無しで起動できることを確認する.

## ディレクトリ構成

```
flake.nix               # ホスト定義（mkHost で laptop / vm を共通化）
hosts/<host>/           # ホスト固有（ハードウェア, disko）
modules/nixos/          # NixOS システムモジュール
home/takashi/           # home-manager（ツール毎に programs/*.nix へ分割）
assets/wallpapers/     # 壁紙 (~/Pictures/wallpapers に展開)
```
