#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 LastOne Digital (https://lastone.co.za)
# Use a local terminal or wired SSH. This script never unloads a running driver.
set -euo pipefail
stop() { echo "$*" >&2; exit 1; }
case "${1:-}" in
  trial|install) action=$1 ;;
  *) stop 'Usage: bash scripts/wifi.sh trial OR bash scripts/wifi.sh install' ;;
esac
(( EUID != 0 )) || stop 'Run as the same ordinary user who built the driver.'
k=$(uname -r)
[[ $k == 6.18.68-current-rockchip && $(dpkg --print-architecture) == armhf ]] || stop 'Kernel or architecture mismatch.'
cd "${XDG_CACHE_HOME:-$HOME/.cache}/mxq-rk322x/verified-build" || stop 'Run the slow build first.'
ko=ssv6x5x.ko
fw=ssv6x5x-sw.bin
cfg=ssv6x5x-wifi.cfg
dev=
for bus in /sys/bus/sdio/devices/*; do
  if grep -qi '^SDIO_ID=5653:2060$' "$bus/uevent" 2>/dev/null; then
    [[ -z $dev ]] || stop 'Several matching radios found.'
    dev=$bus
  fi
done
[[ -n $dev ]] || stop 'No matching SDIO device.'
[[ $(modinfo -F vermagic "./$ko") == "$k "* ]] || stop 'Module release mismatch.'
grep -q -- '-DSDIO_USE_SLOW_CLOCK' hwif/sdio/.sdio.o.cmd || stop 'Missing 25 MHz build option.'
echo "ef93a7b50769aede707595afc27d43bf136d4fb9230b9b9dc5b1e39e9583f408  image/$fw" | sha256sum -c -
config() {
  cat "$cfg"
  printf '\nignore_firmware_version = 1\nfw_reset = 0\n'
}
# The upstream driver registers stacfgpath with permissions 0000. Keep
# the exact tested inputs in a root-only directory until the next reboot.
tmp=/run/mxq-ssv6020
if [[ $action == trial ]]; then
  [[ ! -e /sys/module/ssv6x5x && ! -L $dev/driver ]] || stop 'A driver is already present. Do not load a second one.'
  sudo modprobe cfg80211
  sudo modprobe mac80211
  sudo mkdir -m 0700 "$tmp" || stop 'A previous trial exists. Reboot to clear it.'
  sudo install -m 0644 "./$ko" "$tmp/$ko"
  sudo install -m 0644 "image/$fw" "$tmp/$fw"
  config | sudo tee "$tmp/$cfg" >/dev/null
  sudo insmod "$tmp/$ko" legacy_probe_reset=0 stacfgpath="$tmp/$cfg" cfgfirmwarepath="$tmp"
  sudo touch "$tmp/loaded"
  sleep 5
  host=${dev##*/}
  sudo head -n 1 "/sys/kernel/debug/${host%%:*}/ios" || echo 'Check SDIO clock manually.'
  nmcli device status
  echo 'Trial only. Follow docs/wifi.md before installing.'
  exit 0
fi
[[ $dev/driver/module -ef /sys/module/ssv6x5x ]] || stop 'Target radio is not bound to ssv6x5x.'
sudo test -f "$tmp/loaded" || stop 'Run a successful trial before installing.'
sudo cmp "./$ko" "$tmp/$ko" || stop 'Driver changed since trial.'
config | sudo cmp - "$tmp/$cfg" || stop 'Configuration changed since trial.'
sudo cmp "image/$fw" "$tmp/$fw" || stop 'Firmware changed since trial.'
LC_ALL=C nmcli -t -f TYPE,STATE device | grep -Fx 'wifi:connected' >/dev/null || stop 'Connect to Wi-Fi first.'
module="/lib/modules/$k/updates/ssv6020/$ko"
options=/etc/modprobe.d/ssv6020.conf
boot=/etc/modules-load.d/ssv6020.conf
if modinfo -n ssv6x5x >/dev/null 2>&1; then
  stop 'Another module is installed under this name. Keep that installation intact.'
fi
for file in "$module" "$options" "$boot" "/etc/ssv6020/$cfg" "/lib/firmware/ssv6020/$fw"; do
  [[ ! -e $file && ! -L $file ]] || stop "Already exists, leaving it alone: $file"
done
sudo install -Dm644 "$tmp/$fw" "/lib/firmware/ssv6020/$fw"
sudo install -Dm644 "$tmp/$cfg" "/etc/ssv6020/$cfg"
echo "options ssv6x5x legacy_probe_reset=0 stacfgpath=/etc/ssv6020/$cfg cfgfirmwarepath=/lib/firmware/ssv6020" | sudo tee "$options" >/dev/null
sudo install -Dm644 "$tmp/$ko" "$module"
sudo depmod -a "$k"
[[ $(readlink -f "$(modinfo -n ssv6x5x)") == "$(readlink -f "$module")" ]] || stop 'Module conflict. Use the rollback guide.'
echo ssv6x5x | sudo tee "$boot" >/dev/null
echo "Installed for $k. Finish the reconnection checks in docs/wifi.md."
