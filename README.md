# pitchshifter

A simple monome norns script for live vocal pitch shifting.

It listens to the norns input, writes the signal into a short softcut buffer, and plays it back through two crossfaded read heads. The pitch range is limited to one octave down through one octave up.

## Install

Copy `pitchshifter.lua` to:

```text
/home/we/dust/code/pitchshifter/pitchshifter.lua
```

Then restart norns or refresh Maiden and select `pitchshifter`.

## Controls

- `E1`: input gain
- `E2`: pitch shift, `-12` to `+12` semitones
- `E3`: wet level
- `K2`: reset pitch to unison
- `K3`: bypass

Use a microphone or vocal chain into the norns input. Start with your input gain low, then raise `E1` until the voice is present without clipping.

## Notes

This is intentionally simple and vocal-focused. It has the slight delay and texture expected from a short-buffer softcut shifter. For clean direct monitoring while bypassed, press `K3`; in live mode, the dry monitor is muted so the shifted voice is the primary sound.
