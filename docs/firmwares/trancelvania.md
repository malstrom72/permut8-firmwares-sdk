# Trancelvania

A trance gate and filter pattern tool. Sixteen switches open and close an envelope over one memory cycle, and
the envelope drives the volume or a filter. V1.0, 2015.

**Source:** public, [trancelvania_code.impala](../../examples/Firmwares/trancelvania_code.impala). It renders the
same as the bank (`T1`). Evidence tags are explained in the
[catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load program `A8` "LP Gate", play a sustained chord or a drum loop for a bar or more, turn on `WRITE PROTECT` and stop
the input. The recorded bar keeps playing through the gate. Now change the pattern, turn operator 2 to
another effect and flip `REV`. `[render T2, T6]`

## Signal Flow

```text
input -> signal -> write at clock -> delay memory -> read at the same clock
                   (host ignores it                          |
                    while protected)                         v
pattern switches -> envelope (attack/release) -> volume or LP/BP/HP filter -> signal -> output
```

There is no delay and no feedback inside the firmware. The host supplies recording protection, input and output
level, the analog filter, feedback and `MIX`. The firmware's own filter comes in addition to the analog one.

## Panel

| Position | Operator 1: pattern | Operator 2: effect |
|---|---|---|
| 0 | Switches ignored. Gate open in the second half of the cycle `[render T6]` | None, the recorded sound passes `[code]` |
| 1 | 16 steps of 1/16 cycle | Volume gate |
| 2 | 16 steps of 1/32 cycle, so the pattern runs twice per cycle `[render T6]` | Low-pass |
| 3 | 8 steps of 1/16, twice per cycle. A high switch adds 67 %, a low switch 33 % | Band-pass |
| 4 | 8 steps of 1/16, twice per cycle. High operand for left, low for right | High-pass |

- Operand 1: the leftmost switch is the first step.
- Operand 2 high is attack and low is release. `00` is instant and `FF` slowest, on an exponential scale.
- LEDs: the current step under operand 1, an envelope meter under operand 2. `[code]`
- The step lengths on the label are right when `CLOCK FREQ` is `1/1`. At `1/2` they are half as long.

## Behavior

| Control | Recorded audio | Play position | Envelope and filter |
|---|---|---|---|
| Free clock | Records all the time | Cycle length = 65536 / clock frequency | Times are per sample of the clock, so a slower clock gives longer attack and release `[code]` |
| `SYNC` | Same | Cycle aligned to the song | Pattern locked to the beat |
| `WRITE PROTECT` | Kept, the loop repeats `[render T2]` | Runs on | Pattern and effect still work on the loop `[render T2, T6]` |
| `REV` | While recording, sound passes forward `[render T3]`. A protected loop plays backward `[render T2]` | Counts down | The pattern runs backward too, so each step keeps its place in the loop `[render T6]` |
| `RESET` | Emptied, or kept if protected | Back to the start with sync off `[render T4]` | Envelope and filter state cleared `[code: reset()]` |
| Host stopped | Nothing special. The code never looks at `hostPosition` `[code]` | | |

`clockFreqLimit` is 176400. At 120 BPM, `1/8` is halved and behaves like `1/4` `[render T5]`.

## Reuse This

The core of `process()` is the standard for an effect that works on its input:

```impala
write(clock, 1, global signal);
read(clock, 1, inputSignal);
```

Everything after that uses `inputSignal`. This is what makes a protected loop play through the effect. See
[Firmware Design Conventions](../Firmware%20Design%20Conventions.md#process-the-read-back-frame).

## Watch Out

- Position 0 of operator 1 is not a bypass. Bypass is operator 2 at 0.
- `clock` is refreshed every 64 samples and counted locally in between. The envelope and filter coefficients are also
  updated once per batch, so very fast gates are not sample exact. `[code]`
- The clock limit is there because of the load. Leave it out of a new gate if you can.

## Evidence

`process()`, `reset()`, `rateTable`, `panelTextRows` and `clockFreqLimit` in the source. There is no `update()`. About block and programs
`A0` to `A9` in [the bank](<../../examples/banks/Trancelvania Firmware.p8bank>). Tests `T1` to `T6` in
[Render Tests](renderTests.md). `T6` here: operator 1 at 0; at 2 with `FF 00`; and at 1 with `F0 00`, protected, reversed at 4 s
and changed to `00 0F` at 6 s. In the last one, the four tones that sound move with the switches.
