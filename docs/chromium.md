# Chromium on a 1 GB desktop

Our unit installed Chromium 156.0.8078.149 from the Armbian armhf repository. The browser opened, but some pages hung or lost images. We have not confirmed smooth video playback. These tests distinguish startup behaviour from rendering problems.

## 1. Check the package

```sh
apt-cache policy chromium
sudo apt install --no-install-recommends chromium
chromium --version
```

Check the proposed download and disk usage before confirming. The version command alone does not test a graphical launch.

## 2. Compare two launches

On the TV box desktop, close other Chromium windows first. Run one command at a time from the project root. The helper opens `chrome://gpu` in a clean profile and leaves the browser sandbox enabled.

```sh
bash scripts/chromium-test.sh normal
```

Note the Graphics Feature Status. Open a public page with images, scroll, then test one short 480p clip you have permission to play. Check sound, motion and dropped frames. Close Chromium. Repeat with the same page and clip.

```sh
bash scripts/chromium-test.sh software
```

The second launch adds `--disable-gpu`. It may increase CPU load. An improvement is a diagnostic clue, not proof of a universal fix. Each run creates a separate temporary profile. Avoid signing in. Once Chromium has fully exited, remove just the printed temporary directory using your file manager.

## 3. Record what happened

Use `free -h` during playback and check `journalctl -k -b | grep -Ei 'oom|out of memory|killed process|lima|gpu'` locally if the browser disappears. Only share relevant, redacted lines. Report browser version, test mode, resolution and how long playback lasted. No extensions or DRM support are assumed.
