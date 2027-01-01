# FX Channel Indicator 3.3.0

Three additions for the SC LIVE 4's FX unit, for EngineX 5.4.0.6 and 5.4.0.5:

1. **Blinking CUE LED**: the headphone CUE button of the channel the FX is on blinks.
2. **Band mode** (optional). Turn it on in **Settings > Fx > FX Frequency**. The frequency
   slider in the FX bar is then replaced by LOW / MID / HIGH / ALL buttons that combine freely.
   Set it back to `Slider` for the stock control.
3. **Deck frame**: the track overview (album art, title and waveform) and the scrolling waveform
   of the deck the FX is on get a frame on the main screen.

The FX ASSIGN readout of earlier versions is gone: EngineX 5.4 shows the FX channel next to the
effect name itself.

## Deck frame

The frame is on the deck the FX rotary points at: green while the FX is on, white while it's off.
While it's on, the frame pulses gently, once a second, in time with the blinking CUE LED. On MASTER every deck on the screen has it. A deck that isn't on the screen has nothing to
frame; EngineX's box next to the effect name still shows its number.

## CUE LED

While FX is ON and the rotary is on a channel, that channel's headphone CUE
(PFL) LED:

- blinks evenly (0.5 s on, 0.5 s off) when headphone cue is off;
- stays lit with a short dip once a second when headphone cue is on.

With FX off, or the rotary on MASTER (no CUE button), all LEDs behave normally. The blink is done in Engine's mixer controller module, on top of
EngineX's version of it (its stems-mode change is kept).

## Band mode

Tap a band to switch it on or off; ALL turns all three on. The selected bands are green while
the FX is on and white while it is off. With the FX parameter knob on Frequency, turning it
steps through every combination and stops at the ends:

    none, LOW, LOW + MID, MID, MID + HIGH, HIGH, LOW + HIGH, ALL

The bands split at 256 Hz and 2.6 kHz. The effect is kept to the selected ones by a small
library, `lib/libfxbands.so` (source and build script in `src/`), that Engine loads next to
EngineX's hook; see 2.3.0 and 2.3.1 below for how. It checks Engine's build ID and code first
and does nothing on any Engine other than 5.4.0 for SC LIVE 4. The mode is saved to
`/data/enginex/ui/mod-fx-channel-indicator.ini`.

## Settings between the screens and the controller code

Engine's controller code runs in its own QML engine. The Low / Mid / High / All
mode is published as a Planck property, `/GUI/Scripted/EngineXModFxPresets`
(created with `Planck.createProperty`, as EngineX does for its jog
switches), which the FX knob handler reads. The mod's settings file is the
fallback.

## Files

| Mod file | Replaces |
|---|---|
| `MixerChannelCore.qml` | `ControlSurfaceModules/ControlSurfaceModules/MixerChannelCore.qml` (EngineX 5.4.0.5) |
| `DeckBackground.qml` | `Skins/EngineOS/UI/CompositeControls/Deck/DeckBackground.qml` (stock 5.4.0) |
| `WaveformContainer.qml` | `Skins/EngineOS/UI/CompositeControls/Waveform/WaveformContainer.qml` (stock 5.4.0) |
| `FxParameters.qml` | `Skins/Embedded/Views/MainView/Fx/FxParameters.qml` (stock 5.4.0) |
| `SteppedTimeKnobOutput.qml` | `ControlSurfaceModules/ControlSurfaceModules/private/SteppedTimeKnobOutput.qml` (stock 5.4.0) |
| `FxTabContent.qml` | `Skins/Embedded/Views/ControlCenter/Tabs/Preferences/FxTabContent.qml` (stock 5.4.0) |

These replace whole files, so the Mod Hub only accepts this version on Engine 5.4.0. Disable
the mod before updating EngineX OS or Engine.

# History

## 3.3.0: the waveform is framed too

The scrolling waveform of the channel the FX is on has the same frame as its track overview.

## 3.2.0: the frame pulses

