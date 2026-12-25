# QUASAR: an Electronic Sci-Fi Music Player in Max/MSP/Jitter

A music player whose whole picture is made from the sound that is playing. Three tracks, three worlds: a ray-traced black hole, a hyperspace tunnel and a night city on Titan. Every ring of light, wall panel and tower is a piece of the live spectrum.

It plays its own three tracks or any audio files you drop on it. Hold a key and time slows down, the low end leaves through the airlock, or the beat starts to repeat.

![World 1, Singularity](assets/world1_singularity.jpg)

| ![World 2, Hyperspace](assets/world2_hyperspace.jpg) | ![World 3, Titan City](assets/world3_titan_city.jpg) |
|---|---|

## Run it

1. Open `quasar_player.maxpat` in **Max 9** (tested in 9.1.5 on macOS, Apple silicon). Only built-in objects are used, so there is nothing to install.
2. Press **SPACE**.
3. Drop music files or a folder on the picture, or press **L**. Files you put into `tracks/` are in the playlist the next time you open the patch.

| Key | What it does | Mouse |
|---|---|---|
| `SPACE` | play / pause. The tape brakes and spins up again | click inside the orbit |
| `←` `→` | 5 seconds back / forward | click or drag the orbit |
| `N` `P` | jump to the next / previous track through hyperspace | arrows, or a title in the list |
| `Z` (hold) | **GRAVITY**: time slows to half speed, the pitch falls one octave, the light turns red | GRAVITY pad |
| `X` (hold) | **VACUUM**: the low end disappears, the sound floats in a long space, the colour drains | VACUUM pad |
| `C` (hold) | **GLITCH**: the beat repeats, shorter and shorter, and the picture tears | GLITCH pad |
| `1` `2` `3` `0` | choose a world, `0` = the world of the track | WORLD |
| drag | look around | drag anywhere |
| `↑` `↓` | volume | VOLUME |
| `L` `O` `F` | load, loop one / all, full screen (`ESC` returns) | LOAD, LOOP, FULL |
| `R` `S` | record what you hear, with the effects, to `recordings/`; save a picture there | REC |
| `H` | hide the interface. It also fades by itself when the mouse rests | |

The big ring is the **orbit**: one turn is the whole track. Its bars are the loudness of the file, the bright part has been played, and the line inside it is the live spectrum.

## What you see is what you hear

The analysis listens *after* the effects. Slow the tape and the worlds slow down; take the bass out and the city loses its towers beside the avenue.

| World | Pitch | Time | Loudness | Kick | Snare |
|---|---|---|---|---|---|
| **1 Singularity** | angle around the disc | distance from the black hole | light | a ring of light that travels outwards | the jets |
| **2 Hyperspace** | height on the wall, floor = low | depth of the tunnel | light | a gate of light | pink arches |
| **3 Titan City** | distance from the avenue | distance ahead | height of the towers | a lit cross street | |

## How it works

```
 buffer~ A ─┐
            ├─► gen~ deck ────► gen~ effects ──┬─► dac~
 buffer~ B ─┘   tape inertia,   filters,       │
                seek, loops     8-line reverb  └─► gen~ ears
                                                   64 bands + beat pulses
                                                         │ buffer~ qz_tap
                                                         ▼ once per frame
 jit.pwindow                                       v8 quasar.js
      ▲                                            playlist, mouse, keys,
      │                                            interface drawing
      │                                                  │
      │                                                  ▼
 final picture ◄── bloom ◄── world shader ◄─────── sound history
 lens, orbit,                (one of three)        72 × 512 texture,
 interface                                         8.5 s of spectrum
```

| File | Role |
|---|---|
| `quasar_player.maxpat` | the patch. It opens as the player; `Cmd-Alt-E` shows the engine room |
| `quasar.js` | the control room (`v8`): playlist, two-deck transport, spectrum history, interface, mouse and keyboard |
| `qz_scan.js` | reads each new file in small slices: loudness overview, tempo and beat position |
| `qz_font.js` | the lettering, a single-line vector alphabet drawn for this player |
| `qz_world1…3.jxs` | the three worlds (GLSL) |
| `qz_bloom_*.jxs`, `qz_final.jxs` | glow, lens, colour, the orbit, and the interface |
| `source/*.genexpr` | the three `gen~` sound modules as plain text (they are embedded in the patch) |
| `tracks/` | the three tracks and `tracks.json` (title, tempo, key and world of each file) |
| `tools/render_tracks.cpp` | the synthesiser that made the three tracks |
| `tools/build_patch.py` | builds the patch from the sources |

**Sound.** The deck reads two `buffer~`s with cubic interpolation. Speed has inertia, so pause and play sound like a tape machine. The tape keeps running under a GLITCH loop, so the music comes back in time. With no effect active the output is bit-identical to the decoded file (checked by subtracting a recording from its source). The analysis is a bank of 64 constant-Q band-pass filters from 32 Hz to 16 kHz, seven per octave, plus three onset detectors.

**Picture.** World 1 bends every light ray step by step with the photon equation of a Schwarzschild black hole. World 2 is an analytic six-sided tunnel. World 3 walks each ray through a grid of towers and adds one mirror ray for the wet streets. The interface is drawn into a matrix and becomes part of the 3D picture, so it glows, bends and tears with it. If the frame rate drops, the player lowers the resolution of the world by itself.

**Music.** The three tracks are original and fully synthesised by `tools/render_tracks.cpp`, with no samples:

1. **Event Horizon**, 90 BPM, C minor. A descending lament bass (C, B♭, A♭, G). At the end the whole mix slows down and sinks in pitch, as light does near a black hole.
2. **Lightspeed**, 174 BPM, G minor. Drum and bass.
3. **Titan After Dark**, 108 BPM, E Dorian. Synthwave with a slow brass theme.

## Play it from other patches

Every control is also a message to `[send quasar]`, so a sensor, a MIDI controller or an OSC input can play the player:

```
play · pause · next · track 2 · seek 0.5 · gravity 0.7 · vacuum 0.3 · glitch 1 · world 3 · volume 0.8 · record 1
```

## Limits

- Tempo detection expects a steady beat and may report half or double the tempo. For your own files you can write the tempo into `tracks/tracks.json`.
- Each track is loaded into memory, so very long files (an hour or more) need a lot of it.
- The worlds need a real GPU. On an Apple M5 a frame takes 2 to 8 ms.
- Windows is not tested.

## License

MIT, for the code and the three tracks.
