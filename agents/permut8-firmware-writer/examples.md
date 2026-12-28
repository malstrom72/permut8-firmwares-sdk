# Example Selection

Use examples as implementation references, not as generic templates.

To find the closest one, use the table by task in the
[Firmware Catalogue](../../docs/Firmware%20Catalogue.md#find-an-example-by-task) and read that firmware's
note. It says how the example reacts to `WRITE PROTECT`, `REV`, `RESET` and `SYNC`, and what not to copy.
The shared rules are in [Firmware Design Conventions](../../docs/Firmware%20Design%20Conventions.md).

- Start from [ringmod_code.impala](../../examples/Firmwares/ringmod_code.impala) for compact
  full-patch DSP that processes `global signal[2]`, uses `yield()`, reads/writes delay
  memory, and has simple panel text.
- Start from [linSubMod_code.impala](../../examples/Firmwares/linSubMod_code.impala) for a compact
  mod patch that works through `global positions[2]`.
- Start from [bender_code.impala](../../examples/Firmwares/bender_code.impala) for
  mode-per-row panel text, multiple operator modes, and explanatory about text.
- Start from [pong_code.impala](../../examples/Firmwares/pong_code.impala) for stacked
  per-switch labels and multi-tap delay behavior.
- Start from [beatrick_code.impala](../../examples/Firmwares/beatrick_code.impala) for
  plain descriptive panel text and step-oriented behavior.
- Start from [trancelvania_code.impala](../../examples/Firmwares/trancelvania_code.impala) for
  gates, trance gates and other step-based volume effects. It has step patterns on the switches,
  attack and release, and several modes. Its `clockFreqLimit` halves short sync settings; leave it
  out in new firmwares if you can.
- For modulated delays such as chorus, flanger, vibrato, and pitch effects, write the input
  to memory each sample and read it back from an LFO-modulated fractional delay. Use the
  fractional-delay note in the Firmware API `read()` section. Interpolate both the LFO/table
  lookup and the delay-line read to avoid stepping or resampling noise. Output fully wet and
  let the host `MIX` and feedback controls handle blend and resonance.
- For tempo-synced step sequencers, gates, parameter sequencers, and beat effects, drive the
  step phase from `clock` and use `hostPosition` only for cross-cycle evolution. Avoid adding
  a redundant global step-rate control; the user already sets the memory-cycle rate with sync
  mode and `CLOCK FREQ`. Use operator modes or operands for subdivisions only when the
  firmware needs musically distinct patterns inside the selected cycle. Leave out
  `clockFreqLimit`, or short sync settings run at half speed. Decide what happens when sync is on
  and the host is stopped (`hostPosition` is `-1`), and tell the user.

  ```impala
  // 16 steps across one memory cycle. Use >>> 13 for 8 steps.
  step = (clock >>> 12) & 15;

  // Run unsynced, or synced only while the host transport is playing.
  if (((int) global params[SWITCHES_PARAM_INDEX] & SWITCHES_SYNC_MASK) == 0
          || global hostPosition >= 0) {
      cycle = 0;
      if (global hostPosition >= 0) {
          cycle = global hostPosition / (HOST_POSITION_PPQ * 4);
      }
      absStep = cycle * 16 + step;
      // Use absStep for repeatable cross-cycle variation.
  }
  ```

  Key pseudo-random or generated values from `absStep` rather than `step` when the sequence
  should evolve from one memory cycle to the next but repeat identically on playback.
  `trancelvania` and `bitbox` show clock-based stepping; `fooBar` shows `hostPosition` used
  for a cross-cycle index.
- Use [examples/screenshots](../../examples/screenshots) when checking visual expectations for
  stickers and bank examples.
- Use [Impala Snippets.txt](../../examples/Firmwares/Impala%20Snippets.txt) when a firmware
  needs reusable tables or helper routines, such as Permut8-style exponential tables or
  string/numeric conversion. Copy only the needed snippet into the firmware source. Impala 2
  also has `import`, so a helper set shared across firmwares can live in its own unit.

When adapting an example:

- Preserve the firmware shape unless the user's request clearly calls for a full patch vs mod
  patch change.
- Keep source and compiled code consistently named. When a firmware also has logo or about
  assets, keep those names aligned with the source prefix.
- Recompile Impala and regenerate the bank after changes.
- When `RenderPermut8` works, render the original example and your version with the same input and
  knobs to see what the change did.
- Validate the about text and sticker assets when touched.
