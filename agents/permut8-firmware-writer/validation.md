# Validation

Use the repository validation guide as the canonical checklist:

[../../docs/Validation.md](../../docs/Validation.md)

Expected agent practice:

- Compile touched `.impala` files to `.gazl` whenever the local toolchain can run.
- Native call signatures are checked by the Impala 2 compiler, not by a separate pass. To get
  that check, copy `impala/permut8natives.impala` next to the firmware source and
  `import "permut8natives.impala"`; a bad argument type or count is then a compile error
  (`E406`). Do not combine an imported prototype with a name-only `extern native` for the
  same name — the top-level namespace is flat, so that is a duplicate declaration.
- Generate or regenerate the `.p8bank` with `tools/createP8Bank.nuxjs.js`.
- For user-facing banks, check that program slots are intentional and preferably include
  named example programs that exercise the firmware's important behaviors.
- Check about text line count and 80-column width.
- Check panel text as a control surface: row lengths for fixed layouts, operator-position
  alignment, visible operand meanings, and avoidance of stacked labels unless switches are
  truly per-column controls.
- Render static `.ivg` stickers with `references/permut8-firmwares-sdk/tools/bin/IVG2PNG`
  when the renderer is available.
- Treat a successful compile, package and sticker render as structural validation, not proof of
  runtime DSP behavior inside Permut8.
- When the final load test in Permut8 was not run, say so.

Do not claim that firmware was tested in Permut8 unless it was actually loaded there.

For direct console development, the example firmware folder includes
`Compile Loop OS X.command` and `Compile Loop Windows.bat`. Those scripts regenerate
matching `.gazl` files when `.impala` sources change. After a firmware has been loaded once
with the Permut8 console patch tool, the patch tool reloads the active firmware when the
watched `.gazl` changes, so the compile loop provides practical hot reload while editing.

## Checking The Sound

Run `references/permut8-firmwares-sdk/tools/bin/RenderPermut8 --check` once per session
(`RenderPermut8.exe` on Windows). If it exits with 0, render the firmware through the installed Permut8 before returning it. If the tool or a
registered Permut8 is not available, say that the sound was not checked, and do not try to work
around it. Never ask the user for their registration details.

- Set the operands with `--set`, or render the bank's programs. With neutral knobs many firmwares
  sound like plain Permut8.
- Compare each printed knob value with the one you meant.
- Exit code 0 does not rule out a crash. Compare with a render of `examples/banks/Empty.p8bank` made
  with the same input and knobs.
- Report a render as "rendered through Permut8", with the version it printed. The panel, sticker,
  about text and saved projects still need a load test.
- Peak and RMS levels show silence and overload, not whether it sounds good. Give the user the WAV
  file to listen to.

See [Rendering Firmwares](../../docs/Rendering%20Firmwares.md) for the options and limits.
