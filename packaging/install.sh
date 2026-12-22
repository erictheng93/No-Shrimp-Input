#!/bin/sh
set -eu
umask 022
base=$(cd "$(dirname "$0")" && pwd)
if [ "$base" = /usr/bin ]; then base=/usr/share/rime-liur; fi
case $(uname -s) in
  Darwin) frontend=squirrel ;;
  Linux) frontend=ibus ;;
  *) exit 1 ;;
esac
mode=full
for arg do
  case $arg in
    ibus|fcitx5|squirrel) frontend=$arg ;;
    full|lite) mode=$arg ;;
    *) echo "Usage: $0 [ibus|fcitx5|squirrel] [full|lite]" >&2; exit 2 ;;
  esac
done
if [ "$(id -u)" = 0 ]; then echo "請以桌面使用者執行，勿用 sudo。" >&2; exit 1; fi
fonts=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/rime-liur
case $frontend in
  squirrel) dir="$HOME/Library/Rime"; fonts="$HOME/Library/Fonts" ;;
  ibus) dir="${XDG_CONFIG_HOME:-$HOME/.config}/ibus/rime" ;;
  fcitx5) dir="${XDG_DATA_HOME:-$HOME/.local/share}/fcitx5/rime" ;;
esac
if [ -d "$dir" ]; then
  backup=$(mktemp -d "$dir-backup-XXXXXXXX")
  cp -Rp "$dir/." "$backup/"
  echo "備份 $backup"
  if [ -n "$(find "$dir/" -type l -print)" ]; then
    echo "資料夾含符號連結，請先確認後手動合併。" >&2
    exit 1
  fi
fi
mkdir -p "$dir" "$fonts"
cp -R "$base/data/." "$dir/"
cp "$base/$mode.yaml" "$dir/liur.schema.yaml"
for f in default.custom.yaml openxiami_CustomWord.dict.yaml squirrel.custom.yaml; do
  if [ "$f" = squirrel.custom.yaml ] && [ "$frontend" != squirrel ]; then continue; fi
  if [ -e "$dir/$f" ]; then
    echo "保留 $f"
    if [ "$f" = default.custom.yaml ]; then
      echo "請確認 $dir/$f 的 schema_list 含有 - schema: liur"
    fi
  else
    cp "$base/$f" "$dir/"
  fi
done
for f in "$base"/fonts/*.ttf; do
  dest="$fonts/${f##*/}"
  if [ ! -e "$dest" ] && [ ! -L "$dest" ]; then cp "$f" "$dest"; fi
done
echo "已安裝到 $dir ($mode)。"
if [ "${LIUR_AUTO_RELOAD:-0}" != 1 ]; then
  echo "請從輸入法選單重新部署，並選擇蝦米。"
fi
