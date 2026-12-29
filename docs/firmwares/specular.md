# Specular

A spectral resynthesizer. It picks the strongest frequencies of the input, holds and slowly fades them, scatters
their phases and adds overtones. The result ranges from reverb-like smear to organ and glass tones. V1.0, 2016.

**Source:** not in this SDK. This note comes from the bank's About, panel text and embedded GAZL, and from renders. Symbols are names
in the `Code` block. Evidence tags are explained in the
[catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "Icicle Organ" and play a phrase. While it sounds, turn `DECAY` (operand 2 high) to `FF`. The sound
freezes and holds as long as you like, also after the input stops. In the test it was still steady after nine
seconds `[render T6]`. Turn `DECAY` down again to let it go.

## Signal Flow

```text
input L+R -> mono -> own input buffer -> window, FFT -> keep strong bins, bands -> held spectrum
                                                                                   |  ^
                                                                                   |  +-- decay per frame
output <- signal <- read at clock <- delay memory <- write ahead <- overlap-add <- inverse FFT
                                                                    (random phases, partials, L and R)
```

The delay memory holds the **synthesized output**, not the input `[code: mixOutput, process]`. That explains
most of the table under Behavior. The host supplies protection, levels, filter, feedback and `MIX`.

## Panel

The operators do nothing. Some programs have them at other positions, but the code does not read them `[code]`.

| Control | `00` | `FF` | Between |
|---|---|---|---|
| Operand 1 high, `THRESHOLD` | Keep every frequency | Keep only the strongest | Cubic, relative to the strongest bin of the frame `[code: update]` |
| Operand 1 low, `BANDS` | Nothing new is taken in | All bands | 8 bands an octave wide, lowest to the left. At a 44.1 kHz clock they split at about 172, 345, 689, 1378, 2756, 5512 and 11025 Hz `[code]` |
| Operand 2 high, `DECAY` | No hold | Never fades, and takes in nothing new `[render T6]` | Cubic. High frequencies always fade faster |
| Operand 2 low, `PARTIALS` | Nothing new is added | x1 to x8 together | One switch per overtone, x1 to the left. `80` is original pitch, `40` alone is an octave up `[render T6]` |

LEDs: `THRESHOLD` and `DECAY` are shown as bars, and `BANDS` lights the enabled bands where something passes the
threshold `[code: update, process]`.

## Behavior

| Control | Recorded audio | Play position | Held spectrum |
|---|---|---|---|
| Free clock | The clock sets analysis rate, band edges and fade time together | | A slower clock gives lower bands and longer fades `[code]` |
| `SYNC` | Only sets the clock frequency and loop length | Cycle aligned to the song | One analysis every 2048 clock samples, 32 per cycle, not one per beat or step `[code]` |
| `WRITE PROTECT` | Loops the finished **output** `[render T2]` | Runs on | Still computed, but not heard. `BANDS` and `PARTIALS` have no effect on the loop `[render T6]` |
| `REV` | Unprotected: one cycle of silence, then the sound one cycle late, in normal order `[render T3]`. Protected: backward `[render T2]` | Counts down | |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | Cleared `[code: reset, doReset]` |
| Host stopped | Nothing special `[code]` | | |

`clockFreqLimit` is 44100, the lowest of all the firmwares. With sync on, even `1/1` is halved above 161.5 BPM, `1/2`
above 80.7 BPM and `1/4` above 40.4 BPM (from the formula in the
[API](../Permut8%20Firmware%20API.md#clock-limits-and-sync); checked at 120 and 170 BPM in `T5`).

## What Makes It Expensive

Each frame is 4096 samples and a new one starts every 2048. A forward transform, plus the inverse work for
two output channels, would not fit in one sample's time. The code splits the work into small steps and calls
`yield()` between them, and starts at an offset that depends on `instance`, so several copies do not
peak together. The low clock limit is the other half of the answer. `[code: process, fftPass, instance]`

## Reuse This

For heavy block processing, spread the work with `yield()` and offset the start by `global instance`. Use the
delay memory as the overlap-add output buffer: write ahead of `clock`, read at `clock`.

## Watch Out

- Writing the output to memory trades one familiar feature for another. A protected loop can be reversed and
  saved with the song, but the knobs no longer shape it. If you want the knobs to work on a protected
  loop, write the input instead and process what you read back.
- There are two ways to freeze. `DECAY` at `FF` holds a steady spectrum, and `WRITE PROTECT` repeats a whole cycle.
  In both, `BANDS` and `PARTIALS` change nothing, since they only act on sound that is being taken in `[render T6]`.
- A project that opens with `THRESHOLD` and `DECAY` both at `00` is silent until one of them moves `[render T6]`. The cause is
  the [first `update()` call](../Firmware%20Design%20Conventions.md#updatemask-and-the-first-update).
- The input is summed to mono. Stereo comes from different random phases in the two channels `[code]`.

## Unknown

How the author chose the window, frame size and phase method. This note describes what the code does, not why.

## Evidence

About, panel rows, programs and the `Code` block (`update`, `reset`, `process`, `mixOutput`, `threshold`, `decayConstant`,
`outputGain`, `clockFreqLimit`) in [the bank](<../../examples/banks/Specular Firmware.p8bank>). Tests in
[Render Tests](renderTests.md). `T6` here, at 44.1 kHz free: `PARTIALS` at `80`, `40` and `10`; `BANDS` and `PARTIALS` set to
`00` with and without protection; `DECAY` from `80` to `FF` at 3 s with the input ending at 4 s, 12 s in all,
and the same with `BANDS` and `PARTIALS` changed at 6 s, which gave an identical file; and `THRESHOLD` `00`, `01`, `10`, `40` against `DECAY` `00`, `01`, `10`, `FE`, `FF`.
