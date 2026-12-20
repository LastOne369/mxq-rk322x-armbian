#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 LastOne Digital (https://lastone.co.za)
# Native armhf build only. Never installs or loads a module.
set -euo pipefail
fail() { printf 'Stopped: %s\n' "$*" >&2; exit 1; }
[[ $EUID -ne 0 ]] || fail 'Run this as a regular user.'
case "${1:-slow}" in
  normal) mode=normal; opts=() ;;
  slow) mode=slow; opts=(KCFLAGS=-DSDIO_USE_SLOW_CLOCK) ;;
  *) fail 'Choose normal or slow.' ;;
esac
for cmd in git make gcc modinfo sha256sum dpkg; do
  command -v "$cmd" >/dev/null || fail "Missing $cmd"
done
[[ $(dpkg --print-architecture) == armhf ]] || fail 'This recipe targets armhf.'
kernel=$(uname -r)
[[ "$kernel" == 6.18.68-current-rockchip ]] || fail "Untested kernel: $kernel. This recipe targets 6.18.68-current-rockchip."
grep -qi '^SDIO_ID=5653:2060$' /sys/bus/sdio/devices/*/uevent 2>/dev/null || fail 'SDIO ID 5653:2060 was not detected.'
headers="/lib/modules/$kernel/build"
if [[ ! -f "$headers/Makefile" ]]; then headers="/usr/src/linux-headers-$kernel"; fi
[[ -f "$headers/Makefile" ]] || fail "Install matching headers for $kernel first."
if [[ -r "$headers/include/config/kernel.release" ]]; then
  [[ $(cat "$headers/include/config/kernel.release") == "$kernel" ]] || fail 'Kernel headers do not match.'
else
  grep -Fqx "#define UTS_RELEASE \"$kernel\"" "$headers/include/generated/utsrelease.h" || fail 'Could not verify header release.'
fi
base=$(cd -- "$(dirname -- "$0")/.." && pwd)
root="${XDG_CACHE_HOME:-$HOME/.cache}/mxq-rk322x"
[[ "$root" == /* && "$root" != *[[:space:]]* ]] || fail 'Use an absolute cache path without spaces.'
mkdir -p "$root"
work=$(mktemp -d "$root/$mode.XXXXXXXX")
echo "Build directory: $work"
rev=d067cbafc32bb3501d1712d21fe36182c771c01f
git init -q "$work"
cd "$work"
git fetch --no-tags --depth=1 https://github.com/ricardper/ssv6x5x.git "$rev"
git checkout --quiet --detach "$rev"
[[ "$(git rev-parse HEAD)" == "$rev" ]] || fail 'Unexpected source revision.'
git apply --check "$base/patches/0001-ssv6020-header-guard.patch"
git apply "$base/patches/0001-ssv6020-header-guard.patch"
cd ssv6020
echo 'ef93a7b50769aede707595afc27d43bf136d4fb9230b9b9dc5b1e39e9583f408  image/ssv6x5x-sw.bin' | sha256sum -c -
make -j1 ARCH=arm CROSS_COMPILE= CC=gcc HOSTCC=gcc KERNEL_OBJ_PATH="$headers" \
    SSV_DRV_PATH="$PWD" KBUILD_TOP="$PWD" CONFIG_SSV6X5X=m "${opts[@]}" 2>&1 | tee "$work/build.log"
if [[ $mode == slow ]]; then
  grep -q -- '-DSDIO_USE_SLOW_CLOCK' hwif/sdio/.sdio.o.cmd || fail 'Slow clock option unconfirmed.'
fi
vermagic=$(modinfo -F vermagic ./ssv6x5x.ko)
[[ "${vermagic%% *}" == "$kernel" ]] || fail "Unexpected module version: $vermagic"
echo "Built: $PWD/ssv6x5x.ko"
echo "vermagic: $vermagic"
echo 'Build only. No module loaded and no boot files changed.'
if [[ $mode == slow ]]; then
  ln -sfnT "$PWD" "$root/verified-build"
  echo "25 MHz build ready at $root/verified-build"
fi
