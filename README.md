# Permut8 Firmwares SDK

This repository contains documentation, examples, and helper tools for creating custom
firmwares for Sonic Charge Permut8. A firmware is a sandboxed GAZL program loaded by
Permut8 to replace the virtual DSP or one of the built-in operators. Most firmware source
in this SDK is written in Impala, a small C-like language that compiles to GAZL assembly.

The normal delivery format for a finished firmware is a `.p8bank` file. Console loading is
useful for development and debugging, but users should normally receive a bank file that
embeds the compiled code, optional IVG sticker, optional about text, and 30 program slots.

Permut8 saves the actual firmware code with the DAW project state. Reopening an old project
restores the embedded firmware code that was loaded into that Permut8 instance, not merely a
reference to an external `.gazl`, `.impala`, or `.p8bank` file.

## Getting the SDK

Clone the repository with git:

```sh
git clone https://github.com/malstrom72/permut8-firmwares-sdk.git
```

On a Mac, use `git clone` rather than **Download ZIP** on GitHub. macOS marks everything
that a browser downloads, and it can refuse to run marked programs that aren't notarized by
Apple. In `tools/bin`, that applies to `NuXJS`, `GAZLCmd` and `IVG2PNG`. Files fetched with
git don't get the mark.

## Prerequisites

**No Installation Required** for everyday firmware authoring. NuXJS — the JavaScript
runtime that runs the Impala compiler and bank-packaging tools — comes prebuilt for macOS
and Windows inside `tools/bin`. You do not need to install any compiler, runtime, or build
system to write, compile, and package a `.p8bank` file.

**SDK Maintenance Tools (Not Required for General Use)**

Additional tools are needed only for maintaining or rebuilding the SDK itself:

- **C++ compiler** — to rebuild NuXJS or native GAZL tools from source via
  `update-firmware-toolchain.sh`
- **Python 3 + Docling, and Node.js** — to regenerate the Permut8 User Guide Markdown from
  the original PDF via `bootstrap-docling.sh` and `convert-user-guide.sh` (the conversion
  step post-processes the Markdown with `tools/postprocessUserGuide.js`)

## Technology Overview

- _Permut8 firmware_: a GAZL program loaded by Permut8 to replace DSP behavior.
- _Impala_: the C-like source language used by most example firmwares.
- _GAZL_: the typed virtual machine and readable assembly format used by Permut8 firmwares.
- _P8Bank_: the plain-text `Permut8BankV2` file format used to distribute firmware banks.
- _IVG_: the vector graphics format used for firmware sticker graphics.
- _ImpD_: the small imperative data language used by IVG.

## Repository Structure

- `docs`:
    - [Documentation Index](docs/README.md)
    - [Permut8 Firmware API](docs/Permut8%20Firmware%20API.md)
    - [Compiling and Loading Firmwares](docs/Compiling%20and%20Loading%20Firmwares.md)
    - [Creating P8Bank Files](docs/Creating%20P8Bank%20Files.md)
    - [Firmware Assets Guide](docs/Firmware%20Assets%20Guide.md)
    - [Rendering Firmwares](docs/Rendering%20Firmwares.md)
    - [Validation](docs/Validation.md)
    - [Permut8 User Guide](docs/Permut8%20User%20Guide.md)

- `examples`:
    - Example `.p8bank` files, screenshots, and firmware source/assets.
    - `examples/Firmwares/ringmod_code.impala` is the best compact full-patch starting point.
    - `examples/Firmwares/linSubMod_code.impala` is the best compact mod-patch starting point.

- `impala`:
    - `permut8natives.impala`: the Permut8 host natives as Impala prototypes. `import` it to
      have the compiler check every native call site. See [Validation](docs/Validation.md).

