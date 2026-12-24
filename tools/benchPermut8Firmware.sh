#!/usr/bin/env bash
#
# Time one compiled Permut8 firmware in the SDK's test host, to compare two versions of its code.
#
# The host is the one in runPermut8Firmware.sh. It is timed with the firmware and with an empty one, and the
# difference is printed. Compare numbers from the same computer only. They are NOT the CPU load in Permut8;
# see "Measure the real load" in docs/Permut8 Firmware API.md.
#
# Usage: bash tools/benchPermut8Firmware.sh <firmware.gazl> [--set <knob>=<value>]...
#   for example --set Operator1=MUL --set Operand1High=0x40
set -e -o pipefail -u
tools="$(cd "$(dirname "$0")" && pwd)"

if [ $# -lt 1 ] || [ ! -f "$1" ]; then
	echo "usage: bash tools/benchPermut8Firmware.sh <firmware.gazl> [--set <knob>=<value>]..." >&2
	exit 1
fi
fw="$1"

NUXJS="$tools/bin/NuXJS"
[ -x "$NUXJS" ] || NUXJS="$tools/bin/NuXJS.exe"
CMD=${GAZLCMD:-$tools/bin/GAZLCmd}
[ -x "$CMD" ] || CMD="$tools/bin/GAZLCmd.exe"

work="$(mktemp -d "${TMPDIR:-/tmp}/permut8-bench.XXXXXX")"
trap 'rm -rf "$work"' EXIT

# Auto-flags: a firmware that ships its own libm, or a global colliding with a built-in native name.
extra=""
grep -qE '^\s*(sqrt|log|atan2):\s+FUNC' "$fw" && extra="--no-libm"
for n in input print printInt printFloat printLF exit; do
	grep -qE "^$n:" "$fw" && extra="$extra --no-native=$n"
done

run() {														# errors go to stdout or stderr, so show both, but only on failure
	"$@" > "$work/log.txt" 2>&1 || { cat "$work/log.txt" >&2; exit 1; }
}
run "$NUXJS" "$tools/permut8Host.nuxjs.js" --out "$work/firmware.gazl" "$@"
run "$NUXJS" "$tools/permut8Host.nuxjs.js" --out "$work/baseline.gazl" "$@" --baseline
forward=--forward=yield:yield_,read:read_,write:write_,trace:trace_
"$CMD" "$work/firmware.gazl" hostMain $forward $extra --bench=25 > "$work/firmware.txt" 2> "$work/errors.txt" \
	|| { cat "$work/errors.txt" >&2; exit 1; }
"$CMD" "$work/baseline.gazl" hostMain $forward --bench=25 > "$work/baseline.txt" 2> /dev/null
"$NUXJS" "$tools/benchPermut8Firmware.nuxjs.js" "$work/firmware.txt" "$work/baseline.txt"
