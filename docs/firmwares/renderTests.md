# Render Tests Behind The Firmware Notes

The notes in this folder cite these tests as `T1` to `T10`. They were run on macOS with
`tools/bin/RenderPermut8` and Permut8 1.2.4, against the banks in this SDK. Repeat them after changing
a bank, or adapt them to test your own firmware.

[Rendering Firmwares](../Rendering%20Firmwares.md) explains the tool. Always read what it prints: a
firmware that crashes is replaced by the built-in operators, and the exit code is still 0.

## What These Tests Can And Cannot Show

- `RenderPermut8` plays the real plug-in and can operate `SyncMode`, `Reverse`, `WriteProtect` and
  `Reset`. The other test host, `tools/runPermut8Firmware.sh`, forces sync, reverse and write protect
  off, so its checksum says nothing about those switches.
- Not tested here, because a render cannot do it: a stopped transport, jumping in the song, MIDI, the
  LEDs, the memory display, and saving and reopening a project. Statements about those come from the
  code or the about text and are marked that way.
- These are measurements of level, pitch and order. Nobody judged the sound. For a listening test,
  compare dry and processed sound at matched levels and keep the same input for every version.

**"Not registered" in a sandbox.** An agent that runs in a sandbox can be told by `RenderPermut8 --check`
that Permut8 is not registered, although it is registered for the user who is logged in. Run the
check again in the normal user context before you conclude anything. Never ask for registration details.

## The Test Phrase

Sixteen short tones with a sharp attack, each an eighth of a second long and higher than the one before,
so the phrase lasts one memory cycle at 120 BPM with `CLOCK FREQ` at `1/1`. The rising order shows whether
a cycle plays forward or backward, and the attacks show whether each sound does. `phrase.wav` holds the phrase
twice (4 seconds) and then silence. `phraseLong.wav` repeats it all the way.

Any recording with a clear order works, for example a spoken count from one to eight.

Common settings, so that only the firmware is heard:

```sh
COMMON="--set SyncMode=Standard --set ClockFreq=1/1 --set Mix=100 --set FeedbackAmount=0 \
  --set FilterPlacement=Off --set InputLevel=0 --set OutputLevel=0 --set Limiter=Off"
```

## T1: Does The Public Source Match The Bank?

Each of the nine public sources was compiled with the Impala 2 compiler in this SDK and put into a copy
of its bank. Both banks were then rendered:

- The seven in `examples/Firmwares`: programs `A0` to `A9`, 6 seconds each.
- Flakes and Mozaik: all 30 programs, 6 seconds each, and again for 10 seconds with `WRITE PROTECT` on at 3.95 s and
  `REV` at 7 s.

All 190 pairs of WAV files were identical, byte for byte.

## T2: Protected Loop

Record the phrase, protect it, silence the input, then reverse:

```sh
tools/bin/RenderPermut8 --input phrase.wav "examples/banks/Trancelvania Firmware.p8bank" out.wav \
  $COMMON --set Operator1=1 --set Operand1High=0xFF --set Operand1Low=0xFF \
  --set Operator2=1 --set Operand2High=0 --set Operand2Low=0 \
  --at 3.95 WriteProtect=On --at 8 Reverse=On --seconds 12
```

Run it again without `WriteProtect` to see that the sound stops when the input does.

| Firmware | Settings for a plain pass | Loop repeats after protecting | REV on the protected loop |
|---|---|---|---|
| Beatrick | op 1 = 1, all 16 on, op 2 = 0 | yes | backward |
| Bender | all zero | yes | backward |
| BitBox | op 1 = 0, op 2 = 0 | no, silence | silence |
| Flakes | op 1 = 1 (`80 02`), op 2 = 3 (`FF 00`) | yes | audio stays forward |
| FooBar | op 1 = 0, op 2 = 0 | yes | audio stays forward |
| JS80RMX | op 1 = 0, op 2 = 2 (`FF 00`) | yes | backward |
| Mozaik | op 1 `00 00`, op 2 `40 80` | only the last short block | same block, still running |
| Pong | op 1 = 1 (`80 C0`), op 2 = 0 | yes | backward |
| Reciter | program `A0` | speaks as before | no change |
| RingMod | all zero | yes | backward |
| Specular | op 1 `C0 FF`, op 2 `00 80` | yes | backward |
| Trancelvania | op 1 = 1, all 16 on, op 2 = 1 (`00 00`) | yes | backward |
| Vortex | op 1 = 0, op 2 = 0 | yes | backward |

