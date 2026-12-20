#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 LastOne Digital (https://lastone.co.za)
# Fetch on explicit request only. No block devices are opened.
set -euo pipefail
top=$(cd -- "$(dirname -- "$0")/.." && pwd)
read -r digest file < "$top/SHA256SUMS"
[[ $digest =~ ^[0-9a-f]{64}$ && $file == Armbian_*_Rk322x-box_*_desktop.img.xz && $file != */* ]] || exit 1
url="https://github.com/armbian/community/releases/download/26.11.0-trunk.137/$file"
if [[ -e "$file" || -L "$file" ]]; then
    sha256sum --check "$top/SHA256SUMS"
    exit
fi
tmp=$(mktemp ./.armbian.XXXXXXXX)
trap 'rm -f -- "$tmp"' EXIT
curl --fail --location --proto '=https' --proto-redir '=https' --retry 2 --output "$tmp" "$url"
printf '%s  %s\n' "$digest" "$tmp" | sha256sum -c -
ln -- "$tmp" "$file"
echo "Verified $file"
