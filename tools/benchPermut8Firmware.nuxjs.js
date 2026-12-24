/* Prints the result of tools/benchPermut8Firmware.sh / .cmd.

   Usage:
     NuXJS tools/benchPermut8Firmware.nuxjs.js <firmware-bench.txt> <baseline-bench.txt>

   Both files hold the output of GAZLCmd --bench. The baseline is the host with an empty firmware, so the
   difference is what the firmware itself adds.
*/

function milliseconds(path) {
	var text = read(path);
	var match = /\tcpu_median_ms=([0-9.eE+-]+)/.exec(text) || /\tmedian_ms=([0-9.eE+-]+)/.exec(text);	// Windows has no CPU time in ms
	if (!match) { throw new Error('benchPermut8Firmware: the firmware did not run to the end'); }
	return Number(match[1]);
}

function main() {
	if (arguments.length !== 3) { throw new Error('usage: benchPermut8Firmware.nuxjs.js <firmware-bench.txt> <baseline-bench.txt>'); }
	var total = milliseconds(arguments[1]);
	var baseline = milliseconds(arguments[2]);
	print('Firmware: ' + Math.max(total - baseline, 0).toFixed(2) + ' ms per 100000 samples (test host alone: '
			+ baseline.toFixed(2) + ' ms)');
}

main.apply(null, arguments);