The green frame pulses gently in time with the CUE LED. Both now take their timing from the clock.

## 3.1.0: the FX deck is framed

The track overview of the deck the FX is on has a frame, green with the FX on and white with it
off.

## 3.0.2: EngineX 5.4.0.6

3.0.1 crashed Engine at every start on EngineX 5.4.0.6. The band library's helper thread had a
64 KB stack. The thread-local data of every loaded library is taken from that stack, and
EngineX 5.4.0.6's hook has much more of it, so too little was left. The stack is now 512 KB.
The screen and controller files are unchanged.

## 3.0.1

- When EngineX pauses the mods or falls back to stock Engine, it doesn't run their `stop`, so
  Engine kept loading the band library. The script now takes it off the hook line within 2 s, and
  puts it back once the mods are on again.

## 3.0.0: EngineX 5.4.0.5

- Rebased on Engine 5.4.0's and EngineX 5.4.0.5's files.
- Dropped what EngineX does itself: the FX ASSIGN readout (`DJFx.qml` is no longer replaced) and
  the last of the reverse jog code.
- The band library is ported to Engine 5.4.0: the FX unit's three process functions are at
  0xf41c00, 0xf41d28 and 0xf5f4d0. Checked in the emulator with test tones on Echo and
  Reverb tails: unselected bands drop by 30 dB or more.

## 2.0.1

Touching LOW / MID / HIGH / ALL on the screen now works. 2.0.0 used a passive tap
handler, so whatever sits under the FX bar took the touch first. Each preset is
now a MouseArea that takes the touch on press, like Engine's own slider, and it
reaches 30 px above and below the button so it is easy to hit.

## 2.2.0: combining bands

The LOW / MID / HIGH buttons now combine. Tap a band to add it or take it away;
ALL selects all three. The FX knob steps through the combinations in slider
order: LOW, LOW + MID, ALL, MID + HIGH, HIGH.

| Selection | Engine frequency | Effect covers |
|---|---|---|
| LOW | < 256 Hz | the bass |
| LOW + MID | < 2.6 kHz | everything but the top end |
| ALL | centre | everything |
| MID + HIGH | > 256 Hz | everything but the bass |
| HIGH | > 2.6 kHz | the top end |

Engine's frequency control is one slider (lows below the centre, highs above),
so LOW + HIGH without MID and MID on its own can't be made: tapping HIGH while
LOW is on also turns MID on, and a tap that would leave a gap or nothing
changes nothing. MID on its own used to mean "> 484 Hz"; that is now MID + HIGH
at 256 Hz.

## 2.3.0: any combination of bands

