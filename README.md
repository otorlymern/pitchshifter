# pitchshifter

A simple monome norns script for live vocal pitch shifting.

It uses a small SuperCollider `PitchShift` engine for lower-latency voice disguise. The main pitch range is limited to half an octave down through half an octave up.

## Install

Copy `pitchshifter.lua` to:

```text
/home/we/dust/code/pitchshifter/pitchshifter.lua
```

Copy `lib/Engine_Pitchshifter.sc` to:

```text
/home/we/dust/code/pitchshifter/lib/Engine_Pitchshifter.sc
```

Then restart norns or refresh Maiden and select `pitchshifter`.

## Controls

- `E1`: input gain
- `E2`: pitch shift, `-7` to `+7` semitones
- `E3`: wet level
- `K2`: reset pitch to unison
- `K3`: bypass

Use a microphone or vocal chain into the norns input. Start with your input gain low, then raise `E1` until the voice is present without clipping.

## Notes

This is intentionally simple and vocal-focused. `wet` is a true dry/shifted blend, so lower wet values keep the unshifted mic present while adding the disguised voice.
