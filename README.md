# Armbian on the MXQ Pro / MBOX RK322x

**[LastOne Digital](https://lastone.co.za) · South Africa**  
[Download XFCE (640 MiB)](https://github.com/armbian/community/releases/download/26.11.0-trunk.137/Armbian_community_26.11.0-trunk.137_Rk322x-box_resolute_current_6.18.64_xfce_desktop.img.xz) · [Verify the image](docs/image.md) · [Install Armbian](docs/board.md) · [Get Wi-Fi working](docs/wifi.md) · [Contribute](CONTRIBUTING.md)

We converted a 1 GB Android TV box into an Armbian XFCE desktop. It now boots from its 8 GB eMMC, plays sound over HDMI and accepts SSH connections over the **built-in Wi-Fi**. This repository documents the conversion and includes our SSV6020 build fix and installation scripts.

> [!IMPORTANT]
> Check the board inside the box. The same MXQ Pro label appears on several designs. Our unit reports **RK3228A/B**, **eMMC** and **SDIO `5653:2060`**. The Wi-Fi instructions target 32-bit `armhf` running `6.18.68-current-rockchip`. A different radio or storage type needs its own procedure.

## What worked on our box

| Feature | Result |
| --- | --- |
| Boot | First boot from a 16 GB USB stick after a U-Boot change. Full internal installation with ext4. |
| Ethernet | Wired SSH and internet access worked during setup. |
| **Wi-Fi** | Scanned, joined a 2.4 GHz network and returned 4 of 4 pings through `wlan0`. Average latency was 15.9 ms. SSH worked with Ethernet unplugged. |
| Wi-Fi at boot | Boot configuration installed. Independent cold-boot confirmation is still pending. |
| HDMI | Desktop, test voice and MPV audio worked. |
| Video | MPV played a 240p stream smoothly in a small window with X11. Fullscreen video stuttered while sound continued. [Media notes](docs/media.md) |
| Chromium | Installed. Some pages froze or lost images. [Browser diagnostics](docs/chromium.md) |
| **Bluetooth** | Unavailable on this unit. No controller was detected. The board may lack a Bluetooth chip. |
| **Wi-Fi Direct and casting** | Both untested on Armbian. See the [test checklist](CONTRIBUTING.md). |

## Start with the step that fits your box

### Still running Android

1. Read the [board and recovery guide](docs/board.md) before changing internal storage. A full eMMC installation erases Android and its recovery.
2. Get the [original Armbian Community release](https://github.com/armbian/community/releases/tag/26.11.0-trunk.137). The [image guide](docs/image.md) includes the exact filename, SHA-256 and Windows instructions. On Linux, `bash scripts/download-image.sh` downloads and verifies it in the current directory.
3. Boot from external media first and confirm the board type, storage and wired access. The original image starts on kernel **6.18.64**. We built and ran Wi-Fi on **6.18.68**.

### Already running Armbian

Run these commands on the box over Ethernet or from a local terminal. If you downloaded the project ZIP, open its extracted folder and run only the last line.

```bash
git clone --depth 1 https://github.com/LastOne369/mxq-rk322x-armbian.git
cd mxq-rk322x-armbian
bash scripts/check-box.sh
```

For an exact match, follow the [Wi-Fi guide](docs/wifi.md) through **build → trial → connection check → optional install**. The build downloads the [pinned Linux 6.18 port](https://github.com/ricardper/ssv6x5x/tree/d067cbafc32bb3501d1712d21fe36182c771c01f), applies our [GCC 15 header fix](patches/0001-ssv6020-header-guard.patch) and selects a **25 MHz SDIO clock**. The firmware workaround remains experimental. Keep a local recovery route available.

## Does your board have Bluetooth?

Please [fork this project](https://github.com/LastOne369/mxq-rk322x-armbian/fork) if your board has a Bluetooth chip. Add the PCB revision, chip marking, working configuration and pairing results. [Contributions](CONTRIBUTING.md) for other boards, Wi-Fi Direct and Windows casting are welcome.

## Credits and licence

Thanks to [Armbian Community](https://github.com/armbian/community), the [RK322x maintainers](https://forum.armbian.com/topic/34923-csc-armbian-for-rk322x-tv-box-boards/), [Ricardo de Araujo Pereira](https://github.com/ricardper/ssv6x5x), [OpenIPC](https://github.com/OpenIPC/ssv6x5x) and iComm/SSV.

© 2026 [LastOne Digital](https://lastone.co.za) · [GPL v2](LICENSE) for our original contributions · [Third-party notices](NOTICE.md)  
**Belief is Key.**
