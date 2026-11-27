#!/usr/bin/env bash
# ==============================================================================
# 音声ファイル（audio/*.bin・暗号化済み）を Cloudflare R2 にアップロードする
# ------------------------------------------------------------------------------
# 事前準備（1回だけ）: 「R2_音声の置き場所_手順.md」の手順1〜4
#   - rclone をインストールし、R2 用のリモート（既定名: r2）を設定しておく
#
# 使い方（このフォルダで）:
#   ./upload_audio_r2.sh            … 新しい・変わったファイルだけアップロード
#   BUCKET=別名 ./upload_audio_r2.sh … バケット名を変える場合
#
# ※ audio/*.bin は暗号化済み。鍵は暗号化された記事ページの中にだけあるため、
#   公開バケットに置いても、合言葉を知らない人は再生できない。
# ※ 削除は行わない（copy）。R2 側の不要ファイルの削除は手動で。
# ==============================================================================
set -euo pipefail
cd "$(dirname "$0")"

REMOTE="${REMOTE:-r2}"
BUCKET="${BUCKET:-zero-audio}"

command -v rclone >/dev/null 2>&1 || { echo "[ERROR] rclone が見つかりません。手順書の手順3を確認してください"; exit 1; }
[ -d audio ] || { echo "[ERROR] audio フォルダがありません。先に ./make_audio.sh を実行してください"; exit 1; }

echo "[INFO] アップロード先: ${REMOTE}:${BUCKET}"
rclone copy audio "${REMOTE}:${BUCKET}" \
  --include "*.bin" \
  --header-upload "Content-Type: application/octet-stream" \
  --header-upload "Cache-Control: public, max-age=86400" \
  --progress

echo "[DONE] アップロード完了"
echo "[INFO] R2 上のファイル数: $(rclone lsf "${REMOTE}:${BUCKET}" --include '*.bin' | wc -l | tr -d ' ')"
echo "[INFO] audio/ のファイル数: $(ls audio/*.bin | wc -l | tr -d ' ')"
