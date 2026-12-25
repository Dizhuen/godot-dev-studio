class_name TestFramework
extends RefCounted
## Lightweight zero-dependency GDScript unit test assertion helper.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []


func assert_true(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL [assert_true]: %s" % message)


func assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL [assert_eq]: %s (expected=%s, actual=%s)" % [message, str(expected), str(actual)])


func assert_ne(actual: Variant, unexpected: Variant, message: String) -> void:
	if actual != unexpected:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL [assert_ne]: %s (unexpected=%s)" % [message, str(unexpected)])


func assert_approx(actual: float, expected: float, epsilon: float, message: String) -> void:
	if absf(actual - expected) <= epsilon:
		passed += 1
	else:
		failed += 1
		failures.append(
			"FAIL [assert_approx]: %s (expected=%.4f +/- %.4f, actual=%.4f)"
			% [message, expected, epsilon, actual]
		)
