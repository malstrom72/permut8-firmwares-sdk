# Firmware Catalogue

The 13 alternative firmwares in `examples/banks`: what they do, what happens when you flip a switch, and where the
code or the test behind that is. Use it to find an example to learn from. The rules they share are in
[Firmware Design Conventions](Firmware%20Design%20Conventions.md).

## Overview

| Firmware | What it is | Version | Source |
|---|---|---|---|
| [Beatrick](firmwares/beatrick.md) | Beat slicer with step effects | 1.1, 2012 to 2014 | [Impala](../examples/Firmwares/beatrick_code.impala) |
| [Bender](firmwares/bender.md) | Waveshaper you draw with switches | 1.0, 2014 | [Impala](../examples/Firmwares/bender_code.impala) |
| [BitBox](firmwares/bitbox.md) | Drum machine that ducks the input | 1.1, 2014 to 2020 | [Impala](../examples/Firmwares/bitbox_code.impala) |
| [Flakes](firmwares/flakes.md) | Synthesizer that plays the input | 1.0, 2015 | [Impala](../GAZL/tests/impala/sources/flakes_code.impala) |
| [FooBar](firmwares/fooBar.md) | Effect sequencer | 1.0, 2015 to 2020 | [Impala](../examples/Firmwares/fooBar_code.impala) |
| [JS80RMX](firmwares/js80rmx.md) | JS80TRX song player and remixer | 1.0, 2020 | Bank only |
| [Mozaik](firmwares/mozaik.md) | Buffer freeze and pitch shifter | 1.0, 2014 | [Impala](../GAZL/tests/impala/sources/mozaik_code.impala) |
| [Pong](firmwares/pong.md) | Multi-tap delay | 1.0, 2014 | [Impala](../examples/Firmwares/pong_code.impala) |
| [Reciter](firmwares/reciter.md) | Speech synthesizer | 1.1, 2012 to 2014 | Bank only |
| [RingMod](firmwares/ringmod.md) | Stereo delay and ring modulator | 1.0, 2012 to 2014 | [Impala](../examples/Firmwares/ringmod_code.impala) |
| [Specular](firmwares/specular.md) | Spectral resynthesizer | 1.0, 2016 | Bank only |
| [Trancelvania](firmwares/trancelvania.md) | Trance gate and filter patterns | 1.0, 2015 | [Impala](../examples/Firmwares/trancelvania_code.impala) |
| [Vortex](firmwares/vortex.md) | Generative noise machine | 1.0, 2020 | Bank only |

