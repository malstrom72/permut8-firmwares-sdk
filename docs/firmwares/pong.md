# Pong

A multi-tap delay with two groups of eight taps, which can pan, fade, speed up and slow down like a bouncing ball. V1.0, 2014.

**Source:** public, [pong_code.impala](../../examples/Firmwares/pong_code.impala). It renders the same as the bank (`T1`).
Evidence tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "Classic Ping Pong" and play short sounds with space between them. Then turn on `WRITE PROTECT`, stop the input and
switch taps on and off. The loop plays through the taps `[render T10]`.

## Signal Flow

```text
input -> signal -> write at clock -> delay memory
                                       |  read at clock - tap 1, 2, 3 ... 16
                                       v
                       gain left and right per tap -> sum -> (RECT) -> output
                                                               |
                                   host feedback <-------------+
```

The host supplies protection, levels, filter, feedback and `MIX`. Tap repeats beyond the sixteen come from the host's feedback.

## Panel

The high operands are the taps, first to the left. The first tap has no delay `[code]`.

| Position | Operator 1: distance between taps | Operator 2: second group |
|---|---|---|
| 0 | No first group | No second group |
| 1 | 1/8 of the cycle | Same distance |
| 2 | 1/16 | Half the distance |
| 3 | 1/32 | Same, half a step later |
| 4 | 1/64 | Continues after the last tap of the first group |

The about text says that position 4 of operator 2 does not work with 1/8. Eight taps of 1/8 already fill the memory.

The low operands are options, one switch each, for their own group:

| Label | Effect `[code]` |
|---|---|
| `PAN<`, `PAN>` | Full level on that side. With neither, both sides are at a quarter |
| `VOLv`, `VOL^` | Each tap that is on is 0.71 or 1.41 times as loud as the one before |
| `TIM<`, `TIM>` | Each distance is 0.71 or 1.41 times the one before |
| `RAND` | Small time offsets, the same every time |
| `RECT` | Rectifies the sound, which doubles the pitch in a rough way |

Levels are scaled so that the loudest tap plays at full level, and times so that the longest distance is the one on the
label. A tap's LED lights when sound passes through it. With operator 1 at 0, the second group counts from 1/8. `[code: update, process]`

## Behavior

| Control | Recorded audio | Play position | Taps |
|---|---|---|---|
| Free clock | Records all the time | | Distances follow the clock |
| `SYNC` | Same | Cycle aligned to the song | Distances are note values at `1/1` |
| `WRITE PROTECT` | Kept `[render T2]` | Runs on | Still work, on the loop `[render T10]` |
| `REV` | Forward while recording, backward when protected `[render T2, T3]` | Counts down | **A delay becomes the cycle minus the delay.** 1/4 turned into 3/4 `[render T6]` |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | No `reset()` |
| Host stopped | Nothing special `[code]` | | |

`clockFreqLimit` is 88200. At 120 BPM `1/4` runs at half speed and `1/8` at a quarter.

## Reuse This

- Work on 64 frames at a time and `yield()` between them. The tap positions are moved by the same 64 frames to make up for the
  wait. The buffer is filled in the other order in REV, which is easy to forget.
- Three characters per switch and four stacked rows give every switch its own label.

## Watch Out

The order of the taps in REV is turned around too, since each delay is mirrored. This is how the stock operators work as well,
see the user guide on `REV`.

## Evidence

`process()`, `update()`, `panelTextRows` and `clockFreqLimit` in the source. About block and programs in
[the bank](<../../examples/banks/Pong Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: operator 1 at 1 with only the
third tap on (`20 C0`), forward and in REV.
