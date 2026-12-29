# JS80RMX

A player and remixer for songs made with [JS80TRX](https://soniccharge.com/js80trx), with an input delay beside it. V1.0, 2020.

**Source:** not in this SDK. This note comes from the bank's About, panel text and embedded GAZL, and from renders. Symbols are
names in the `Code` block. Evidence tags are explained in the
[catalogue](../Firmware%20Catalogue.md#how-to-read-the-evidence).

## Try This

Load `A0` "Original Song" with sync on and no input. Then go through operator 1 and change operand 1. The bank has a song in
it, so this works at once `[render T6]`.

## How A Track Is Loaded

1. Click the tape. The prompt asks for a JS80TRX URL. The bank stores it as the firmware's configuration text, up to
   1024 characters `[panel, code: config]`.
2. `init` takes everything after the first `=`, or the whole text if there is none, and decodes it as base64 `[code: init, db64]`.
3. The result is a song: 3 voices, 8 instruments, patterns of 16 steps and a list of up to 8 song steps `[code: init]`.
4. Text that cannot be decoded gives "Invalid format" on the console `[code]`.

Nothing is fetched from the network. The whole song is in the link. Its tempo is read but not used: the memory cycle
decides, with 16 steps in a cycle `[code]`.

## Signal Flow

```text
song + operators -> 3 synth voices ----------------------------------+
                                                                     v
input -> signal -> write at clock + delay -> memory -> read at clock -> sum -> output
                                                                                 |
                                                              host feedback <----+
```

The voices are added **after** the memory. The host supplies protection, levels, filter, feedback and `MIX`.

## Panel

| Position | Operator 1: patterns | Operator 2 |
|---|---|---|
| 0 | Track off | None. Input delay is 3/16 of the cycle `[render T6]` |
| 1 | `lengths`: each voice's pattern is made shorter | `STEP GATES`: a step that is on lets the input through and mutes the track |
| 2 | `repeats`: masks bits of the step number, which repeats parts | `INSTRUMENT MUTES` (high) and `DELAY` (low) |
| 3 | `pattern`: pick a pattern per voice, 0 for none | `xor` waveform, transpose, attack and decay |
| 4 | `random`: shuffle the notes, 0 for silence | `xor` modulation type, amount, rate and volume |

Operand 1 is four groups of four switches: `#1`, `#2` and `#3` for the three voices, then `TRANSPOSE`, which can be
negative. With all of them at 0, position 1 plays the original song.

The two `xor` rows change instrument parameters for all instruments at once, bit by bit. This is quick to explore and hard to predict.

LEDs follow steps and instruments `[code: process]`.

## Behavior

| Control | Input delay | Play position | Track |
|---|---|---|---|
| Free clock | Follows the clock | | Tempo and sound quality follow the clock. Pitch is corrected `[code]` |
| `SYNC` | Same | Cycle aligned to the song | Song step from `hostPosition`, so the song position decides which patterns play `[code]` |
| `WRITE PROTECT` | Loops the delayed input `[render T2]` | Runs on | **Goes on and can still be changed or turned off** `[render T6, T10]` |
| `REV` | Backward when protected `[render T2]`. The delay becomes the cycle minus the delay `[code]` | Counts down | Patterns run backward, sounds stay forward `[about, code]` |
| `RESET` | Emptied, or kept if protected | Restarts with sync off `[render T4]` | Restarts `[code: reset, rst]` |
| Host stopped with sync on | | | Track is off `[code: hostPosition]` |

`clockFreqLimit` is 176400. At 120 BPM `1/8` is halved.

## Reuse This

- `config` text is enough to load a whole song, preset or table. Keep the format short, check it in `init()` and let the tape
  invite the user to click.
- Correct pitch and envelopes for `params[CLOCK_FREQ_PARAM_INDEX]` if the clock should set tempo and quality but not tuning.

## Watch Out

The track is not in the memory, so protecting never freezes it. That is useful here: protect a loop of
the input and keep remixing the track over it. If you want the track in the loop, turn up the host's feedback before you
protect.

## Unknown

The full song format, and what each `xor` bit does to the sound. Those are for the author to document.

## Evidence

About, panel rows, Config and Code blocks and programs in [the bank](<../../examples/banks/JS80RMX Firmware.p8bank>). Tests in
[Render Tests](renderTests.md). `T6` here: program `A0` with silent input, protected at 4 s and operator 1 set to 0 at 6 s. The
track went on after protecting and stopped at the operator change. Also the test phrase with every knob at 0.
