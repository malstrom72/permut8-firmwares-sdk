# Rendering Firmwares

`tools/bin/RenderPermut8` plays a compiled `.gazl` firmware or a `.p8bank` through the Permut8
installed on your computer and writes the result to a WAV file. Use it to hear or measure what a
firmware does without opening a DAW.

This is the real plug-in, not a simulation. For a check that needs no plug-in, see
[Run The Firmware](Validation.md#run-the-firmware).

## Requirements

- Permut8 1.2.3 (the 2024 release) or later, installed and registered. An unregistered Permut8
  never runs custom firmware.
- macOS or 64-bit Windows. There is no Linux version, so the tool does not work in Linux containers
  or cloud sandboxes.

Check the installation first:

```sh
references/permut8-firmwares-sdk/tools/bin/RenderPermut8 --check
```

It prints which Permut8 it found, the version, and whether it is registered. The usual plug-in
folders are searched; use `--plug-in <path>` for a copy somewhere else.

The first time the tool runs on a Mac, macOS may check it with Apple, which needs a network connection.

## Render A Firmware

```sh
references/permut8-firmwares-sdk/tools/bin/RenderPermut8 \
  --input drums.wav \
  <path-to-compiled.gazl> out.wav \
  --set Operand2High=0x40 \
  --at 1.5 Mix=50
```

On Windows, use `RenderPermut8.exe`:

```bat
references\permut8-firmwares-sdk\tools\bin\RenderPermut8.exe ^
  --input drums.wav ^
  <path-to-compiled.gazl> out.wav ^
  --set Operand2High=0x40 ^
  --at 1.5 Mix=50
```

`--set` sets a knob before the render, and `--at` changes one during it, here after 1.5 seconds.
Repeat them for more knobs.

**Set the operands.** With only a `.gazl`, every knob is neutral: levels at 0 dB, filter off, Mix at
100 %, clock at 44.1 kHz, and the operators and operands at 0. Many firmwares do nothing audible
there. RingMod, for example, then sounds exactly like Permut8 without a firmware.

## Render A Bank

```sh
references/permut8-firmwares-sdk/tools/bin/RenderPermut8 \
  --input drums.wav \
  --program A2 \
  <path-to-bank.p8bank> out.wav
```

Programs are named `A0` to `C9`. Without `--program`, the bank's current program plays. `--set` and
`--at` work here too, on top of the program's own settings.

## Knobs

Names and values are the ones used in `.p8bank` files. `RenderPermut8 --help` lists all the names.
Quote values that contain spaces:

```sh
--set Operator1=MUL --set Operand1High=0x40 --set ClockFreq="22.05 kHz" --set "FilterFreq=LP 5000"
```

With `SyncMode` on, `ClockFreq` is a note value such as `1/4`. The song plays from the start during
the whole render, at 120 BPM unless you pass `--tempo`.

Each `--set` and `--at` prints the value Permut8 ended up with. Check that line, because a mistyped
value can get through: `Mix=5O%`, with the letter O, becomes 5 %.

## Input And Output

- The input is a mono or stereo WAV file. Without `--input`, the firmware gets 5 seconds of silence.
- `--seconds` sets the length. The default is the length of the input, so make it longer to hear
  echoes ring out.
- The input file decides the sample rate. Without one, use `--rate`; the default is 44100.
- The output name must end with `.wav`. The file is stereo, 32-bit float, with Permut8's latency
  removed. An existing file is replaced once the new one is complete.
- The same command gives the same file every time, so you can compare two renders with `cmp`,
  or `fc /b` on Windows.
- The last line printed shows the peak and RMS level, a quick way to spot silence or a level over
  full scale.

## Exit Codes

| Code | Meaning                                                                 |
| ---- | ----------------------------------------------------------------------- |
| 0    | The file was written                                                    |
| 1    | Wrong arguments, a file that can't be read or written, or another error |
| 2    | Permut8 was not found                                                   |
| 3    | Permut8 is not registered                                               |
| 4    | Permut8 refused the firmware; its own message is printed first          |

## If The Firmware Crashes

Permut8 switches off a firmware that crashes, calls `abort()`, or gets stuck in a loop. It does so
without a message, and its built-in operators play the rest of the render. **The exit code is still
0.** If the sound suddenly turns into plain Permut8, suspect a crash.

To check, make a second render without the firmware and compare the two files:

- For a `.gazl`, render `examples/banks/Empty.p8bank` with the same input and the same knobs.
- For a bank, remove the whole `Firmware` block from a copy of the `.p8bank`, which is plain text, and
  render the same program from the copy.

If the files are the same from some point on, the firmware was probably switched off there. If they
are the same from the start, it may only be that the knobs are neutral, so set the operands first.

Sound that is left in the delay memory can keep the files different for several seconds after a crash,
and feedback can do so for the whole render. Add `--set FeedbackAmount=0` to both renders, and use an
input that keeps playing for 10 seconds or more.

`DEBUG` is off and `trace()` output is not shown, for a `.gazl` too. To see traces, load the firmware
from the [Permut8 console](Compiling%20and%20Loading%20Firmwares.md).

## What A Render Does Not Show

A render proves that Permut8 loads the firmware and lets you judge the sound. It does not show the
sticker, tape text, about text or LEDs, or how a DAW project saves the firmware. Check those in the
plug-in, see [Load In Permut8](Validation.md#load-in-permut8).
