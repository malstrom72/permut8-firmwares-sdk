# Beatrick

A beat slicer. It cuts the memory cycle into 16 steps, plays them in another order and adds an effect to the
steps you choose. V1.1, 2012 to 2014.

**Source:** public, [beatrick_code.impala](../../examples/Firmwares/beatrick_code.impala). It renders the same as the
bank (`T1`). Evidence tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A1` "Sweet 16" and play a drum loop for a bar with sync on. Turn on `WRITE PROTECT` and stop the input. The bar
loops, and every switch and both operators still work on it `[render T10]`. Turn operator 1 to position 3, skip, and
make a new beat from the same bar.

## Signal Flow

```text
input -> signal -> write at clock (unless the step is held) -> delay memory
                                                                   |
clock -> step 0..15 -> step table (repeat, skip) -> read that slice at the same offset
                                                                   |
                              reverse / stutter / tape stop -> gain (mute, accent) -> output
```

A step is 4096 frames, a sixteenth of the memory. Slices are read from **fixed places** in memory, not from a delay
behind the clock. The host supplies protection, levels, filter, feedback and `MIX`.

## Panel

The switches are the 16 steps, first step to the left.

| Position | Operator 1: order | Operator 2: effect on steps that are on |
|---|---|---|
| 0 | Straight | None |
| 1 | Mute the steps that are off | Accent: on is twice as loud, off is half |
| 2 | Repeat the last step that was on | Stutter: the first quarter of the step four times |
| 3 | Skip the steps that are off. No switch on means straight | Reverse |
| 4 | Hold: steps that are on are not recorded over | Tape stop |

LEDs: the step being played under operand 1, the step in time under operand 2.

## Behavior

| Control | Recorded audio | Play position | Steps |
|---|---|---|---|
| Free clock | Records all the time | Cycle = 65536 / clock frequency | Work the same, but not to a beat |
| `SYNC` | Same | Cycle aligned to the song | One step is 1/16 of `CLOCK FREQ`, a sixteenth note at `1/1` |
| `WRITE PROTECT` | Kept `[render T2]` | Runs on | Order and effects still work `[render T10]` |
| `REV` | Forward while recording, backward when protected `[render T2, T3]` | Counts down | Step order runs backward. Reverse plus `REV` plays a protected slice forward again `[render T6]`. Tape stop always moves forward inside its slice `[code]` |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | No `reset()` in the firmware |
| Host stopped | Nothing special `[code]` | | |

**A slice ahead of the clock holds the previous cycle.** Skipping or repeating backward in the bar plays what was just
recorded. Skipping forward plays the bar before. This is why the first cycle after a RESET has holes `[render T6]`.

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

- Precompute a step table in `update()` and let `process()` only look things up.
- Change the output step only when a new step begins, so that turning a switch does not click.
- `HOLD` is a protection of single steps: the firmware just skips `write()` for them. Held steps repeat while the rest keeps
  recording `[render T6]`.

## Watch Out

- Held steps are only safe once `WRITE PROTECT` is on. Otherwise they are gone when the project is reopened. `[about]`
- The reverse effect reads backward from the start of its slice, so step 5 plays step 4 backward `[render T6]`.
- A project where both operands and both operators are 0 is almost silent until a knob moves `[render T8, T6]`. See
  [the first `update()`](../Firmware%20Design%20Conventions.md#updatemask-and-the-first-update).

## Evidence

`update()`, `process()`, `steps`, `holds`, `sfxs` and `clockFreqLimit` in the source. About block and programs in
[the bank](<../../examples/banks/Beatrick Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: skip with
`0F 0F` and REV at 2 s; reverse on all steps, protected, REV at 4 s; hold with `F0 00` while the input stops;
and program `B1`, which has everything at 0.
