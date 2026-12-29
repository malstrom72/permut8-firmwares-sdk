# Source Map

Use these repository files as the grounding map for Permut8 firmware work.

## Core SDK References

- [README.md](../../README.md): repository structure, terminology, quick start, and
  high-level constraints.
- [docs/README.md](../../docs/README.md): documentation index grouped by reader goal.
- [docs/Permut8 Firmware API.md](../../docs/Permut8%20Firmware%20API.md): host API,
  native functions, globals, entry points, patch types, performance rules, and minimal
  skeletons.
- [docs/Compiling and Loading Firmwares.md](../../docs/Compiling%20and%20Loading%20Firmwares.md):
  Impala compile workflow, firmware development folder, console loading, debug behavior,
  and saved project behavior.
- [docs/Creating P8Bank Files.md](../../docs/Creating%20P8Bank%20Files.md): bank file
  structure, `tools/createP8Bank.nuxjs.js`, template usage, escaping, and release packaging.
- [docs/Firmware Assets Guide.md](../../docs/Firmware%20Assets%20Guide.md): tape text,
  IVG sticker graphics, CustomBBL special characters, and about text.
- [docs/Firmware Design Conventions.md](../../docs/Firmware%20Design%20Conventions.md): the loop
  workflow users expect, the read-back pattern that preserves it, panel habits, and known exceptions.
  Read it before proposing panel mappings.
- [docs/Rendering Firmwares.md](../../docs/Rendering%20Firmwares.md): playing a firmware or bank
  through the installed Permut8 with `tools/bin/RenderPermut8`, and how to spot a crash.
- [docs/Validation.md](../../docs/Validation.md): practical compile, package, asset, and
  load checks.

## Product Reference

- [docs/Permut8 User Guide.md](../../docs/Permut8%20User%20Guide.md): product behavior,
  front-panel terminology, parameters, MIDI control, and user-facing feature descriptions.
- [docs/Permut8 User Guide.pdf](../../docs/Permut8%20User%20Guide.pdf): original user
  guide source.

## Firmware Examples

- [docs/Firmware Catalogue.md](../../docs/Firmware%20Catalogue.md): all 13 bundled firmwares, with a
  table of examples by task and one technical note each, including the four without source here.
- [GAZL/tests/impala/sources](../../GAZL/tests/impala/sources): the Impala compiler's tests. They include the sources of
  Flakes and Mozaik. The other files are compiler tests, not examples to copy.
- [docs/firmwares/renderTests.md](../../docs/firmwares/renderTests.md): the renders behind those notes,
  to repeat on your own firmware.
- [examples/Firmwares/ringmod_code.impala](../../examples/Firmwares/ringmod_code.impala):
  compact full-patch reference.
- [examples/Firmwares/linSubMod_code.impala](../../examples/Firmwares/linSubMod_code.impala):
  compact mod-patch reference.
- [examples/Firmwares/pong_code.impala](../../examples/Firmwares/pong_code.impala):
  panel text and multi-tap behavior reference.
- [examples/Firmwares/bender_code.impala](../../examples/Firmwares/bender_code.impala):
  mode-per-row panel text and waveshaping reference.
- [examples/Firmwares/beatrick_code.impala](../../examples/Firmwares/beatrick_code.impala):
  plain descriptive panel text, step-oriented behavior, and about text reference.
- [examples/Firmwares/trancelvania_code.impala](../../examples/Firmwares/trancelvania_code.impala):
  tempo-synced step gate with attack and release.
- [examples/Firmwares](../../examples/Firmwares): source and compiled GAZL examples,
  plus optional logo and about assets where available.
- [examples/banks](../../examples/banks): reference `.p8bank` files for program field
  formats, preset values, factory/user bank examples, and firmware-bank preset design.
- [examples/Firmwares/Impala Snippets.txt](../../examples/Firmwares/Impala%20Snippets.txt):
  copy-paste Impala utility snippets, including Permut8-style exponential tables and
  string/numeric helpers. Impala 2 does have `import`, so shared helpers can live in their own
  unit instead; paste a snippet when you only need one piece of it.
