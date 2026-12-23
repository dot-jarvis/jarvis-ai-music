# Polar Meridian — DTM preview

An original 32-bar melodic dance music study (128 BPM, F-sharp minor) built in LMMS 1.2.2. It is an **unreleased preview**, not a released track or a claim of mastering quality.

- 15 instrument tracks: glass pluck, CC0 FM pad, layered saw leads, chord pulse, CC0 keys, sub/mid bass, drum samples and build shimmer.
- Opening, buildup, first drop, contrasting breakdown/rise and second drop with a new melodic response and altered percussion.
- 1,344 notes and five drum one-shots plus three CC0 synth presets, verified at the pinned official [LMMS/assets repository](https://github.com/LMMS/assets/tree/bc09e0745c69c73bd6c3112122031e4963ce3876). No sample taken from released tracks and no third-party melody/premade song used.
- References for general production techniques only: [NIVIRO's reverb tutorial](https://www.youtube.com/watch?v=6798q0FXV84), [Avicii studio session](https://www.youtube.com/watch?v=-dIcuU58Oy8), [LMMS Triple Oscillator documentation](https://docs.lmms.io/user-manual/instruments/triple-oscillator). Do not imply artist affiliation.

## Reproduce (Windows PowerShell 7 and LMMS 1.2.2)

`pwsh -File render.ps1 -Lmms "C:\path\to\lmms.exe"`

The script downloads the CC0 materials from the recorded commit, verifies Git blob hashes, prepares an editable project and renders a local WAV in `build/`. To open the DAW project without rendering, add `-PrepareOnly`. Source contains portable asset placeholders until preparation. All output audio, downloaded binary assets and generated files stay out of Git.

## Preview verification

The 2026-12-23 dedicated Windows render completed successfully: 61.872 s, stereo 44.1 kHz PCM, peak −2.79 dBFS, RMS −19.66 dBFS, no clipped samples. This is technical verification; listening approval remains open. The test is not a release and should not be treated as a finished master.
