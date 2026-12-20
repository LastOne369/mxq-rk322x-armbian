#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 LastOne Digital (https://lastone.co.za)
# Start an isolated browser in the local desktop session. No installation.
set -eu
if [[ $EUID == 0 ]]; then echo 'Run as the desktop user.' >&2; exit 1; fi
if [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
  echo 'Open a terminal on the TV box desktop.' >&2; exit 1
fi
command -v chromium >/dev/null || { echo 'Chromium is missing.' >&2; exit 1; }
case "${1:-normal}" in
  normal) opts=() ;;
  software) opts=(--disable-gpu) ;;
  *) echo 'Choose normal or software.' >&2; exit 1 ;;
esac
profile=$(mktemp -d "${TMPDIR:-/tmp}/mxq-chromium.XXXXXXXX")
echo "Isolated profile: $profile"
echo 'For public test pages only. Close Chromium before removing this profile.'
exec chromium --user-data-dir="$profile" --no-first-run --no-default-browser-check \
  --disable-extensions "${opts[@]}" chrome://gpu
