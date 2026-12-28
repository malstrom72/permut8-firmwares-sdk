# Firmware Design Conventions

What users already expect from the switches around your firmware, how to keep it working, and when to break it.

Read this before you propose a panel layout. Host functions and globals are in the
[Firmware API](Permut8%20Firmware%20API.md), the switches as users know them in the
[User Guide](Permut8%20User%20Guide.md), and real examples in the [Firmware Catalogue](Firmware%20Catalogue.md).
`T` numbers point to [Render Tests](firmwares/renderTests.md).

## The Loop Workflow

Permut8 always records, in every effect, also in one that has no delay you can hear. Users rely on this:

1. Play something. The last memory cycle is in memory.
2. Turn on `WRITE PROTECT`. That cycle now repeats, in time with the song if `SYNC` is on.
3. Stop the input, change operators, operands and programs, and hear the loop through the new settings.
4. Turn on `REV` to play the loop backward, or `RESET` with `SYNC` off to start it from the beginning.
5. Save the song. The protected memory is saved with it.

A full patch replaces the engine that does this, so **your code decides whether it still works**. It takes two lines. A
[mod patch](firmwares/modPatches.md) gets it for free.

## Process The Read-Back Frame

For an effect that works on its input:

```impala
global int array signal[2]

function process()
locals array inputSignal[2]
{
	loop {
		write(global clock, 1, global signal);
		read(global clock, 1, inputSignal);
		// Process inputSignal, not signal.
		global signal[0] = (int) inputSignal[0];
		global signal[1] = (int) inputSignal[1];
		yield();
	}
}
```

While recording, the frame you read is the one you just wrote, so nothing is lost and no delay is added. While protected,
the host ignores `write()`, so the frame you read is the recorded loop. Your code never has to look at the switch.

If you write the input and then process `signal`, everything seems fine until someone protects a loop. Then they hear the live input,
or silence. `T7` shows both versions.

The same two lines are in `process()` of
[trancelvania_code.impala](../examples/Firmwares/trancelvania_code.impala) and
[fooBar_code.impala](../examples/Firmwares/fooBar_code.impala). A delay does the same with `read(clock - delay, ...)`, as in
[ringmod_code.impala](../examples/Firmwares/ringmod_code.impala).

**Write the input, not the result.** You can write the finished sound to memory instead, as Specular and Vortex do. A
protected loop then repeats what was heard, but the knobs no longer change it. Do this only if the sound comes from inside the
firmware, or if you need memory for the output.

## What The Switches Do

### `REV`

`REV` makes `clock` count down. What that sounds like depends on what is in memory:

| Situation | Result |
|---|---|
| Recording, read at `clock` | Input passes forward, no change (`T3`) |
| Recording, read at `clock - d` | The delay becomes one cycle minus `d` (`T3`, [Pong](firmwares/pong.md)) |
| Recording, read one position **behind** `clock` | Silence for a cycle, then everything one cycle late (`T3`, [Vortex](firmwares/vortex.md)) |
| Protected loop | Plays backward (`T2`) |
| Right after turning it on, with a delay or a slice from the cycle before | Older sound plays backward. This fades out after a cycle, as the user guide says |

If you count your own clock between updates, count in the right direction. Fill batch buffers in the other order too. Phases that are
computed from the clock must also move backward, or they jump ([RingMod](firmwares/ringmod.md)).

### `SYNC` And Short Cycles

With sync on, one pass of `clock` from 0 to 65535 is the length on `CLOCK FREQ`. Take the step from the top bits of
`clock`, and the pattern stays on the beat. Do not add a second tempo control.

