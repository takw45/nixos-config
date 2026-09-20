#!/usr/bin/env bash
# インストール後の初回起動時に1度だけ実行する初期設定スクリプト。
#   1. ログインユーザーのパスワード変更
#   2. LUKSのTPM2自動復号の登録 (systemd-cryptenroll)
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo "root ではなく通常ユーザーで実行してください (必要な箇所で sudo を使います)" >&2
  exit 1
fi

MAPPER_NAME="cryptroot"

echo "==> [1/2] パスワード変更 ($USER)"
passwd

echo "==> [2/2] TPM2 によるLUKS自動復号の登録"
if [[ ! -e /dev/tpmrm0 ]]; then
  echo "TPM2デバイスが見つかりません。BIOS/UEFIでTPM(fTPM/PTT)を有効にしてください" >&2
  exit 1
fi

# マッピング名からLUKSの実デバイスを特定
LUKS_DEV=$(sudo cryptsetup status "$MAPPER_NAME" | awk '/device:/ {print $2}')
if [[ -z "$LUKS_DEV" ]]; then
  echo "$MAPPER_NAME のバックエンドデバイスを特定できませんでした" >&2
  exit 1
fi
echo "LUKSデバイス: $LUKS_DEV"

if sudo systemd-cryptenroll "$LUKS_DEV" | grep -q tpm2; then
  echo "既にTPM2が登録済みです。再登録します"
  WIPE="--wipe-slot=tpm2"
else
  WIPE=""
fi

# ディスク暗号化用パスフレーズの入力が求められる
# PCR7: Secure Boot の状態に紐付け
sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 $WIPE "$LUKS_DEV"

echo "完了しました。reboot してパスフレーズ無しで起動できることを確認してください"
