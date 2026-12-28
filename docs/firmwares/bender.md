# Bender

A waveshaper that you draw with 16 switches, with a choice of pre-shaping in front of it. V1.0, 2014.

**Source:** public, [bender_code.impala](../../examples/Firmwares/bender_code.impala). It renders the same as the bank
(`T1`). Evidence tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A1` "Evil Box" and play a drum loop with sync on. Turn on `WRITE PROTECT`, stop the input and turn operator 2
through its positions. You are now designing a distortion on a fixed loop `[render T10]`.

## Signal Flow

```text
input -> signal -> write at clock -> delay memory -> read at clock - delay (left and right)
                                                          |
                                     pre-shaper (bits, sine, rotate) -> waveshaper -> output
```

**Why does a waveshaper use delay memory?** For two reasons that you can see in `process()`. Every mode of operator 1 has a delay,
and because the firmware shapes what it reads back, a protected loop goes through the shaper too. The host supplies
protection, levels, filter, feedback and `MIX`.

## Panel

| Operator 1 | Operand 1 high | Operand 1 low |
|---|---|---|
| 0, no label | Nothing | Delay, both channels |
| 1 `BIT` | Bits to remove from the signal | Delay, both channels |
| 2 `SIN` | Amount of a sine shaper | Delay, both channels |
| 3 `ROT` | Rate at which the signal slides up and down | Delay, both channels |
| 4 `DLY` | Delay left | Delay right |

In positions 1 to 3 the leftmost switch, marked `(S)`, turns on a stereo version, which leaves seven bits for the value.
Delays use the common exponential scale.

| Operator 2 | A switch that is on |
|---|---|
| 0 | No waveshaping |
| 1 sharp shelf, 3 smooth shelf | Makes the curve flat there |
| 2 sharp fold, 4 smooth fold | Makes the curve go down there |

The 16 switches of operand 2 are 16 zones of the input level, most negative to the left and most positive to the
right. The LEDs under them show which zones the signal reaches, so you can see which switches matter. The tape
draws the on state with small `/`, `\` and `_` signs instead of a manual.

## Behavior

| Control | Recorded audio | Play position | Shaper |
|---|---|---|---|
| Free clock | Records all the time | **The firmware's own counter** `[code]` | `ROT` moves with the clock |
| `SYNC` | Same | Follows `global clock` | `ROT` phase is locked to the song position `[code]` |
| `WRITE PROTECT` | Kept, still shaped `[render T2, T10]` | Runs on | Works on the loop |
| `REV` | Forward while recording, backward when protected `[render T2, T3]`. A delay becomes the cycle minus the delay `[render T6]` | Counts down | |
| `RESET` | Emptied, or kept if protected | **Does not restart the loop** `[render T4]` | No `reset()` |
| Host stopped | Nothing special `[code]` | | |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

Show the user where the signal is. A meter on the LEDs right under the switches that shape that part of the signal
explains the whole panel.

## Watch Out

With sync off, Bender counts its own position from 0 and never looks at `global clock`. The user guide says that `RESET`
starts a protected loop from the beginning, and here it does not, which is a bug. If you keep a local clock for speed,
reload it from `global clock` regularly, also with sync off, or define `reset()`.

## Evidence

`process()`, `update()`, `panelTextRows` and `clockFreqLimit` in the source. About block and programs in
[the bank](<../../examples/banks/Bender Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: operator 1 at 4 with
`C0 C0`, forward and with REV. The delay went from 1/16 to 15/16 of the cycle.