If a cycle is too short for the highest allowed clock frequency, the host doubles its length, and nothing on the panel shows
it. At 120 BPM `1/8` becomes `1/4` in ten of the bundled firmwares, and in the other three it becomes even longer. The rule and
a table are in [Clock Limits And Sync](Permut8%20Firmware%20API.md#clock-limits-and-sync). Leave out `clockFreqLimit` unless you need it.

Decide what happens when sync is on and the host is stopped (`hostPosition` is `-1`). BitBox, JS80RMX and Vortex
go quiet, since they would otherwise play by themselves. Effects normally carry on.

### `RESET`

The host empties the memory unless it is protected, and with sync off it puts `clock` back to 0. So a protected loop starts
again by itself, **if you use the host's `clock`**. Bender counts its own and does not restart, which is a bug (`T4`). Use `reset()` for
filters, envelopes and phases, and do not clear tables in it.

### `WRITE PROTECT`

Leave it to the host. `HOLD` in [Beatrick](firmwares/beatrick.md) shows how to protect single steps in addition, by
not calling `write()` for them.

## Stay Fully Wet

The host has `MIX`, and only the host can line up dry and wet, because the delay through Permut8 changes with the clock. So:

- Output the effect only. No dry signal, no blend control, and no filtered part of the input "for clarity". If the user should
  have it as an option, ask first.
- A crossfade to avoid clicks, as in FooBar, is fine. It is not a level the user sets.
- Do not add feedback, input gain or a tone filter just to have them. They are already around your patch, in the order shown in
  [Signal Chain Around a Patch](Permut8%20Firmware%20API.md#signal-chain-around-a-patch).
- With `WRITE PROTECT` on, the input and the feedback cannot reach a firmware that reads its sound from memory, and only the
  `OUT` filter placement is useful. Anything the user should still be able to shape on a loop must be in your firmware.

## Panel Habits

| Habit | Examples | Exceptions |
|---|---|---|
| Operator at 0 is off or plain | Beatrick, BitBox, FooBar, Pong operator 2 | Trancelvania operator 1 at 0 opens the gate for half a cycle. Vortex at 0 rings out |
| Leftmost switch is the first step or the lowest band | Beatrick, BitBox, Trancelvania, Pong, Specular | |
| 16 switches are 16 steps of a cycle | Beatrick, BitBox, FooBar, Trancelvania | |
| Delays and rates use the exponential table | RingMod, Bender | JS80RMX's input delay is linear |
| The low operand is the right channel, the high one the left | RingMod, Bender `DLY`, Trancelvania position 4 | |
| LEDs show what is happening now, not the switch settings | Step in Beatrick, input level in Bender, taps in Pong | |
| Unused operators do nothing, and only one row has a label | RingMod, Specular, Mozaik | |

More in [Operand Scaling Conventions](Operand%20Scaling%20Conventions.md) and the
[Firmware Assets Guide](Firmware%20Assets%20Guide.md).

## `updateMask` And The First `update()`

With an `updateMask`, the host does not make the first call to `update()` if every parameter in the mask is zero. It calls it
when one of them changes (`T8`). Tables that only `update()` fills are then still empty. Beatrick and Specular are silent for
this reason when a program or project opens with the masked knobs at zero.

Let `init()` call `update()`. The parameters still read as zero there, which is just the case that the host leaves out.

## Deliberate Exceptions

These are choices by the author, not patterns to copy without thinking:

| Firmware | What is different | Why it makes sense there |
|---|---|---|
| [Mozaik](firmwares/mozaik.md) | `WRITE PROTECT` holds one tiny block, not the cycle | The effect is a freeze |
| [Specular](firmwares/specular.md), [Vortex](firmwares/vortex.md) | The loop is the finished sound | The memory is the output buffer, or there is no input to process |
| [JS80RMX](firmwares/js80rmx.md) | The track plays on over a protected loop | You remix one over the other |
| [BitBox](firmwares/bitbox.md), [Reciter](firmwares/reciter.md) | No loop at all | Generators |

The reasons are our reading of the result. Only the behavior is tested.

## Known Bugs, Not Conventions

The bundled firmwares get these wrong. Do not copy them:

| Firmware | Bug | Cause, and what to do instead |
|---|---|---|
| [FooBar](firmwares/fooBar.md), [Flakes](firmwares/flakes.md) | A protected loop keeps playing forward in `REV`. Only the steps or notes run backward | They mirror `clock` in `REV`, and use the mirrored value to read and write. Use the real `clock` for the memory |
| [RingMod](firmwares/ringmod.md) | Clicks in `REV` with sync on | The phase is set from `clock`, but moves forward inside the batch while `clock` goes down. Move it with the clock |
| [Bender](firmwares/bender.md) | `RESET` does not restart a protected loop | With sync off it never reads `global clock`. Reload the local clock with sync off too |

## Before You Propose A Panel

1. Find the closest firmware in the [catalogue](Firmware%20Catalogue.md#find-an-example-by-task) and read its note.
2. Say which signal goes through the read-back pair. If the answer is none, say what the user loses.
3. Write down what `WRITE PROTECT`, `REV`, `RESET` and `SYNC` will do. The normal behavior is the default.
4. If another meaning would be better, offer it as a choice, with what it replaces. Do not just build it.
5. Only then hand out operators and operands.
6. Mention every exception in the about text.

### Worked Example: A Vocoder

This comes from a real session with an agent. It is not one of the bundled firmwares.

The agent proposed that `WRITE PROTECT` should freeze a vowel and `REV` should turn the spectrum upside down. Both are
nice ideas, and both take away something the user had: record a phrase, sync and protect it, and play it forward or backward
through the vocoder.

| Question | Better answer |
|---|---|
| What is recorded? | The voice, with `write(clock, ...)` |
| What is analyzed? | The frame read back at `clock`. A protected phrase then keeps talking while the user changes the carrier |
| `REV` | The recorded phrase backward through the vocoder, with no extra code |
| Speech is hard to understand | Use noise as the carrier for consonants. The agent had mixed in high-passed speech, so at 100 % `MIX` the original voice was heard. The voice should only control the synthesized carriers |
| Freeze a vowel, flip the spectrum | Good candidates for an operator position. Ask the user |

## Check It

Try the workflow on your own firmware with [RenderPermut8](Rendering%20Firmwares.md). It can operate all these switches:

```sh
tools/bin/RenderPermut8 --input phrase.wav my_code.gazl loop.wav --seconds 12 \
  --set SyncMode=Standard --set ClockFreq=1/1 \
  --at 3.95 WriteProtect=On --at 6 Operator2=2 --at 8 Reverse=On
```

`phrase.wav` is a recognizable phrase that ends after 4 seconds. The loop should go on, change its sound at 6 seconds and turn
backward at 8. Then:

- Render once without protection, for comparison.
- With `SyncMode=Off`, flip `Reset` with protection on and off.
- Render at two tempos, with a short cycle in one of them.
- Test a stopped host, MIDI and saved projects in a DAW. The renderer cannot do them, and `runPermut8Firmware.sh` keeps sync,
  reverse and write protect off.

If you can listen, compare dry and processed sound at the same loudness, and use the same input for every version. Report
what you measured apart from what you heard.
