# FooBar

An effect sequencer. It plays up to eight different effects on the steps you choose, in an order that looks random but
always repeats. V1.0, 2015 to 2020.

**Source:** public, [fooBar_code.impala](../../examples/Firmwares/fooBar_code.impala). It renders the same as the bank
(`T1`). Evidence tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "Chop Till You Drop", play a drum loop with sync on, turn on `WRITE PROTECT` and stop the input. The bar keeps playing
through the effects `[render T10]`. Change operand 1 low, the seed, to get another order of effects.

## Signal Flow

```text
input -> signal -> write at clock -> delay memory -> read at the same clock = inp ----+
                                          |                                           |
gates + seed -> effect for this step -> effect reads around the clock = outp -> crossfade -> output
```

The host supplies protection, levels, filter, feedback and `MIX`. The crossfade is between the sound that was read back
and the effect. It is there to switch effects without clicks, not to offer a dry level.

## Panel

| Position | Operator 1: effect rate | Operator 2: steps per pattern and step length |
|---|---|---|
| 0 | All effects off | The first enabled effect all the time |
| 1 | Standard | 16 steps of 1/16 cycle |
| 2 | Fast | 32 steps of 1/16, over two cycles |
| 3 | Slow | 8 steps of 1/8 |
| 4 | Random for each step | 16 steps of 1/8, over two cycles |

- Operand 1 high turns on the effects, left to right: reverse, crush, chop, AK47 (repeat), stretch, pitch, slow and stop.
- Operand 1 low is the seed, 256 orders.
- Operand 2 is 16 gates. A switch that is off followed by one that is on starts a new effect. Neighbors that are on continue the
  same effect.
- LEDs: the active effect, and the step.

**What repeats?** Positions 2 and 4 of operator 2 last two memory cycles. The code works out from
`hostPosition` whether this is the first or the second one, so the same place in the song always gets the same step. The same settings gave
an identical file twice `[render T6]`.

## Behavior

| Control | Recorded audio | Play position | Effects |
|---|---|---|---|
| Free clock | Records all the time | The firmware's own counter, set to 0 by `reset()` `[code]` | Rate follows the clock |
| `SYNC` | Same | Locked to the song, over two cycles | Steps locked to the beat |
| `WRITE PROTECT` | Kept `[render T2]` | Runs on | Still work `[render T10]` |
| `REV` | **A protected loop keeps playing forward** `[render T2, T6]` | The counter always counts up | The order of the steps is reversed `[code: dirXor]` |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | Restart |
| Host stopped with sync on | | Goes on from its own counter `[code]` | Continue |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

- The write and read-back pair in the middle of `process()`, as in Trancelvania. It keeps protected loops working
  although the firmware has a clock of its own.
- The way to get a pattern over two cycles from `hostPosition`. The comment calls it the "Two-bar sync trick".
- Random that can be repeated: build the table of effects from the seed in `update()`, not from random numbers while playing.

## Watch Out

A protected loop should play backward in `REV`. Here it does not, which is a bug. Only the order of the effects is reversed.
The firmware mirrors the clock and then uses the mirrored value for the memory too. To hear backward audio, enable the
reverse effect. In your own firmware, read and write at the real `clock`.

## Evidence

`process()`, `update()`, `reset()`, `dirXor`, `stepFXs`, `panelTextRows` and `clockFreqLimit` in the source. About block and
programs in [the bank](<../../examples/banks/FooBar Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: reverse alone
with operator 2 at 0; reverse gated by `F0 00`, protected, REV at 4 s; all effects off with a free clock, protected, REV
at 2 s; and program `A0` twice.
