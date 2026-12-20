# From Android to Armbian on our MXQ Pro

[Home](../README.md) · [Original image](image.md) · [Armbian RK322x maintainer guide and Multitool](https://forum.armbian.com/topic/34923-csc-armbian-for-rk322x-tv-box-boards/)

> [!CAUTION]
> Replacing the bootloader can prevent Android and USB boot. A full eMMC installation erases Android, recovery and user data. Have a verified backup and a recovery route independent of Android. Our team tested recovery communication and sample reads. A complete Android restoration remains untested.

## 1. Identify the hardware

The Android name was MBOX / rk322x_box. Armbian reported RK3228A/B and approximately 1 GB RAM. We saw 7.28 GiB of usable eMMC hardware capacity plus two 4 MiB boot areas. The exact A or B variant and PCB revision remain uncertain. Our Wi-Fi function reported `sdio:c07v5653d2060`.

Photograph the board markings with power disconnected and check the storage type against the maintainer guide. If your board uses NAND, a different SoC or a different boot layout, do not use these eMMC steps. A matching case or a “5G” label is insufficient.

## 2. Protect the original system

- Copy personal data off the box. Make a full backup using the recovery method for your board. Preserve any separate boot partitions and record exactly what the backup contains.
- Keep two copies on separate media. Compare their sizes and SHA-256 checksums. Our raw user-area file was 7,818,182,656 bytes. The boot partitions were saved separately later, after the U-Boot change.
- On the test unit we used Rockchip USB recovery with RKDevTool 2.86 and a compatible temporary loader. Verify that the PC can recognise the device in recovery without Android USB debugging. ADB, Loader and MaskROM are distinct modes.
- **Offset warning.** A 64 KiB read at the beginning in the Android loader matched offset 4 MiB of our raw image. After entering MaskROM and loading the temporary loader, a 64 KiB read at the beginning matched raw offset zero. Record which mode produced the backup. Never assume a write address carries across modes.

## 3. Prepare the USB stick

1. [Download and verify the XFCE image](image.md). Extract the `.img.xz` archive to an `.img` file. Keep the compressed original off the stick.
2. In a disk image writer such as [Rufus](https://rufus.ie/), select the spare USB stick by size and name. We used a 16 GB stick. Write the image in raw/DD mode if offered. This replaces the contents of that stick.
3. Safely eject it. Connect HDMI, a USB keyboard, Ethernet and the fully inserted stick before powering on with the original supply.

### When stock Android starts instead

Our stock bootloader did not start the image directly. Follow the maintainer's board-specific bootloader procedure linked above. We used a Multitool-derived U-Boot on internal eMMC. That step modified internal storage **before** the first Linux USB boot. Removing the stick afterwards does not guarantee an Android boot.

For comparison only, our 512 MiB Multitool image contained a `LOADER` header at byte 8,388,608. We saw the same identifier at raw sector 16,384 on our own pre-change dump. These identifiers alone cannot establish compatibility. Do not write an entire Multitool image, copy offsets to another board or use an unrelated sample loader from RKDevTool.

## 4. Configure and confirm external boot

At first boot, press Enter when prompted. Set the root password, create an ordinary account with a separate password and set your locale and time zone. In the local terminal run

```bash
findmnt -no SOURCE /
lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS
df -h /
sudo rk322x-config
```

On our unit the USB root was `/dev/sda1`. Choose settings based on your board. Our choices were the conservative RK3228A profile, eMMC, default RAM speed, default LED layout and no extra eMMC timing optimisations. The saved overlay line was `overlays=emmc led-conf-default`. Leave the stick in for the configuration reboot. Confirm stable display, keyboard and network access before continuing.

## 5. Optional internal installation

Only continue if the external system is stable, the internal destination is unambiguous, your backups are safe and you accept losing Android. You can keep running from USB.

1. Repeat `lsblk` and `df -h /`. Check the **used** Linux space fits on eMMC with room for updates. Do not clone a 16 GB USB disk directly onto an 8 GB eMMC.
2. Run `sudo armbian-install`. Choose the verified internal device, **Full install to this device (boot + system)** and **ext4**. We left root encryption off. Device names can change.
3. Read the erase prompt carefully. Cancel if the target differs. During installation, keep power connected and wait for success.
4. Shut down cleanly with `sudo poweroff`. When the box is off, remove the stick and power it on again. Run `findmnt -no SOURCE /` and `df -h /`. We saw `/dev/mmcblk2p1` with about 7.1 GiB formatted.

Keep the bootable stick for recovery. Continue with the [kernel package notes](image.md#matching-the-kernel-packages) and [Wi-Fi guide](wifi.md).

[LastOne Digital](https://lastone.co.za)
