#!/bin/bash
# Run only in a disposable Debian build container.
set -euo pipefail
export version=${1:?pass the release version}
deb=dist/linux/rime-liur_${version}-1_all.deb
rpmfile=dist/linux/rime-liur-$version-1.noarch.rpm
rpm -qp --qf '%{ARCH}\n' "$rpmfile" | grep -x noarch
rpm -qpl "$rpmfile" | grep -x /usr/bin/rime-liur-install
rpm -qpl "$rpmfile" | grep -x /usr/share/rime-liur/INSTALL.md
dpkg -i "$deb"
cmp INSTALL.md /usr/share/rime-liur/INSTALL.md
cmp README.md /usr/share/rime-liur/README.md
tar xOf "dist/linux/RimeLiur-$version-linux.tar.gz" rime-liur/INSTALL.md | cmp INSTALL.md -
export HOME=/tmp/liur-test
mkdir "$HOME"
chown nobody "$HOME"
cd "$HOME"
runuser -u nobody -- env HOME="$HOME" bash -eu <<'TEST'
cd "$HOME"
rime-liur-install ibus
d=.config/ibus/rime
test ! -e "$d/installation.yaml"
test ! -e "$d/squirrel.custom.yaml"
cmp "$d/liur.schema.yaml" /usr/share/rime-liur/full.yaml
rime_deployer --build "$d" /usr/share/rime-data "$d/build" >deploy.log 2>&1 || { tail -40 deploy.log; exit 1; }
test -s "$d/build/liur.schema.yaml"
test -s "$d/build/liur.extended.table.bin"
echo '# preserved' >> "$d/openxiami_CustomWord.dict.yaml"
echo '# preserved' >> "$d/default.custom.yaml"
rime-liur-install ibus lite
cmp "$d/liur.schema.yaml" /usr/share/rime-liur/lite.yaml
for f in openxiami_CustomWord.dict.yaml default.custom.yaml; do
  grep -q preserved "$d/$f"
  cmp "$d/$f" "$d"-backup-*/"$f"
done
unzip -q "/src/dist/macos/RimeLiur-$version-macos.zip"
cmp /src/INSTALL.md "RimeLiur-$version/INSTALL.md"
test -x "RimeLiur-$version/Install.command"
bash -n "RimeLiur-$version/Install.command"
(
  cd "RimeLiur-$version/Resources"
  shasum -a 256 -c SHA256SUMS
  cmp scheme.tar.gz "/src/dist/macos/RimeLiur-$version-macos.tar.gz"
)
tar xzf "/src/dist/macos/RimeLiur-$version-macos.tar.gz"
cmp /src/INSTALL.md rime-liur/INSTALL.md
sh rime-liur/install.sh squirrel
test -s Library/Rime/squirrel.custom.yaml
test -s Library/Fonts/MapleMonoNormal-Regular.ttf
sh rime-liur/install.sh fcitx5
test -s .local/share/fcitx5/rime/liur.schema.yaml
TEST
