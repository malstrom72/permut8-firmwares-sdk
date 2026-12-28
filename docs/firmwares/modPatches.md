# Two Mod Patches For Comparison

`linSubMod` and `BitMaskMod` are small source examples, not finished instruments. They have no bank. They show the
other way to keep the loop workflow: leave the memory to the host.

| | [linSubMod](../../examples/Firmwares/linSubMod_code.impala) | [BitMaskMod](../../examples/Firmwares/BitMaskMod_code.impala) |
|---|---|---|
| Replaces | Operator 1, position 2 (`MUL`) | Operator 2, position 1 (`OR`) |
| Panel label | `SUB` | `BMSK` |
| Operand | One 16-bit number, high and low together | One 16-bit mask |
| Does | Subtracts it from both read positions, so it is a delay of operand / 65536 of a cycle | Takes the masked bits from operator 1's result and the other bits from the clock |
| Entry point | `operate1()` | `operate2()` |
| All other operators | Stock | Stock |

## Who Does What

| | Mod patch | Full patch |
|---|---|---|
| Records the input | Host | Firmware, with `write()` |
| Reads the memory, with interpolation | Host, at `positions[0]` and `positions[1]` | Firmware, with `read()` |
| `WRITE PROTECT`, `REV` and `RESET` | Work without any code `[render T9]` | Work if the firmware writes at `clock` and processes what it reads back |
| Can change the sound itself | No, only where it is read | Yes |

So start with a mod patch when the idea is only about **where in time** to read: delays, repeats, jumps, reversal, wobble.
You need a full patch when the idea changes samples: filters, distortion, synthesis, several taps.

`operate1()` and `operate2()` return 1 when they have handled the positions, and 0 to let the stock operator do it. This is how both
examples replace one position and keep the rest.

## Evidence

`update()`, `operate1()` and `operate2()` in the two sources, and `T9` in [Render Tests](renderTests.md). See also
[Patch Types](../Permut8%20Firmware%20API.md#patch-types).