Every bank has Code, Logo and About blocks. JS80RMX and Reciter also have a Config block. The nine sources
render exactly like their banks ([T1](firmwares/renderTests.md#t1-does-the-public-source-match-the-bank)). Seven are in
`examples/Firmwares`. Flakes and Mozaik are in the Impala compiler's tests, `GAZL/tests/impala/sources`.

## What Happens When You Flip A Switch

Tested by render with simple settings, see `T2`, `T3` and `T4` in [Render Tests](firmwares/renderTests.md).

| Firmware | In memory | Loop when protected | Knobs work on the loop | `REV` on the loop | `RESET` restarts the loop | Clock limit |
|---|---|---|---|---|---|---|
| Beatrick | Input | Yes | Yes | Backward | Yes | 132300 |
| Bender | Input | Yes | Yes | Backward | **No** | 132300 |
| BitBox | Output, never read | **No** | | No effect on the input | | 132300 |
| Flakes | Input | Yes, except new `COMB` sound | Yes | **Forward**, notes backward | Yes | 132300 |
| FooBar | Input | Yes | Yes | **Forward**, steps backward | Yes | 132300 |
| JS80RMX | Input, written ahead by the delay | Yes, the track plays on | Track only | Backward | Yes | 176400 |
| Mozaik | Input | **One short block** | Pitch and crush | Block goes on | No | 132300 |
| Pong | Input | Yes | Yes | Backward | Yes | 88200 |
| Reciter | Not used | **No** | | No effect | Restarts the speech | 88200 |
| RingMod | Input | Yes | Yes | Backward | Yes | 132300 |
| Specular | **Output** | Yes | **No** | Backward | Yes | 44100 |
| Trancelvania | Input | Yes | Yes | Backward | Yes | 176400 |
| Vortex | **Output** | Yes | **No** | Backward | Yes | 132300 |

Bender's `RESET`, and `REV` in FooBar and Flakes, are [known bugs](Firmware%20Design%20Conventions.md#known-bugs-not-conventions),
as are the clicks from RingMod in synced `REV`.

While recording, `REV` leaves zero-delay sound as it is. Specular and Vortex are the exceptions: they come one cycle late. The clock
limit makes [short synced cycles longer](Permut8%20Firmware%20API.md#clock-limits-and-sync).

## Find An Example By Task

| You want to build | Look at | For |
|---|---|---|
| Any effect on the input that keeps **live looping** | [Trancelvania](firmwares/trancelvania.md), then the [conventions](Firmware%20Design%20Conventions.md#process-the-read-back-frame) | The write and read-back pair |
| A first full patch | [RingMod](firmwares/ringmod.md) | The smallest complete one |
| Delay, reverb-like echoes | [Pong](firmwares/pong.md), [RingMod](firmwares/ringmod.md) | Taps in batches, stereo delays |
| A change in read position only | [Mod patches](firmwares/modPatches.md) | The host keeps recording |
| **Rhythmic gating**, step filters | [Trancelvania](firmwares/trancelvania.md) | Steps from `clock`, envelopes |
| Beat slicing, stutter, tape stop | [Beatrick](firmwares/beatrick.md), [FooBar](firmwares/fooBar.md) | Step tables, holding single steps |
| Sequenced effects, repeatable random | [FooBar](firmwares/fooBar.md), [Vortex](firmwares/vortex.md) | Seeds, patterns over two cycles |
| Distortion, bit effects | [Bender](firmwares/bender.md) | Curves from switches, level LEDs |
| **Spectral processing**, vocoder-like effects | [Specular](firmwares/specular.md), and the [vocoder example](Firmware%20Design%20Conventions.md#worked-example-a-vocoder) | Spreading an FFT over time, bands on switches |
| Freeze, pitch shift, grains | [Mozaik](firmwares/mozaik.md), [Flakes](firmwares/flakes.md) | Finding a waveform cycle, grains |
| **Synthesis** from the input, MIDI notes | [Flakes](firmwares/flakes.md) | Notes that choose where to read |
| Synthesis from nothing | [BitBox](firmwares/bitbox.md), [Vortex](firmwares/vortex.md), [JS80RMX](firmwares/js80rmx.md) | Drums, generative voices, a song player |
| Ducking the input to a beat | [BitBox](firmwares/bitbox.md) | The pump gain |
| Text or a link as a setting | [Reciter](firmwares/reciter.md), [JS80RMX](firmwares/js80rmx.md) | `config` and a tape to click |

Start from a public source when you can. Use the bank-only notes for ideas and for what users know, not as code to copy.

## How To Read The Evidence

| Tag | Means |
|---|---|
| `[about]`, `[panel]` | The bank's about text or panel labels say so |
| `[code]`, `[code: name]` | Read in the source, or for bank-only firmwares in the GAZL in the bank's `Code` block. The name is a function or variable |
| `[render T2]` | Measured with that test in [Render Tests](firmwares/renderTests.md) |
| `[inferred]` | A conclusion, not something seen directly |

An untagged row in a panel table comes from the panel labels, the about text and the code together. Values like `80` and `FF` are
operands in hexadecimal, as on the display. A pair such as `F0 00` is the high and the low operand. A program shows one
setting that works, not the whole range.

## Mod Patches

`linSubMod` and `BitMaskMod` are source examples without banks. They are compared with full patches in
[Two Mod Patches For Comparison](firmwares/modPatches.md).
