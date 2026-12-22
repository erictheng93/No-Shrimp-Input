#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
target=${1:-all}
case $target in all|macos|linux|deb|rpm) ;; *) echo "Usage: bash build.sh [all|macos|linux|deb|rpm]" >&2; exit 2;; esac
version=$(sed -n 's/^#define AppVer "\([0-9.]*\)".*/\1/p' packaging/windows/setup.iss)
commit=$(tr -d '\r\n' < packaging/liur.commit)
[[ $version && $commit =~ ^[0-9a-f]{40}$ ]]
mkdir -p dist/{macos,linux}
out=$PWD/dist
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
repo=.cache/liur
if ! git -C "$repo" cat-file -e "$commit^{commit}" 2>/dev/null; then
  repo=$tmp/upstream
  git init -q "$repo"
  git -C "$repo" fetch -q --depth 1 https://github.com/ryanwuson/rime-liur "$commit"
fi
src=$tmp/src
root=$tmp/root
pkg=$root/usr/share/rime-liur
mkdir -p "$src" "$pkg/data"
git -C "$repo" archive "$commit" | tar -xf - -C "$src"
mv "$src"/{default.custom.yaml,openxiami_CustomWord.dict.yaml,squirrel.custom.yaml,fonts} "$pkg/"
rm "$src/installation.yaml" "$src/weasel.custom.yaml"
mv "$src"/*.{yaml,lua,txt} "$src"/{lua,opencc} "$pkg/data/"
mv "$src/configs/liur.schema.yaml" "$pkg/full.yaml"
mv "$src/configs/liur.chinese-only.schema.yaml" "$pkg/lite.yaml"
cp README.md INSTALL.md "$pkg/"
install -m 755 packaging/install.sh "$pkg/install.sh"
for os in macos linux; do
  if [[ $target == all || $target == "$os" ]]; then
    tar -czf "$out/$os/RimeLiur-$version-$os.tar.gz" -C "$root/usr/share" rime-liur
  fi
done
if [[ $target == macos || $target == all ]]; then
  bundle="RimeLiur-$version"
  resources="$tmp/$bundle/Resources"
  mkdir -p "$resources"
  cp INSTALL.md "$tmp/$bundle/"
  install -m 755 packaging/macos/Install.command "$tmp/$bundle/Install.command"
  squirrel=Squirrel-1.1.2.pkg
  sha=614746013212937623d5bbab9901e9c43d1ec937aa32307d6b6092a05e308287
  if [[ -f .cache/$squirrel ]]; then
    cp ".cache/$squirrel" "$resources/Squirrel.pkg"
  else
    curl -fsSL "https://github.com/rime/squirrel/releases/download/1.1.2/$squirrel" -o "$resources/Squirrel.pkg"
  fi
  cp "$out/macos/RimeLiur-$version-macos.tar.gz" "$resources/scheme.tar.gz"
  (
    cd "$resources"
    echo "$sha  Squirrel.pkg" > SHA256SUMS
    shasum -a 256 scheme.tar.gz >> SHA256SUMS
    shasum -a 256 -c SHA256SUMS
    cd "$tmp"
    zip -q -0 -r installer.zip "$bundle"
    mv installer.zip "$out/macos/RimeLiur-$version-macos.zip"
  )
fi
if [[ $target == macos ]]; then exit 0; fi
mkdir -p "$root/usr/bin"
mv "$pkg/install.sh" "$root/usr/bin/rime-liur-install"
if [[ $target != deb ]]; then
  mkdir -p "$tmp/rpm"
  cat > "$tmp/liur.spec" <<EOF
Name: rime-liur
Version: $version
Release: 1
Summary: Liur input schemas and user installer for Rime
License: LicenseRef-Unknown AND OFL-1.1
BuildArch: noarch
%description
Liur schemas for an existing Lua-enabled Rime installation.
%install
mkdir -p "%{buildroot}"
cp -a "$root/usr" "%{buildroot}/"
%files
/usr/bin/rime-liur-install
/usr/share/rime-liur
EOF
  rpmbuild -bb --quiet --define "_topdir $tmp/rpm" --define "_binary_payload w6.gzdio" "$tmp/liur.spec"
  cp "$tmp/rpm/RPMS/noarch/"*.rpm "$out/linux/"
fi
if [[ $target != rpm ]]; then
  mkdir "$root/DEBIAN"
  cat > "$root/DEBIAN/control" <<EOF
Package: rime-liur
Version: $version-1
Architecture: all
Maintainer: EricBoxiami <noreply@users.noreply.github.com>
Recommends: ibus-rime | fcitx5-rime, librime-plugin-lua
Description: Liur input schemas and user installer for Rime
EOF
  dpkg-deb --root-owner-group -Zgzip --build "$root" "$out/linux/"
fi
