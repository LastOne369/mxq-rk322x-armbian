# HDMI sound and playback

[Home](../README.md) · [Chromium](chromium.md)

## Select the TV output

Our TV was connected by HDMI, but the first player used S/PDIF. Run these commands as the signed-in desktop user. Check the output names before changing anything. The numeric IDs can change between boots.

```bash
sudo apt install --no-install-recommends alsa-utils pulseaudio-utils mpv
aplay -l
pactl list short sinks
pactl get-default-sink
```

Save the previous default name if you want to switch back. On our unit the HDMI sink was `alsa_output.platform-hdmi-sound.hdmi-stereo`. With the TV volume low, run the following only if the name matches.

```bash
(
  set -e
  tv=alsa_output.platform-hdmi-sound.hdmi-stereo
  pactl set-default-sink "$tv"
  pactl set-sink-volume "$tv" 40%
  pactl set-sink-mute "$tv" 0
  paplay --device="$tv" /usr/share/sounds/alsa/Front_Center.wav
)
```

We heard the test voice through the TV. For another output, run `pactl set-default-sink "PREVIOUS_NAME"` with its actual name.

## MPV on a 1 GB box

In the local XFCE terminal, replace the sample path with your own local file or a playlist you have permission to play.

```bash
mpv --vo=x11 --hls-bitrate=min --cache=yes --cache-secs=20 \
    --cache-pause-initial=yes --cache-pause-wait=8 "$HOME/Videos/sample.m3u"
```

Start windowed. Press **f** to toggle fullscreen and **q** to quit. If controlling the same desktop over SSH, the tested box used `DISPLAY=:0` before the command. Other desktops may differ.

On our box a 426 × 240 H.264 stream played smoothly in a small window with X11. The image stuttered at fullscreen while the sound continued. Check the change in dropped frames over time and the available cache before concluding Wi-Fi is the problem. VLC 3.0.23 exited with a bus error in our trials. We have no confirmed fullscreen fix.

[MPV manual](https://mpv.io/manual/stable/) · [LastOne Digital](https://lastone.co.za)
