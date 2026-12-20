#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 LastOne Digital (https://lastone.co.za)
# Read-only. Avoid serial numbers, account names, network names and addresses.
set -eu
printf 'Kernel: %s\nArchitecture: %s\n' "$(uname -r)" "$(uname -m)"
if command -v dpkg >/dev/null; then dpkg --print-architecture; fi
if [[ -r /proc/device-tree/model ]]; then
  printf 'Device tree: '
  tr -d '\000' </proc/device-tree/model
  printf '\n'
fi
awk '/^MemTotal:/ {printf "Kernel-visible RAM: %.0f MiB\n", $2/1024}' /proc/meminfo
printf 'Root device: '
findmnt -no SOURCE /
if [[ -d /sys/dev/block ]]; then
  lsblk -dn -o NAME,SIZE,TYPE | awk '$1 ~ /^mmcblk[0-9]+$/'
else
  echo "Block-device details unavailable"
fi
found=no
for d in /sys/bus/sdio/devices/*; do
  [[ -r "$d/uevent" ]] || continue
  grep -E '^(SDIO_ID|DRIVER|MODALIAS)=' "$d/uevent" || true
  if grep -iq '^SDIO_ID=5653:2060$' "$d/uevent"; then found=yes; fi
done
printf 'Target SDIO ID found: %s\n' "$found"
if [[ -f "/lib/modules/$(uname -r)/build/Makefile" || -f "/usr/src/linux-headers-$(uname -r)/Makefile" ]]; then
  echo 'Kernel build directory present'
else
  echo 'Matching kernel build directory missing'
fi
