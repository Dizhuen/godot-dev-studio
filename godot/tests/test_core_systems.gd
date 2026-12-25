class_name TestCoreSystems
extends RefCounted
## Unit tests for core studio systems: StateMachine, ObjectPool, SaveManager, SettingsManager, EventBus.


static func run_all(t: TestFramework, root: Node) -> void:
	_test_state_machine(t, root)
	_test_object_pool(t, root)
	_test_save_manager(t)
	_test_settings_manager(t)
	_test_event_bus(t)


static func _test_state_machine(t: TestFramework, root: Node) -> void:
	var sm := StateMachine.new()
	var idle := State.new()
	idle.name = "Idle"
	var run_state := State.new()
	run_state.name = "Run"

	sm.add_child(idle)
	sm.add_child(run_state)
	sm.initial_state = idle
	root.add_child(sm)

	t.assert_eq(sm.current_state, idle, "StateMachine enters initial_state on _ready")

	var transitions: Array[StringName] = []
	sm.state_changed.connect(func(_prev: StringName, nxt: StringName) -> void:
		transitions.append(nxt)
	)

	var ok: bool = sm.transition_to(&"Run")
	t.assert_true(ok, "StateMachine transitions to valid state Run")
	t.assert_eq(sm.current_state, run_state, "StateMachine current_state is Run")
	t.assert_eq(transitions.size(), 1, "StateMachine emitted state_changed once")

	var bad: bool = sm.transition_to(&"NonExistent")
	t.assert_true(not bad, "StateMachine rejects unknown state")

	sm.queue_free()


static func _test_object_pool(t: TestFramework, root: Node) -> void:
	var pool := ObjectPool.new()
	root.add_child(pool)
	pool.configure(func() -> Node: return Node2D.new(), 3, 4)

	t.assert_eq(pool.get_available_count(), 3, "ObjectPool pre-warms initial_count instances")
	t.assert_eq(pool.get_active_count(), 0, "ObjectPool starts with 0 active instances")

	var a: Node = pool.acquire()
	var b: Node = pool.acquire()
	var c: Node = pool.acquire()
	var d: Node = pool.acquire()
	var overflow: Node = pool.acquire()

	t.assert_ne(a, null, "ObjectPool acquire #1 succeeds")
	t.assert_ne(d, null, "ObjectPool grows up to max_size (4)")
	t.assert_eq(overflow, null, "ObjectPool respects max_size cap")
	t.assert_eq(pool.get_active_count(), 4, "ObjectPool tracks 4 active instances")

	pool.release(b)
	t.assert_eq(pool.get_active_count(), 3, "ObjectPool decrements active on release")
	t.assert_eq(pool.get_available_count(), 1, "ObjectPool returns node to available")

	pool.release_all()
	t.assert_eq(pool.get_active_count(), 0, "ObjectPool release_all clears active")
	t.assert_eq(pool.get_available_count(), 4, "ObjectPool release_all restores all available")

	pool.queue_free()


static func _test_save_manager(t: TestFramework) -> void:
	var tmp_dir: String = "user://test_saves_%d" % Time.get_ticks_usec()
	SaveManager.set_base_dir(tmp_dir)
	var payload: Dictionary = {"level": 7, "score": 4200, "hero": "Aria"}
	var err: Error = SaveManager.save_data("slot1", payload)
	t.assert_eq(err, OK, "SaveManager.save_data succeeds")
	t.assert_true(SaveManager.has_save("slot1"), "SaveManager.has_save returns true")

	var loaded: Dictionary = SaveManager.load_data("slot1")
	t.assert_eq(int(loaded.get("level", 0)), 7, "SaveManager preserves integer field")
	t.assert_eq(String(loaded.get("hero", "")), "Aria", "SaveManager preserves string field")

	# Test second save creates backup and updates value
	SaveManager.save_data("slot1", {"level": 8})
	var loaded2: Dictionary = SaveManager.load_data("slot1")
	t.assert_eq(int(loaded2.get("level", 0)), 8, "SaveManager overwrites cleanly")

	SaveManager.delete_save("slot1")
	t.assert_true(not SaveManager.has_save("slot1"), "SaveManager.delete_save removes slot")


static func _test_settings_manager(t: TestFramework) -> void:
	var cfg_path: String = "user://test_settings_%d.cfg" % Time.get_ticks_usec()
	SettingsManager.set_settings_path(cfg_path)
	SettingsManager.set_value("gameplay", "difficulty", "hard", true)
	t.assert_eq(SettingsManager.get_value("gameplay", "difficulty"), "hard", "SettingsManager stores value")

	SettingsManager.load_settings()
	t.assert_eq(SettingsManager.get_value("gameplay", "difficulty"), "hard", "SettingsManager persists to disk")
	if FileAccess.file_exists(cfg_path):
		DirAccess.remove_absolute(cfg_path)


static func _test_event_bus(t: TestFramework) -> void:
	var received: Array[String] = []
	var cb: Callable = func(msg: String, _dur: float) -> void:
		received.append(msg)
	EventBus.toast_requested.connect(cb)
	EventBus.toast_requested.emit("hello", 2.0)
	EventBus.toast_requested.disconnect(cb)
	t.assert_eq(received.size(), 1, "EventBus delivers signal payload")
	t.assert_eq(received[0], "hello", "EventBus payload matches")
