# The original 640 MB download

[Download the compressed XFCE image from Armbian Community](https://github.com/armbian/community/releases/download/26.11.0-trunk.137/Armbian_community_26.11.0-trunk.137_Rk322x-box_resolute_current_6.18.64_xfce_desktop.img.xz) · [Release page](https://github.com/armbian/community/releases/tag/26.11.0-trunk.137)

| Property | Original desktop image |
|---|---|
| File | `Armbian_community_26.11.0-trunk.137_Rk322x-box_resolute_current_6.18.64_xfce_desktop.img.xz` |
| Compressed size | 671,172,036 bytes (640.08 MiB) |
| System | Armbian Community 26.11.0-trunk.137 · Ubuntu 26.04 Resolute · XFCE · armhf |
| Kernel in the image | `6.18.64-current-rockchip` |
| SHA-256 of the compressed file | `797d90c83d363ee55b12b96f5bd51de959f740602bce05831411f7654d065bc7` |

This is the **whole compressed operating-system image**. The file name, length and digest come from [GitHub release asset 773154202](https://api.github.com/repos/armbian/community/releases/assets/773154202). We matched the build to the box’s original OS and kernel reports. The laptop’s original download has not been independently hashed for this project.

## Pull directly from GitHub

Use the download link above on Windows. For a Linux download from this project's root, run

```bash
bash scripts/download-image.sh
```

The helper uses curl and SHA-256, checks an existing download instead of overwriting it, and saves the verified archive in the current directory. It writes no installation media. The image stays on Armbian's GitHub release. If the Armbian website is offline, this link can still work while GitHub hosts the asset.

## Verify before use

On Windows, open Command Prompt in the download directory and run

```bat
certutil -hashfile "Armbian_community_26.11.0-trunk.137_Rk322x-box_resolute_current_6.18.64_xfce_desktop.img.xz" SHA256
```

The entire result must match the digest above. On Linux, put the compressed file alongside this project's `SHA256SUMS` and run

```sh
sha256sum -c SHA256SUMS
```

Use the checksum on the original `.img.xz` file, before extracting it. Stop on a mismatch. If a rolling build disappears, a new download needs its own verified checksum and compatibility test. Keep an untouched offline copy of the original download.

## Matching the kernel packages

The box first booted kernel 6.18.64. The available headers were for 6.18.68. After the module built, the kernel image and device trees were updated together to package version 26.11.0-trunk.174. The new kernel was confirmed with `uname -r`. A kernel update can break boot on this hardware. Do not change a working system just to match these historical versions. Never force a mismatched module to load.

### Reproducing our package combination

On the box, start with Ethernet, a verified backup and bootable recovery media. The version below is historical. First check the package descriptions and simulate the change.

```bash
sudo apt update
v=26.11.0-trunk.174
apt-cache show "linux-image-current-rockchip=$v" "linux-headers-current-rockchip=$v" "linux-dtb-current-rockchip=$v" | grep -E '^(Package|Version|Description):'
apt -s install "linux-image-current-rockchip=$v" "linux-dtb-current-rockchip=$v" "linux-headers-current-rockchip=$v"
```

Stop if any package is unavailable, if the kernel versions differ, or if unrelated packages would be removed. Use compatible saved packages or keep your existing kernel. The image download does not include these later packages.

Only on a matching RK322x system with recovery available, after checking free space and the proposed changes, the equivalent combined installation is

```bash
v=26.11.0-trunk.174
sudo apt install "linux-image-current-rockchip=$v" "linux-dtb-current-rockchip=$v" "linux-headers-current-rockchip=$v"
```

Wait for the prompt and check for errors. After a successful installation, reboot and check `uname -r` for `6.18.68-current-rockchip`. Then follow the [Wi-Fi guide](wifi.md).

[LastOne Digital](https://lastone.co.za)
