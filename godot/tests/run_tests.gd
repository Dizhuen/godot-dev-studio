extends SceneTree
## Headless unit test runner.
## Run: godot --headless --path godot --script res://tests/run_tests.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var ver: Dictionary = Engine.get_version_info()
	print("Running Godot Dev Studio unit tests on Godot %d.%d-%s..." % [
		int(ver.get("major", 0)),
		int(ver.get("minor", 0)),
		String(ver.get("status", "unknown")),
	])

	var t := TestFramework.new()
	TestCoreSystems.run_all(t, root)

	# Verify main scene loads and instantiates cleanly
	var main_packed: PackedScene = load("res://src/scenes/main.tscn")
	t.assert_ne(main_packed, null, "main.tscn loads as PackedScene")
	if main_packed != null:
		var inst: Node = main_packed.instantiate()
		root.add_child(inst)
		t.assert_ne(inst, null, "main.tscn instantiates cleanly")
		inst.queue_free()

	for f in t.failures:
		printerr(f)

	print("Unit tests finished: %d passed, %d failed." % [t.passed, t.failed])
	quit(0 if t.failed == 0 else 1)
