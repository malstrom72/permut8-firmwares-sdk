# Mozaik

A lo-fi buffer freeze and pitch shifter. It finds one waveform cycle in the input and repeats it until the next block. V1.0, 2014.

**Source:** public, [mozaik_code.impala](../../GAZL/tests/impala/sources/mozaik_code.impala), in the Impala compiler's tests. It
renders the same as the bank (`T1`). Evidence tags are explained in the
[catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "Basic" and sing or play a melody with sync on. Turn on `WRITE PROTECT` in the middle of a note. One tiny piece of
that note hangs in the air `[render T2, T10]`. Turn operand 2 low, the pitch, and play it: in the test `80` was the original pitch
and `FF` about an octave higher `[render T6]`.

## Signal Flow

```text
input -> low cut -> write at clock -> delay memory
            |                              |
            +-> find one waveform cycle    |
                (peaks, zero crossings)    v
                        new block? -> repeat that piece at the PITCH rate -> crush -> output
```

Left and right are analyzed separately, so they can loop pieces of different length `[code]`. The host supplies levels, filter,
feedback and `MIX`. The about text suggests feedback.

## Panel

The operators do nothing `[code]`.

| Control | `00` | `FF` | Between |
|---|---|---|---|
| Operand 1 high, `BLOCK RATE` | Always the newest cycle | Longest time between blocks | New block every 128 to 32768 frames `[code: blockLens]` |
| Operand 1 low, left four, `CRUSH BITS` | Off | Coarsest | One switch per bit that is removed |
| Operand 1 low, right four, `CRUSH RATE` | Off | Coarsest | One switch per bit of the read position that is removed |
| Operand 2 high, `BLOCK SIZE` | Shortest | Longest | Shortest allowed cycle, 10 to 2000 frames. The longest is four times that `[code: minCycles]` |
| Operand 2 low, `PITCH SHIFT` | An octave down | Almost an octave up | `80` is original pitch `[render T6]` |

`BLOCK SIZE` limits which pitches can be found. Low notes need a high value.

## Behavior

| Control | Recorded audio | Play position | Current block |
|---|---|---|---|
| Free clock | Records all the time | | Everything is counted in frames, so the clock changes times and pitch range |
| `SYNC` | Same | Cycle aligned to the song | Block timer restarts at each new cycle `[code]` |
| `WRITE PROTECT` | Kept by the host | | **No new blocks.** The current piece repeats, not the whole cycle `[render T2]`. Pitch and crush still work on it `[render T6]` |
| `REV` | Written forward, because the firmware mirrors the clock `[code]` | | Each piece is read backward `[code]`. A frozen piece goes on `[render T2]` |
| `RESET` | Emptied, or kept if protected | | Nothing visible. The firmware has no `reset()` |
| Host stopped | Nothing special `[code]` | | |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

A firmware can read `SWITCHES_WRITE_PROTECT_MASK` in `params[SWITCHES_PARAM_INDEX]` and give the switch a meaning that fits
the effect. Here "freeze" means "hold this block". The host still protects the memory, so the held piece is safe.

## Watch Out

This is the clearest exception to the usual loop. A user who protects a bar to work on it hears a buzz instead. It suits a
freeze effect and would be a poor choice for most others.

## Unknown

How exactly the detector chooses between several possible cycles. The table gives its limits only.

## Evidence

`process`, `init`, `blockLens`, `minCycles`, `readRates` and `clockFreqLimit` in the source. About, panel rows and
programs in [the bank](<../../examples/banks/Mozaik Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here:
operand 1 `00 00`, operand 2 `40 80`, protected at 3.05 s and operand 2 low set to `FF` at 6 s. The held tone rose by about an octave.
A 440 Hz sine came out at 220, 440 and 864 Hz with `PITCH` at `00`, `80` and `FF`.
