#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd "$(dirname "$0")/Resources"
trap 'echo "安裝未完成。請檢查上方訊息。"; exit 1' ERR
if [[ $(uname -s) != Darwin || $EUID == 0 ]]; then
  echo "請在 Mac 上以登入帳號雙擊 Install.command。"
  exit 1
fi
engine="/Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel"
echo "正在檢查安裝檔…"
shasum -a 256 -c SHA256SUMS
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
tar -xzf scheme.tar.gz -C "$work"
if [[ ! -x "$engine" ]]; then
  echo "即將安裝鼠鬚管。請在系統提示時授權。"
  osascript - "$PWD/Squirrel.pkg" <<'APPLESCRIPT'
on run argv
  do shell script "/usr/sbin/installer -pkg " & quoted form of (item 1 of argv) & " -target /" with administrator privileges
end run
APPLESCRIPT
  test -x "$engine"
else
  echo "已安裝鼠鬚管，沿用目前版本。"
fi
echo "正在安裝蝦米完整版與字體…"
LIUR_AUTO_RELOAD=1 sh "$work/rime-liur/install.sh" squirrel full
"$engine" --enable-input-source || echo "請到鍵盤設定加入鼠鬚管。"
if "$engine" --reload; then
  echo "已送出部署要求。"
else
  echo "請在鼠鬚管選單手動重新部署。"
fi
echo "首次安裝請登出再登入。若沒有蝦米，請確認方案清單並重新部署。"
