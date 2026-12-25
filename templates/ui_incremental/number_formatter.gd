class_name NumberFormatter
extends RefCounted
## Compact big-number formatter for incremental, idle, tycoon, and strategy HUDs.

const SUFFIXES: PackedStringArray = [
	"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"
]


static func format_compact(value: float, decimals: int = 2) -> String:
	var abs_val: float = absf(value)
	var sign_prefix: String = "-" if value < 0.0 else ""
	if abs_val < 1000.0:
		return "%s%d" % [sign_prefix, int(round(abs_val))]

	var tier: int = 0
	var scaled: float = abs_val
	while scaled >= 1000.0 and tier < SUFFIXES.size() - 1:
		scaled /= 1000.0
		tier += 1

	var fmt: String = "%s%." + str(decimals) + "f%s"
	return fmt % [sign_prefix, scaled, SUFFIXES[tier]]