## T3: REV While Recording

As T2, but with `phraseLong.wav`, `Reverse=On` from the start and no protection.

- The phrase passes through forward and at once in Beatrick (after the first cycle), Bender, BitBox, Flakes,
  FooBar, JS80RMX, Mozaik, Pong, RingMod and Trancelvania with the T2 settings. These read the position
  they have just written, so the direction of the clock makes no difference at zero delay.
- Specular and Vortex are silent for one memory cycle. Then the phrase comes out in its normal order, one
  cycle late.
- With a delay, the delay changes. Pong with one tap a quarter of a cycle late sounds three quarters of a
  cycle late in REV.

## T4: RESET

As T2, with `SyncMode=Off`, `ClockFreq="32.768 kHz"` (a 2 second cycle), and
`--at 4.55 Reset=On --at 4.6 Reset=Off`.

- Protection on: the loop starts again from its first tone in every firmware that has a loop, except
  Bender, where it plays on, and Mozaik, which keeps repeating one block.
- Protection off: the memory is emptied. With RingMod, a long delay and feedback, the echoes stop at the
  RESET.

## T5: Short Cycles And The Clock Limit

Trancelvania with `ClockFreq=1/8` at 120 BPM produced the same gate rhythm and levels as with `1/4`. A small probe
firmware that outputs `clock` showed the same halving for limits of 44100, 88200, 132300 and 176400 Hz at
120 and 170 BPM. The table in
[Clock Limits And Sync](../Permut8%20Firmware%20API.md#clock-limits-and-sync) agrees with it.

## T6: Special Cases

Tests of one firmware each. The settings are in the note that cites them.

## T7: Read-Back Frame Or Live Input?

Two versions of the smallest possible full patch. Both write the input at `clock`. One outputs what it
reads back from `clock`, the other outputs `signal` as it came in.

| | Recording | Protected, input silent |
|---|---|---|
| Reads back | input | the loop, also after a RESET |
| Uses live input | input | silence |

The first version calls `write()` all the time, also while protected. The loop survives, so the host ignores
`write()` while `WRITE PROTECT` is on. The firmware does not have to check the switch.

## T8: The First `update()`

A probe firmware counted the calls to `update()` and `reset()`.

- Without `updateMask`, `update()` runs once before the first `reset()`, even with every knob at zero.
- With an `updateMask`, it does not run at the start if all the parameters in the mask are zero. It runs the
  first time one of them changes. `reset()` still runs.
- `init()` can call `update()` itself. The operands read as zero there, also when the program has other values.
  `update()` then runs again with the real values.
- With sync on and no `updateMask`, `update()` ran about 17 times in the first tenths of a second while the clock
  frequency settled.

## T9: Mod Patches

linSubMod with operator 1 at 2 (`20 00`, a delay of an eighth of a cycle), and BitMaskMod with operator 2 at 1
(`DF FF`), run as in T2. Neither calls `read()` or `write()`. In both, the host records, repeats the protected
loop and plays it backward in REV. BitMaskMod had nothing to mask in this test, because operator 1 was off.

## T10: The "Try This" Programs

Each program below was rendered with `phrase.wav`, sync at `1/1`, protection at 3.95 s and `REV` at 8 s, and once more
without protection. All other knobs were left as in the program.

| Program | After the input ends, not protected | Protected |
|---|---|---|
| Beatrick `A1`, Bender `A1`, FooBar `A0`, Trancelvania `A8`, Flakes `A0` | Drops to near silence | Goes on at the same level, also in `REV` |
| Pong `A0`, RingMod `A2`, Specular `A0` | Fades out | Goes on at the same level, also in `REV` |
| Mozaik `A0` | Silence | One held piece |
| BitBox `A0` | Drums go on | Drums go on |
| JS80RMX `A2` | Track goes on | Track and loop go on |
| Vortex `A3` | Quieter voices go on | The loop with the phrase in it goes on |
| Reciter `A0` | Speaks once | Speaks once |
