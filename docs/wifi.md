# Built-in Wi-Fi on the RK3228A/B

[Home](../README.md) · [Driver source](https://github.com/ricardper/ssv6x5x/tree/d067cbafc32bb3501d1712d21fe36182c771c01f/ssv6020) · [Patch](../patches/0001-ssv6020-header-guard.patch) · [Upstream validation](https://github.com/ricardper/ssv6x5x/blob/491b0aca15a663522ad74d66a6e8b87c4525ac39/docs/VALIDATION.md)

**Result on our box.** The 25 MHz build created `wlan0`, scanned nearby networks and joined a 2.4 GHz access point. A ping bound to Wi-Fi returned all four packets with 15.874 ms average latency. We then used SSH over Wi-Fi with Ethernet disconnected. The helper scripts reproduce those manual steps. They have not yet been run end to end on a second board.

> [!WARNING]
> This is an experimental kernel module. The port's firmware reports version 8768 while the driver expects 11002. The configuration ignores this mismatch and disables the firmware watchdog. Automatic recovery from a firmware hang is limited. A crash can freeze the box. Keep a wired connection, keyboard and recovery media available.

## 1. Match the hardware and kernel

Run commands from the project directory as your normal user. Use Ethernet or the local console initially.

```bash
bash scripts/check-box.sh
df -h /
apt-cache policy linux-image-current-rockchip linux-dtb-current-rockchip linux-headers-current-rockchip
apt-cache show linux-headers-current-rockchip | grep -E '^(Version|Description):'
```

| Check | Our working combination |
| --- | --- |
| System | Armbian Community Resolute, Ubuntu 26.04, `armhf` |
| Radio | SDIO `5653:2060`, class 07, `sdio:c07v5653d2060` |
| Running kernel and headers | `6.18.68-current-rockchip` |
| Hardware interface | `mmc1`, 4-bit, 3.3 V on our board |
| Module | `ssv6x5x.ko` built from the `ssv6020` directory |

**If you booted the original image**, its kernel is 6.18.64. The headers available to us were for 6.18.68. We backed up the boot files and modules and moved the image and device-tree packages together to `26.11.0-trunk.174`. See the [historical upgrade steps](image.md#matching-the-kernel-packages). Use a matched set and boot into that kernel before following this guide. Skip the upgrade if already running the target kernel.

If the ID is missing, check the board configuration before installing anything. An empty `rfkill` list alone cannot identify the chip. If a working driver is already bound, leave it in place.

## 2. Build the driver

Install build tools and the exact headers if needed. Check the package version against the running kernel first.

```bash
sudo apt update
sudo apt install --no-install-recommends git build-essential kmod
sudo apt install "linux-headers-current-rockchip=$(dpkg-query -W -f='${Version}' linux-image-current-rockchip)"
bash scripts/build-wifi.sh slow
```

If APT cannot find the exact version, use the matching headers from your saved packages. Do not substitute newer headers or force a module to load. If the matching build directory is already present, skip the header installation.

The [build script](../scripts/build-wifi.sh) checks the architecture, kernel and SDIO ID. It fetches commit `d067cbafc32bb3501d1712d21fe36182c771c01f`, applies the header patch and checks the [firmware digest](#build-details). It builds with one job to limit memory use. A successful run prints the module path and `vermagic`. The slow build also creates a `verified-build` symlink in `~/.cache/mxq-rk322x` or the equivalent `XDG_CACHE_HOME` location.

## 3. Try it for this boot

```bash
bash scripts/wifi.sh trial
nmcli device status
nmcli device wifi list
```

Look for `25000000 Hz` and a Wi-Fi interface. Press **q** if a list opens in a pager. Replace `wlan0` below with your actual interface name. A hidden debug filesystem may prevent the clock read. On this box we could also check it with `sudo head -n 1 /sys/kernel/debug/mmc1/ios`. Confirm the Wi-Fi host on your own board first.

```bash
sudo nmcli --ask device wifi connect "YOUR NETWORK NAME" ifname wlan0
ip -4 -br addr show wlan0
ping -I wlan0 -c 4 1.1.1.1
```

Enter your password at the local prompt. Try your router's IP if public ICMP is filtered. On another computer on the same LAN, open a new terminal and run `ssh USERNAME@WIFI_IP` using the address above. Disconnect Ethernet only after the wireless SSH session works. Reconnect it before making boot changes.

**If the trial fails**, keep the local console or wired connection. Save relevant lines from `sudo dmesg | grep -iE 'ssv|firmware|sdio' | tail -40` and redact identifiers. Reboot to clear the trial module and its staged files. The trial does not add a boot entry.

## 4. Optional installation for future boots

Run this in the same boot, after a successful trial. Verify the correct Wi-Fi interface is connected. The installer compares the staged module, configuration and firmware with the build and refuses to replace an existing installation.

```bash
bash scripts/wifi.sh install
modinfo -n ssv6x5x
sudo nmcli connection modify "$(nmcli -g GENERAL.CONNECTION device show wlan0)" connection.autoconnect yes
```

After a successful install, reboot from a local console with recovery access. Verify the following with Ethernet disconnected.

```bash
uname -r
lsmod | grep ssv6x5x
nmcli device status
ip -4 -br addr show wlan0
ping -I wlan0 -c 4 1.1.1.1
```

Check SSH again. A cold boot is a separate test. This external module targets one kernel release. A subsequent kernel update needs a new compatible build. Keep the wired fallback.

## Roll back the persistent installation

Only for files created by this installer on `6.18.68-current-rockchip`. From a wired session or the local console, move these files out of the boot paths. These commands keep a backup and leave your saved Wi-Fi profile alone.

```bash
(
  set -e
  k=6.18.68-current-rockchip
  backup=$(sudo mktemp -d /var/backups/mxq-ssv.XXXXXXXX)
  echo "Rollback files in $backup"
  for file in /etc/modules-load.d/ssv6020.conf /etc/modprobe.d/ssv6020.conf \
    "/lib/modules/$k/updates/ssv6020/ssv6x5x.ko" \
    /etc/ssv6020/ssv6x5x-wifi.cfg /lib/firmware/ssv6020/ssv6x5x-sw.bin
  do
    if [ -f "$file" ]; then
      sudo mkdir -p "$backup$(dirname "$file")"
      sudo mv "$file" "$backup$file"
    fi
  done
  sudo depmod -a "$k"
)
```

Reboot when ready. Do not forcibly unload a live module over Wi-Fi.

## Build details

- GCC 15.2 flagged mismatched header guards in [ssv6020_cfg.h](https://github.com/ricardper/ssv6x5x/blob/d067cbafc32bb3501d1712d21fe36182c771c01f/ssv6020/smac/hal/ssv6020/ssv6020_cfg.h#L17-L18). We removed one trailing underscore from `#ifndef` so it agrees with `#define __SSV6020_CFG_H__`.
- The board started at 50 MHz. Compiling with `KCFLAGS=-DSDIO_USE_SLOW_CLOCK` kept the Wi-Fi bus at 25 MHz without changing eMMC timing or installing a device-tree overlay.
- Firmware `image/ssv6x5x-sw.bin` has SHA-256 `ef93a7b50769aede707595afc27d43bf136d4fb9230b9b9dc5b1e39e9583f408`.
- The [trial and installer](../scripts/wifi.sh) use `legacy_probe_reset=0`, `ignore_firmware_version = 1` and `fw_reset = 0`. The [upstream instructions](https://github.com/ricardper/ssv6x5x/blob/491b0aca15a663522ad74d66a6e8b87c4525ac39/docs/INSTALL.md) document a different RK3229 test board.

[LastOne Digital](https://lastone.co.za)
