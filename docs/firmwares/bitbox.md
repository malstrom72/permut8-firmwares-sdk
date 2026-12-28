# BitBox

A small 16-step drum machine that also ducks the input at every hit. V1.1, 2014 to 2020.

**Source:** public, [bitbox_code.impala](../../examples/Firmwares/bitbox_code.impala). It renders the same as the bank
(`T1`). Evidence tags are explained in the [catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "This is Rock'n'Roll" with sync on and play a sustained pad. The pad pumps in time with the drums. The about text
calls this part "actually somewhat useful".

## Signal Flow

```text
clock -> step 0..15 -> bass drum / hi-hat / snare, synthesized -----+
                                 |                                  v
input -> signal -> volume ducked at each hit --------------------> sum -> output
                                                                    |
                                                                    +-> write at clock -> delay memory (never read)
```

The host supplies levels, filter, feedback and `MIX`. The memory only holds a copy of the output, for the
memory display and for bouncing `[inferred: write() is called and read() is not]`.

## Panel

| | Operator | Operand switches |
|---|---|---|
| Instruction 1 | 0 off, 1 to 4 = four bass drums | 16 steps, first to the left |
| Instruction 2 | 0 off, 1 to 4 = four pairs of hi-hat and snare | 16 steps |

A step that is on in both rows plays the snare instead. One sound at a time.

## Behavior

| Control | Recorded audio | Play position | Drums |
|---|---|---|---|
| Free clock | Not used | Cycle = 65536 / clock frequency | Run at the clock's speed. Pitch follows too: 49 Hz at 22.05 kHz, 97 Hz at 44.1 kHz `[render T6]` |
| `SYNC` | Not used | Cycle aligned to the song | Step = 1/16 of the cycle |
| `WRITE PROTECT` | **No loop.** Stops the copy to memory, which nobody hears `[render T2]` | Runs on | Play on `[render T10]` |
| `REV` | Nothing audible on the input `[render T3]` | Counts down | Pattern runs backward. The drum sounds stay forward but are **cut short** `[render T6]` |
| `RESET` | Nothing audible | Restarts with sync off | No `reset()` |
| Host stopped with sync on | | | No steps are played `[code: hostPosition]` |

`clockFreqLimit` is 132300. At 120 BPM `1/8` is halved.

## Reuse This

A generator still belongs in the effect: it adds itself to the input and reacts to it. The ducking makes this drum
machine useful as an effect, and it needs nothing more than a gain that drops at each hit.

## Watch Out

The code fades out a drum shortly before the next hit by looking 1024 frames ahead of the clock. In REV the clock goes the
other way, so the look-ahead sees the step it just played. A bass drum that lasted about 0.75 seconds forward was cut
off after an eighth of a second in REV `[render T6]`. If your firmware looks ahead, let the direction decide the sign.

## Evidence

`process()`, `panelTextRows` and `clockFreqLimit` in the source. About block and programs in
[the bank](<../../examples/banks/BitBox Firmware.p8bank>). Tests in [Render Tests](renderTests.md). `T6` here: operator 1 at 1 with
`80 80`, silent input, forward, with REV, and with a free 32.768 kHz clock; and the first bass drum on all steps at two clock frequencies.
