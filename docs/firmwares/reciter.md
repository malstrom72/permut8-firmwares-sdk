# Reciter

A talking computer. It speaks a line of text with the 1982 S.A.M. speech synthesizer. V1.1, 2012 to 2014.

**Source:** not in this SDK. This note comes from the bank's About, panel text and embedded GAZL, and from renders. Symbols are
names in the `Code` block. The about text says that the speech code was ported from a C source by Sebastian Macke. Evidence
tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "SAM". It says "I AM A TALKING COMPUTER". Flip `RESET` to hear it again `[render T6]`. Click the tape and type
your own line, then compare programs `A0` to `A5`, which are six voices.

## Where The Text Enters

The text is the firmware's configuration string, up to 100 characters. The user enters it by clicking the tape on the
`LOOP` row, and the tape then shows it. `init` turns it into phonemes once, so a new text only takes effect
when the firmware starts again `[code: init, TextToPhonemes]`. A `%` first means that the text already is phonemes. The about text has the list.
A phrase in either form was spoken `[render T6]`.

## Signal Flow

```text
config text -> phonemes -> sound frames -> speech samples -> output
                                                ^
                    clock: when to start, and how fast time passes
```

The input is ignored, and the delay memory is not used at all: the code has no `read()` or `write()`. The host supplies
output level, filter, feedback and `MIX`. Feedback does nothing here, since the input is ignored.

## Panel

| Position | Operator 1: sample rate of the speech | Operator 2: playback |
|---|---|---|
| 0 | As 1 | As 1 |
| 1 | 5 kHz | Once |
| 2 | 11 kHz | Loop |
| 3 | 22 kHz | Loop |
| 4 | 44 kHz | Loop |

| Operand | Higher value |
|---|---|
| 1 high, `SPEED` | Faster |
| 1 low, `PITCH` | Higher |
| 2 high, `MOUTH` | Moves one group of resonances |
| 2 low, `THROAT` | Moves the other |

Set `CLOCK FREQ` to the same rate as operator 1 for normal speed. Position 3 at 22.05 kHz and 4 at 44.1 kHz took the same
time, and position 3 at 44.1 kHz was faster `[render T6]`.

## Behavior

| Control | Effect |
|---|---|
| Free clock | Speed and pitch follow the clock, as with a tape |
| `SYNC` | Speed follows the song's tempo. The phrase starts at once, and loops start with a new memory cycle |
| `WRITE PROTECT` | None. The render was the same with it on `[render T6]` |
| `REV` | None on a single phrase `[render T6]` |
| `RESET` | Starts the phrase again `[render T6]` |
| Turning a knob | Also starts again, for all operands and operator 1 `[code: update]` |
| Host stopped | Nothing special `[code]` |

A loop waits for the next memory cycle before it starts again. If the phrase is longer than a cycle, it waits for the one
after `[code: process, lastClock; one cycle in render T6]`.

`clockFreqLimit` is 88200.

## Reuse This

A generator can use `yield()` deep inside nested functions. `outputSample` waits there until it is time for the next sample,
so the speech code reads like an ordinary program that produces a file.

## Watch Out

This firmware leaves the conventions behind: no input, no loop, no reverse. That is fine for a novelty instrument, but
its about text does not warn the user. If you write a pure generator, say what the switches do not do.

## Unknown

How `SPEED` relates to words per minute, and which resonance `MOUTH` and `THROAT` each move.

## Evidence

About, panel rows, Config and Code blocks and programs in [the bank](<../../examples/banks/Reciter Firmware.p8bank>). Tests in
[Render Tests](renderTests.md). `T6` here: program `A0` alone, looped, in REV, protected, with RESET at 1 s, with a 44.1 kHz clock at positions 3 and
4, with sync at `1/1` and `2/1`, and with the texts `HI` and `%/HEH4LOW`.