- [examples/screenshots](../../examples/screenshots): screenshots of example banks and
  no-firmware state for visual alignment.

## Tools

- [tools/createP8Bank.nuxjs.js](../../tools/createP8Bank.nuxjs.js): bank writer.
- [tools/gazlCompactor.nuxjs.js](../../tools/gazlCompactor.nuxjs.js): optional release-size GAZL
  text compactor.
- `tools/bin/RenderPermut8` (`RenderPermut8.exe` on Windows): plays a `.gazl` or `.p8bank` through the
  installed Permut8 and writes a WAV file. `--help` lists the options and knob names.
- [tools/runPermut8Firmware.sh](../../tools/runPermut8Firmware.sh) (`.cmd` on Windows): runs a compiled
  firmware without Permut8 and prints a checksum of its output.
- [tools/benchPermut8Firmware.sh](../../tools/benchPermut8Firmware.sh) (`.cmd` on Windows): times a
  compiled firmware, to compare two versions.
- [impala/permut8natives.impala](../../impala/permut8natives.impala): the Permut8 host natives
  as Impala prototypes. Copy it next to a firmware source and `import "permut8natives.impala"`
  to have the compiler check native call sites. Replaces the retired `gazl-validate` pass and
  its `nativeCallbackSignatures.gazl` manifest.
- [tools/update-firmware-toolchain.sh](../../tools/update-firmware-toolchain.sh):
  builds Unix tools in `tools/bin` when needed, rebuilds the NuXJS runtime, stages the
  Impala compiler, refreshes the firmware runtime files in `examples/Firmwares` from the
  authoritative `GAZL` copy, and builds the IVG renderer for sticker validation.
- [tools/convert-user-guide.sh](../../tools/convert-user-guide.sh): regenerates the
  Markdown user guide from source material.
- [GAZL/externals/NuXJS](../../GAZL/externals/NuXJS): bundled NuXJS command-line
  JavaScript runtime source from the vendored [malstrom72/GAZL](https://github.com/malstrom72/GAZL)
  copy. General runtime commands should use `tools/bin/NuXJS`; firmware-folder compile
  loops use the copied `examples/Firmwares/NuXJS`. Use this source folder only when
  rebuilding the runtime.

## Language And Renderer References

- [GAZL/README.md](../../GAZL/README.md): GAZL subsystem overview.
- [GAZL/docs/impala/Impala.md](../../GAZL/docs/impala/Impala.md): Impala language reference.
- [GAZL/docs/impala/WhatsNewInImpala2.md](../../GAZL/docs/impala/WhatsNewInImpala2.md): what
  changed from Impala 1.0 — structs, typed pointers, `import`, `functype`, `return`, `sizeof`,
  and the short list of 1.0 spellings 2.0 refuses. Read this before porting old firmware.
- [GAZL/docs/impala/Impala2.md](../../GAZL/docs/impala/Impala2.md): the full 2.0 reference and
  the reasoning behind its design.
- [GAZL/docs/impala/MemorySafetyModel.md](../../GAZL/docs/impala/MemorySafetyModel.md): what
  bounds checking does and does not cover.
- [GAZL/docs/Overview.md](../../GAZL/docs/Overview.md): VM architecture and assembly model.
- [GAZL/docs/gazl/InstructionSet.md](../../GAZL/docs/gazl/InstructionSet.md): opcode reference.
- [IVG/README.md](../../IVG/README.md): IVG subsystem overview.
- [docs/IVG Documentation.md](../../docs/IVG%20Documentation.md): IVG language reference.
- [docs/ImpD Documentation.md](../../docs/ImpD%20Documentation.md): ImpD language reference.
- [IVG/docs/ivgfont Documentation.md](../../IVG/docs/ivgfont%20Documentation.md): IVG font
  format reference.

Prefer the top-level Permut8 docs for firmware behavior. Use GAZL and IVG references when
exact language, VM, or renderer behavior matters.
