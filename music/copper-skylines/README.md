# Copper Skylines — original melodic EDM (unreleased candidate)

132 BPM, 68 bars / 125.45 s including render tail. B-minor harmonic color: Bm9 / Eadd9 / Gmaj7 / F#7, with a D-major/Aadd9 pivot in the second drop. Written from scratch as a 14-instrument LMMS project, 572 patterns / 2,685 notes, with eight distinct hook phrases, syncopated Reese/sub replies, a contrasting half-time breakdown, acoustic snare ghost hits and a second drop reharmonization. Different instrumentation and harmonic movement from the prior Polar Meridian preview. Uses the pinned official CC0 LMMS asset library (four lead/bass/pad presets plus samples; precise hashes in manifest). No sampled song recordings, vocals or copied melodies. The instrument template contains only prior synth settings, no note events; CC0 preset origins and previous source settings are recorded in the existing Polar Meridian source directory.

## Reproduce
- Windows PowerShell 7 + LMMS 1.2.2.
- Run `pwsh -File render.ps1 -Build D:\path\new-build`; use `-PrepareOnly` to open an editable MMP after source assets are downloaded/verified.
- Regenerate score using `pwsh -File compose.ps1 -Template instrument-template.mmp -AssetDir D:\path\new-build\cc0 -Out score.mmp` after assets are available. `score.mid` is the original musical note data; standard MIDI percussion/programs are approximations, the LMMS MMP preserves exact plugins/mix.
- `python export-midi.py score.mmp score.mid`. The output audio is intentionally not committed. Sample binaries and rendered files are local only.
- General production references only: [NIVIRO reverb tutorial](https://www.youtube.com/watch?v=6798q0FXV84), [Avicii studio session](https://www.youtube.com/watch?v=-dIcuU58Oy8), [LMMS Triple Oscillator](https://docs.lmms.io/user-manual/instruments/triple-oscillator).

## Verification
Dedicated Windows LMMS CLI rendered the actual original project on 2026-12-24. WAV stereo PCM16 44.1 kHz, 125.4545 s, peak -1.84 dBFS, RMS -20.53 dBFS, clipped samples 0. RMS intro -26.51, build1 -20.43, drop1 -18.69, breakdown -28.43, drop2 -18.69 dBFS. Render SHA256 ffdad1324cf4f5ce7fc9629c0c454e48c5a247e6dfc59f36e164f183cb5de632. The current execution cannot ingest audio for listening, so auditory comparison against the actual latest two published tracks (Neon Tidelock / Lunar Switchyard) is unverified and publication is on hold. No public release, playlist or Discord update has been made.
