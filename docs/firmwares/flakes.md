# Flakes

A monophonic synthesizer that makes its sound from the input. It is played by MIDI notes or by its own arpeggiator and
random sequencer. V1.0, 2015.

**Source:** public, [flakes_code.impala](../../GAZL/tests/impala/sources/flakes_code.impala), in the Impala compiler's tests. It
renders the same as the bank (`T1`). Evidence tags are explained in the
[catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "Octave Rhythm" and play speech or a chord with sync on. Turn on `WRITE PROTECT` and stop the input: the
sequence goes on, playing notes from the recorded bar `[render T10]`. Turn operator 1 from `SAMPLE` to `GRAIN` to hear the other
way of playing the same material.

## Signal Flow

```text
input -> signal -> write at clock -> delay memory -> read back at clock (input)
                                          |                  |
MIDI switches, arpeggio or random ->   SAMPLE / GRAIN     COMB: short burst -> tuned comb that
sequencer -> note, trigger                |                      writes back into the memory
                                          v                  |
                                      envelope -> output <---+
```

The host supplies MIDI through the operand switches, protection, levels, filter, feedback and `MIX`. The normal
setting is fully wet.

## Panel

| Position | Operator 1: sound | Operator 2: notes |
|---|---|---|
| 0 | The input itself, with the note's volume envelope `[render T6]` | No notes, so silence `[render T6]` |
| 1 | `SAMPLE` | `MIDI` |
| 2 | `SQUARE`, a test tone | `Oct+2`, MIDI two octaves up |
| 3 | `GRAIN` | `ARP` |
| 4 | `COMB` | `RND` |

**In `ARP` and `RND`**, operand 1 is 12 semitone switches, C to B, and then 4 octave switches. C in octave 2 is original
pitch. Operand 2 is:

| | High | Low, left four | Low, right four |
|---|---|---|---|
| `ARP` | 8 triggers, played twice per cycle | Direction, one switch per quarter, on = downward | Transpose 0 to 15 semitones |
| `RND` | Left four: one of 16 Euclidean rhythms. Right four: shift | One of 16 note orders | Transpose 0 to 15 semitones |

**In the MIDI modes** the 32 operand switches are the keys, 16 on each side of C3. Set the `MIDI CONTROL` switch to `BITS`
and turn all 32 off first. The switches then carry no other settings. `[about; not tested]`

LEDs: the notes and steps in play `[code: update, process]`.

## How Sample And Grain Differ

| | `SAMPLE` | `GRAIN` |
|---|---|---|
| Starts at | The position where the note was triggered | Same area, then moves on slowly |
| Pitch | Playback speed, so speed and pitch change together. Notes above original pitch also play backward `[about]` | Short pieces repeated at the rate of the note, with crossfades |
| Good for | Recognizable cut-ups | Sustained tones |

These rows are from the about text and the reading paths in `process`. The exact grain length is not documented here.

## Behavior

| Control | Recorded audio | Play position | Notes |
|---|---|---|---|
| Free clock | Records all the time | | Sequencer speed follows the clock `[code]`. Pitch does not: `SQUARE` stayed at 131 Hz from 11 to 88 kHz `[render T6]` |
| `SYNC` | Same | Cycle aligned to the song | 16 steps per cycle. Use `1/1` for sixteenth notes `[about]` |
| `WRITE PROTECT` | Kept `[render T2]` | Runs on | Go on playing the recorded sound `[render T10]`. `COMB` takes in nothing new: with an empty protected memory it is silent, otherwise it repeats the ringing that was recorded `[render T6]` |
| `REV` | **Stays forward**, also when protected `[render T2]` | The firmware mirrors the clock, so it writes and reads forward `[code: process]` | The sequence runs backward `[render T6]` |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | Note, envelope and grains cleared `[code: reset, doReset]` |
| Host stopped | Nothing special `[code]` | | |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

A synthesizer can keep the normal loop workflow. Record the input, and let the notes choose where and how to read it.
A protected loop then becomes an instrument.

## Watch Out

- `REV` reverses the sequence, not the sound, also on a protected loop. This is a bug, not a pattern to copy. The firmware
  uses the mirrored clock for the memory too. In your own firmware, read and write at the real `clock`.
- `COMB` is the exception to "protected sound can still be changed". Its resonance lives in the delay memory, which the host
  does not let it write to while protected.
- One note at a time.

## Unknown

How the MIDI modes feel with fast playing, and the exact grain and comb tuning. No MIDI could be sent in the renders.

## Evidence

`process`, `update`, `reset`, `EUCLIDEAN`, `NOTE_RATES` and `clockFreqLimit` in the source. About, panel rows and programs in
[the bank](<../../examples/banks/Flakes Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: operator 1 at 0; operator
2 at 0; `COMB` with one trigger, protected at 1.95 s, and protected from the start; `SQUARE` with triggers `E0`,
forward and in REV; and `SQUARE` with one note at four clock frequencies.
