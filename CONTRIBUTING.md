# Help test another MXQ board

[LastOne Digital](https://lastone.co.za) welcomes working fixes and reports of differences between boards. [Fork the repository](https://github.com/LastOne369/mxq-rk322x-armbian/fork), make a separate branch, then open a pull request with the change and the evidence. You can also [open an issue](https://github.com/LastOne369/mxq-rk322x-armbian/issues/new).

## Next checks

- [ ] **Wi-Fi Direct** — confirm P2P client and group-owner capability with `iw list`. Record whether discovery and an actual peer connection succeed. The `p2p-dev-wlan0` entry alone proves neither.
- [ ] **Windows 11 casting** — configure a compatible Miracast receiver on Armbian, then test discovery with **Windows + K**, pairing, mirrored video, TV audio and reconnection. Record resolution, delay and dropped frames. Use a local keyboard or Ethernet before experimenting with Wi-Fi services.
- [ ] **Bluetooth variants** — if your box has a Bluetooth chip, please fork the project and add board-specific instructions. Include the chip marking, firmware source, interface, controller detection, pairing and a successful reconnect. Our unit did not expose a controller. The Android settings toggle and Linux Bluetooth protocol messages alone do not establish hardware support.
- [ ] **Cold boot** — check Wi-Fi after a complete power-off with Ethernet disconnected. Confirm SSH and internet connectivity.
- [ ] **Fullscreen video** — report output mode, video dimensions, frame drops and A/V sync with MPV.
- [ ] **USB file sharing** — verify a spare USB drive and read access from a Windows client before testing writes.

## What to include

Use the output of `bash scripts/check-box.sh` plus the PCB marking, storage type, kernel, test steps, expected behaviour and actual result. Report which changes survive a restart. Please state whether a test used stock Android or Armbian.

Remove any personal details, IP addresses, network names, passwords, serial numbers, MAC addresses and QR codes. Keep backups, full disk images, private configuration and compiled drivers out of submissions. Include source, licences and attribution for any new code.
