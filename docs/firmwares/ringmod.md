# RingMod

A stereo delay followed by a ring modulator, which is also a tremolo or auto-pan at low rates. V1.0, 2012 to 2014. It is the
smallest full patch here and the best one to read first.

**Source:** public, [ringmod_code.impala](../../examples/Firmwares/ringmod_code.impala). It renders the same as the bank
(`T1`). Evidence tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A2` "Echo Mods" and play a drum loop with sync on. Turn on `WRITE PROTECT`, stop the input and sweep the rate, operand 2
high. The loop goes on through the modulator `[render T10]`.

## Signal Flow

```text
input -> signal -> write at clock -> delay memory -> read left at clock - left delay  --> x cosine ----------> output
                                                  -> read right at clock - right delay -> x cosine + phase --> output
```

The host supplies protection, levels, filter, feedback and `MIX`. Feedback goes through the modulator again on every round.

## Panel

The operators do nothing `[code]`. The labels are only on the last row of each half.

| Operand | `00` | `FF` | Scale |
|---|---|---|---|
| 1 high, left delay | None | Almost a full cycle | Common exponential |
| 1 low, right delay | None | Almost a full cycle | Same |
| 2 high, rate | No modulation | Fastest | Exponential |
| 2 low, stereo phase | Both sides together | Almost a full turn | Linear, value / 256 of a turn. `80` is opposite |

With the rate at `00`, the phase still sets a fixed level for the right channel `[code]`.

## Behavior

| Control | Recorded audio | Play position | Modulator phase |
|---|---|---|---|
| Free clock | Records all the time | | Runs freely, in relation to the clock |
| `SYNC` | Same | Cycle aligned to the song | Worked out from the clock, so it is the same at the same place in the song `[code]` |
| `WRITE PROTECT` | Kept `[render T2]` | Runs on | Runs on, applied to the loop `[render T10]` |
| `REV` | Forward while recording, backward when protected `[render T2, T3]`. Delays become the cycle minus the delay `[code]` | Counts down | With sync on, it **jumps** many times a second `[render T6]` |
| `RESET` | Emptied, or kept if protected. Echoes stop `[render T4]` | Restarts with sync off | Set to 0 with sync off |
| Host stopped | Nothing special `[code]` | | |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

Compute the phase from `clock` when sync is on, and accumulate it when sync is off. The user then gets the same sound at
every pass over the same bar, and a phase that never jumps when free.

## Watch Out

RingMod clicks in `REV` with sync on, which is a bug. The synced phase is worked out once per batch of 77 frames and
then moved **forward** inside the batch. In REV the clock goes the other way, so the phase jumps at
every batch. With a sine through a rate of `80`, the largest step between samples was over 200 times bigger
in synced REV than forward, or than in free REV `[render T6]`. If you copy this pattern, move the
phase in the direction of the clock.

## Evidence

`process()`, `update()`, `reset()`, `panelTextRows` and `clockFreqLimit` in the source. About block and programs in
[the bank](<../../examples/banks/RingMod Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: a 440 Hz sine, no delay, rate `80`,
comparing the largest second difference of the output: 0.0033 synced forward, 0.0033 free in REV, 0.80 synced in REV.
