# EngineX mods for the Denon SC LIVE 4

Mods for [EngineX OS](https://github.com/Cd1s/EngineX-OS) on the Denon DJ SC LIVE 4, built for EngineX 5.4.0.6 and 5.4.0.5 (Engine OS 5.4.0). Install them through the Mod Hub in the EngineX web console. Except for USB Audio Out, the Mod Hub only accepts them on Engine 5.4.0; on EngineX 5.3.0.5 keep the earlier versions.

| Mod | Version | What it does |
|---|---|---|
| [USB Audio Out](usb-audio-out/) | 0.9.0 | Sends the master (before the master volume, with EngineX's master effects) to a computer on the USB-B port as a 48 kHz stereo sound card input. |
| [FX Channel Indicator](fx-channel-indicator/) | 3.3.0 | Frames the track overview and scrolling waveform of the deck the FX unit is on, blinks that channel's CUE LED, and adds a band mode for the FX frequency control (LOW / MID / HIGH in any combination, LOW + HIGH included, green while the FX is on). |
| [System Stats](system-stats/) | 1.2.0 | CPU use, RAM use and CPU temperature next to the clock. |
| [Hardware Diagnostics](sc-diagnostics/) | 1.3.0 | A test app for the deck's hardware: controls light up as you use them, LED and pad colour tests, jog displays, tones to Main/Booth/Phones with input meters, screen patterns and a touch grid. Start it from Settings > ABOUT / UPDATE or http://<deck-ip>:8092/. Engine stops while it runs and comes back on EXIT (or hold BROWSE for 3 s). |
| [rekordbox](rekordbox/) | 1.2.0 | Runs the XDJ-RX3 rekordbox player ([rblive4](https://github.com/Malphite31/rblive4)) on the deck. Start it from Settings > ABOUT / UPDATE, under Hardware Diagnostics, or http://<deck-ip>:8093/. Engine stops while it runs and comes back when you hold SHIFT + BACK for 2 s. You make its pack once from your own XDJ-RX3 files with a small Python app that also sends it to the deck. |

## Updating from EngineX 5.3

1. **Uninstall Streaming Icons.** It is retired: EngineX 5.4 shows each track's own service icon in the browser and on the decks. Left installed, the old version would put its 5.3 screen files over EngineX's newer ones.
2. Disable the other mods and update EngineX, then upload the new versions (they replace the old ones in place) and enable them. Settings and the rekordbox pack stay on the deck.

The FX ASSIGN readout is gone from FX Channel Indicator for the same reason: EngineX 5.4 shows the FX channel next to the effect name. The last Streaming Icons is in this repo's history at commit `f0e522c`.

`tools/streaming/` has the diagnostic scripts used to debug the streaming services (they mask tokens and passwords in their reports).

## Building

FX Channel Indicator, System Stats, Hardware Diagnostics and rekordbox change some of Engine's own QML. Engine's QML belongs to inMusic, so this repo only stores the changes, as patches against the stock files, and you build the packages from your own firmware. The easiest way to get the stock files is the [EngineOS Emulator](https://github.com/jonathanrobichaud4/EngineOS-Emulator):

```sh
sudo ~/EngineOS-Emulator/emu.sh dump-qml ~/engine-qml     # stock QML from your firmware
./build.sh ~/engine-qml ~/enginex-5.4.0.6-pack/en   # -> dist/<mod>-<version>.tar.gz
```

The second folder is EngineX 5.4.0.6's UI pack: on a deck it's `/data/enginex/ui/packs/en`, or build it from EngineX's source at tag v5.4.0.6 with `tools/ui-mod/build_packs.py --qrc ~/engine-qml --out ~/enginex-5.4.0.6-pack --release`. Files EngineX changes are patched against the pack; each mod's `patches/enginex-base` lists them. The rest are patched against stock Engine QML (the first argument).

The patches are made against Engine 5.4.0 for SC LIVE 4. Upload the packages in `dist/` through the Mod Hub.

USB Audio Out has no Engine code in it and works as is from its folder. Hardware Diagnostics and rekordbox install the same About tab, which shows each one's entry when that mod is installed, so either can be installed alone or both together. rekordbox's prebuilt parts (launcher, rblive4's shims, patched DirectFB) are rebuilt with `rekordbox/src/build.sh`. USB Audio Out's `lib/534`, `lib/535`, `lib/535r1`, `lib/5405` and `lib/5406` hooks are EngineX's `libengine-ui-hook.so` (v5.3.0.4-r5, v5.3.0.5-beta1, v5.3.0.5-r1, v5.4.0.5, v5.4.0.6) built with `premaster-tap.patch` / `premaster-tap-535.patch` / `premaster-tap-535-r1.patch` / `premaster-tap-5405.patch` / `premaster-tap-5406.patch`. EngineX was MIT licensed up to 5.3 (`usb-audio-out/LICENSE-EngineX`) and is GPL-3.0-or-later with an extra permission since 5.4.0.5, so the `lib/5405` and `lib/5406` hooks and their patches are under that licence (`usb-audio-out/LICENSE-EngineX-5.4`). The same licence covers the EngineX lines quoted in the patches made against EngineX's screen files.

## Testing without a deck

The [emulator](https://github.com/jonathanrobichaud4/EngineOS-Emulator) runs Engine and EngineX on a PC, with the whole control surface in a browser, so mods can be tried before they go on the deck.