- `tools`:
    - `bin`: prebuilt SDK helper executables and runtime scripts used by the documented
      compile, package, and validation commands.
    - `createP8Bank.nuxjs.js`: wraps compiled GAZL plus optional logo/about assets into a `.p8bank`.
    - `gazlCompactor.nuxjs.js`: strips comments and redundant whitespace from compiled GAZL
      for smaller release banks.
    - `permut8Host.nuxjs.js`, `runPermut8Firmware.{sh,cmd}`: run a compiled firmware outside the
      plugin and print a deterministic checksum of its audio output. See
      [Validation](docs/Validation.md#run-the-firmware).
    - `bin/RenderPermut8`, `bin/RenderPermut8.exe`: play a firmware or bank through the installed
      Permut8 and write a WAV file. Needs a registered Permut8 on macOS or Windows. See
      [Rendering Firmwares](docs/Rendering%20Firmwares.md).
    - `benchPermut8Firmware.{sh,cmd}`: time a compiled firmware, to compare two versions of its code.
      See [Measure an optimization](docs/Permut8%20Firmware%20API.md#measure-an-optimization).
    - `checkPermut8Firmwares.{sh,cmd}` and `permut8FirmwareChecksums.txt`: check every example
      firmware against its committed checksum, so a refactor or toolchain bump that changes
      behavior is caught immediately.
    - `update-firmware-toolchain.sh`: builds Unix tools in `tools/bin` when needed,
      rebuilds the NuXJS runtime, refreshes the firmware compiler files from the
      authoritative `GAZL` copy, and updates the vendored IVG renderer used for sticker
      validation.
    - `convert-user-guide.sh` and `bootstrap-docling.sh`: maintain generated user-guide docs.

- `GAZL`:
    - Vendored GAZL VM, Impala compiler, build scripts, tests, and documentation copied
      from [malstrom72/GAZL](https://github.com/malstrom72/GAZL). This folder is kept as
      a straight upstream copy where practical.
    - Includes the authoritative bundled NuXJS source under `GAZL/externals/NuXJS`;
      built NuXJS executables are kept out of `GAZL/`.

- `IVG`:
    - Vendored IVG renderer, fonts, tools, tests, and documentation used for sticker graphics,
      copied from [malstrom72/IVG](https://github.com/malstrom72/IVG).

- `agents`:
    - Agent instruction packages for AI assistants working with this SDK. See
      [agents/permut8-firmware-writer](agents/permut8-firmware-writer/). For a project
      setup and iteration workflow, see
      [vibe-coding.md](agents/permut8-firmware-writer/vibe-coding.md).

## Quick Start

In a consuming project, keep this SDK under `references/permut8-firmwares-sdk/`
and keep generated work outside the SDK checkout.

Compile the firmware:

```sh
references/permut8-firmwares-sdk/tools/bin/NuXJS \
  references/permut8-firmwares-sdk/tools/bin/impala.nuxjs.js \
  <path-to-source.impala> \
  <path-to-compiled.gazl>
```

Package it as a firmware bank:

```sh
references/permut8-firmwares-sdk/tools/bin/NuXJS \
  references/permut8-firmwares-sdk/tools/createP8Bank.nuxjs.js \
  --name ringmod \
  --code <path-to-compiled.gazl> \
  --logo <path-to-logo.ivg> \
  --about <path-to-about.txt> \
  --compact true \
  --output <path-to-output.p8bank>
```

Omit `--compact true` if you deliberately want readable GAZL embedded in the bank during
debugging.

Load the generated `.p8bank` in Permut8. This compile/package/load path has been
verified with the RingMod example and is the recommended sanity check for the SDK.

The `NuXJS` executable runs the Impala compiler for firmware work. `NuXJS` runs
`impala.nuxjs.js`, which loads the JSPEG-generated `impalaCompiler.js` and
`impalaImportClosure.js` from its own directory, and emits the `.gazl` file that Permut8 can
load. All three scripts must sit side by side.

The compiler is Impala 2. See
[What's New In Impala 2](GAZL/docs/impala/WhatsNewInImpala2.md) for what it adds over 1.0
and the short list of 1.0 spellings it refuses.

## Firmware Authoring

Start with [Permut8 Firmware API](docs/Permut8%20Firmware%20API.md) for the host
globals, native functions, entry points, patch types, and performance rules exposed to
firmware code.

Use [Compiling and Loading Firmwares](docs/Compiling%20and%20Loading%20Firmwares.md)
when you want the direct console development workflow. Use
[Creating P8Bank Files](docs/Creating%20P8Bank%20Files.md) when you want the normal
distribution workflow.

For fast iteration, run `examples/Firmwares/Compile Loop OS X.command` or
`examples/Firmwares/Compile Loop Windows.bat` from the firmware code folder. The loop
regenerates `.gazl` whenever `.impala` changes; after the patch has been loaded once from
the Permut8 console, the console patch tool reloads the changed `.gazl` automatically.

Use [Firmware Assets Guide](docs/Firmware%20Assets%20Guide.md) for tape text,
firmware sticker graphics, special characters, and about text layout.

## Vibe-Coding

You can build firmwares by prompting an AI coding assistant instead of writing Impala
by hand. See
[`agents/permut8-firmware-writer/vibe-coding.md`](agents/permut8-firmware-writer/vibe-coding.md)
for a starter prompt with the SDK clone URL, a recommended separate project layout, a
minimal project-local `AGENTS.md`, guidance on choosing the console versus `.p8bank`
workflow, and how to ask the assistant to ground its work in the SDK docs, examples, and
validation steps.

## Validation

Use [Validation](docs/Validation.md) for the practical checks before returning or
shipping a firmware:

1. Compile Impala to GAZL.
2. Run the compiled firmware under the host harness to prove it executes and to detect any change
   in its audio output.
3. Package a `.p8bank`.
4. Render it to a WAV file with `RenderPermut8` when a registered Permut8 is installed.
5. Check about text line count and width.
6. Render static IVG sticker graphics with `IVG2PNG` where possible.
7. Load the generated bank in Permut8 when plugin access is available.

## Development Folder

Permut8's development firmware folder is named:

```text
Permut8 Firmware Code
```

Common locations:

```text
macOS:   /Library/Application Support/Sonic Charge/Permut8 Firmware Code/
Windows: %PROGRAMFILES%\Sonic Charge\Permut8 Firmware Code
```

For a linked local development workflow, see
[Compiling and Loading Firmwares](docs/Compiling%20and%20Loading%20Firmwares.md#development-folder-linking).

## Documentation Notes

The files under `GAZL/` and `IVG/` are vendored subsystem snapshots. `GAZL/` is intended to
remain a straight copy of [malstrom72/GAZL](https://github.com/malstrom72/GAZL) and `IVG/` of
[malstrom72/IVG](https://github.com/malstrom72/IVG) where practical. The IVG/ImpD docs are
mirrored into the top-level `docs/` by `tools/sync-ivg-docs.sh`. Prefer the top-level Permut8
docs for firmware authoring, and use the vendored docs when you need exact language, VM, or
renderer behavior.

AI tools have been used to assist with documentation and repetitive edits in this repository.
The original firmware examples, tools, and core subsystem code should be treated as the
authoritative source for behavior.
