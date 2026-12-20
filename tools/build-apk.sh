#!/usr/bin/env bash
# Use a disposable, unpacked ImmortalWrt SDK. No third-party feeds or IPK conversion.
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd)
sdk=$(realpath "$1")
mkdir -p "$2"
out=$(realpath "$2")
cd "$sdk"
mkdir package/luci-app-xlnetacc
cp -R "$src/Makefile" "$src/files" package/luci-app-xlnetacc/
gcc -o staging_dir/host/bin/po2lmo "$src"/tools/po2lmo/src/*.c
make defconfig
grep -qx CONFIG_USE_APK=y .config
make package/luci-app-xlnetacc/compile -j2 V=s
shopt -s nullglob
pkgs=(bin/packages/*/*/luci-app-xlnetacc-*.apk)
[[ ${#pkgs[@]} == 1 ]]
apk=staging_dir/host/bin/apk
"$apk" adbdump "${pkgs[0]}" > tmp/xlnetacc.meta
grep -qx '  arch: noarch' tmp/xlnetacc.meta
for dep in jshn openssl-util luci-compat luci-lua-runtime coreutils-base64 wget-ssl; do
  grep -Fxq "    - $dep" tmp/xlnetacc.meta
done
# Inspection of our own unsigned build only; installation uses signed indexes.
proof=$(mktemp -d "$sdk/tmp/proof.XXXXXX")
"$apk" extract --allow-untrusted --no-chown --destination "$proof" "${pkgs[0]}"
for file in usr/bin/xlnetacc.sh etc/init.d/xlnetacc etc/hotplug.d/iface/95-xlnetacc etc/uci-defaults/luci-xlnetacc; do
  test -x "$proof/$file"
  cmp "$src/files/root/$file" "$proof/$file"
done
cmp "$src/files/root/etc/config/xlnetacc" "$proof/etc/config/xlnetacc"
test -s "$proof/usr/share/rpcd/acl.d/luci-app-xlnetacc.json"
test -s "$proof/usr/lib/lua/luci/i18n/xlnetacc.zh-cn.lmo"
for file in controller/xlnetacc.lua model/cbi/xlnetacc.lua view/xlnetacc/{logview,status}.htm; do
  cmp "$src/files/luci/$file" "$proof/usr/lib/lua/luci/$file"
done
cp "${pkgs[0]}" "$out/"
cd "$out"
sha256sum "${pkgs[0]##*/}" | tee SHA256SUMS
