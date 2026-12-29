# Vortex

A generative noise machine: eight voices with random sounds and rhythms, and a reverb. It is based on the hidden screen in
Microtonic's about box. V1.0, 2020.

**Source:** not in this SDK. This note comes from the bank's About, panel text and embedded GAZL, and from renders. Symbols are
names in the `Code` block. Evidence tags are explained in the
[catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A3` "PRNG Rhythm" with sync on and start the host. Turn on `WRITE PROTECT` when you hear a bar you like. It loops
`[render T10]`, and `REV` plays it backward. Without protection, change operand 1 high for another of the 256 seeds.

## Signal Flow

```text
seed + clock -> 8 voices -> reverb --+
                    |                |
                    +---------> sum <+--- input
                                 |
                                 v
              write at clock -> delay memory -> read one position behind -> output
```

The input is mixed in dry, so with operator 1 at 0 it just passes through `[render T2]`. The memory holds the finished mix. The host
supplies protection, levels, filter, feedback and `MIX`.

## Panel

| Position | Operator 1: triggering | Operator 2: how long until the sequence repeats |
|---|---|---|
| 0 | Stop. Sounds that have started ring out `[render T6]` | Never |
| 1 | `FREE`: at random times | 1/2 cycle |
| 2 | `QUANTIZED`: to 1/16 of the cycle | 1 cycle |
| 3 | `CYCLING`: each voice has a loop of its own | 2 cycles |
| 4 | `UNIFORM`: all voices together | 4 cycles |

| Operand | Switches |
|---|---|
| 1 high | Random seed |
| 1 low | Four mutes, a pair of voices each, then four for the reverb, dry to wet |
| 2 high | Four for spacing, dense to sparse, then four for length, short to long |
| 2 low | Four for pitch, low to high, then four for modulation, little to much |

For reverb, spacing, length, pitch and modulation, each switch allows a quarter of the range. With several on, each new sound picks
one of them at random `[code: selectSegment, reseedVoice]`. In
`UNIFORM` the spacing switches instead count sixteenths between the hits `[code: UNIFORM_RATES]`.

LEDs follow the voices as they are triggered `[code]`.

## Behavior

| Control | Recorded audio | Play position | Voices |
|---|---|---|---|
| Free clock | Records the mix | | Time and pitch are made for 44.1 kHz. Another clock changes both `[code]` |
| `SYNC` | Same | Cycle aligned to the song | Play **only while the host plays** `[about]`. After a jump, silent for a while until they have caught up `[about, code: isChasing]` |
| `WRITE PROTECT` | Loops the mix `[render T2]` | Runs on | Go on, but unheard. No knob changes the loop, and even stop is not heard `[render T6]` |
| `REV` | Unprotected: silence for one cycle, then the sound one cycle late and **not** backward `[render T3, T6]`. Protected: backward `[render T2]` | Counts down | Generated forward |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | Stopped, reverb cleared `[about]` |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

The same seed and settings gave an identical file twice, and another seed a different one `[render T6]`.

## Reuse This

- A generator can still offer the loop workflow: write the mix to memory and read it back. The user can then catch a good moment.
- Seeded random numbers make "random" music that comes back with the project.

## Watch Out

Reading one position **behind** the clock costs nothing forward. In REV that position was written almost a full cycle ago, which
makes the sound a cycle late. Read at the same position that you just wrote, as Trancelvania does, and this
problem never appears.

## Unknown

How the random choices are weighted, and the design of the reverb.

## Evidence

About, panel rows, programs and the `Code` block (`process`, `reset`, `reseedVoice`, `renderVoice`, `processVerb`,
`clockFreqLimit`) in [the bank](<../../examples/banks/Vortex Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: program `A0` at
`1/1` with silent input, forward and in REV; the same with operator 1 set to 0 at 8 s, with and without protection from 6 s; and
seeds `6F` twice and `70`.