LOW / MID / HIGH now combine freely: LOW + HIGH with MID left dry, MID on its own,
anything. Tap a band to switch it on or off (the last one can't go off); ALL turns on
all three. While the FX is on, the selected bands are green; while it's off, white.

The FX knob (on Frequency) steps through every combination and stops at the ends
(2.3.1 adds none at the start, see below):

    LOW, LOW + MID, MID, MID + HIGH, HIGH, LOW + HIGH, ALL

**How.** Engine's frequency control is one filter, so it can't leave the middle dry.
The mod now ships a small library, `lib/libfxbands.so` (source in `src/fxbands.c`),
which Engine loads next to EngineX's hook. It hooks the FX unit's own process function
(dry block in, finished block out), keeps a copy of the dry input,
splits both the dry and the finished sound into three bands with Linkwitz-Riley crossovers
at 256 Hz and 2.6 kHz (the points Engine's own frequency readout uses), and puts them back
together with the effect only in the selected bands. Switching a band fades over 15 ms.
With all three bands on, the effected sound passes through untouched.

In band mode the frequency control stays at its centre. The selection goes to the library
through `/tmp/enginex-fxbands` and is kept in the mod's settings file. The knob handler
nudges the frequency one step to say which way the knob turned; the FX bar reads that,
picks the next combination and puts the frequency back at the centre.

**Loading.** `fx-bands.sh` adds the library to the UI hook line Engine preloads from
(`<hook>:<mod>/lib/libfxbands.so`): `ENGINEX_UI_HOOK` in `/data/enginex/ui-scale.env` on
EngineX 5.3.0.5 and later, `SC5000_UI_HOOK` in `/data/sc5000-custom/ui-scale.env` before
(2.3.2 reads which from Engine's launcher and unit), puts it back if
EngineX rewrites the file, and restarts Engine once if it is running without it (first
enable). On stop it takes the library off the line. USB Audio Out 0.6.3 or later keeps
the library on that line too; older versions overwrite it.

If the library isn't running (another Engine build, or it couldn't hook in), the bar
falls back to 2.2.0's combinations. `/tmp/enginex-fxbands.status` says whether it hooked
in (`installed=1`). Tested in the emulator (the band split measured on Engine's own FX
chain); not hardware-validated yet.

## 2.3.1: the bands actually apply; none selected

2.3.0's library sat on the FX chain function EngineX wraps, which turned out to see the
sound after the effect had already been mixed in: it put "effected" bands back over
"effected" bands, so every band always sounded on. 2.3.1 hooks the FX unit's own process
function instead (Engine 5.3.0 for SC LIVE 4 has three versions of it, at 0xe78008,
0xe78130 and 0xe9f73c), whose input is the clean channel signal; measured on an echo tail
in the emulator, unselected bands now drop by 22 to 37 dB. It no longer depends on
EngineX's FX hook. FX units that are idle (output equal to input) are left alone.

Every band can be switched off now: tap the last lit band, or tap ALL when all three are
on. With none selected the effect isn't heard (it keeps running, so its tail comes back
with the first band). The knob order starts at none:

    none, LOW, LOW + MID, MID, MID + HIGH, HIGH, LOW + HIGH, ALL

## 2.3.2: EngineX 5.3.0.5

EngineX 5.3.0.5 renamed the variable Engine preloads from (`ENGINEX_UI_HOOK`), moved the
file it's read from (`/data/enginex/ui-scale.env`) and moved its hook
(`/etc/enginex/libengine-ui-hook.so`). 2.3.1 still wrote the old line to the old file, so
on 5.3.0.5 the band library never loaded and the bar fell back to 2.2.0's combinations: no
LOW + HIGH, no MID alone, no "none". 2.3.2 works out which scheme the installed EngineX uses
(from Engine's launcher and its unit) and writes that; 5.3.0.4 is handled as before.
`sh fx-bands.sh status` shows the file and variable it uses and whether Engine has the
library.

## 2.4.0: rebased on EngineX 5.3.0.5

Built on EngineX 5.3.0.5-r1's screen files. `DJFx.qml` now carries 5.3.0.5's changes (the FX
selector's auto-commit and " (PX)" names) along with the mod's. The mod no longer ships
`JogWheel.qml` and `GlobalAssignmentConfig.qml`: they were copies of a 5.3.0.5 pre-release,
and installing them switched off what the release added to those files (BPM decimals,
pitch-bend beat jump, restore BPM on unsync, Mixstream FX). Reverse jog is in EngineX's own
Settings > Device on 5.3.0.5.

2.3.2 still didn't load the band library on an SC LIVE 4. There EngineX installs from its data
bundle: Engine's unit sets `ENGINEX_UI_HOOK` itself and the launcher is
`/data/enginex/bundle/bin/engine-ui-guard`, not the `/etc/enginex` copy 2.3.2 looked for. Not
finding it, 2.3.2 assumed 5.3.0.4 and wrote `SC5000_UI_HOOK`, which 5.3.0.5 ignores. 2.4.0 reads
the variable from Engine's unit (`systemctl show engine.service -p Environment`) and only falls
back to the launcher (now including the bundle's). Checked in the emulator with 5.3.0.5's
screens and hook: the library installs, and LOW + HIGH sends mask 5 with MID left dry.
