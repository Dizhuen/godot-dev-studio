extends SceneTree
## Frame-time & telemetry benchmark runner (works under Xvfb + Mesa llvmpipe or GPU).
## Run: xvfb-run -a godot --path godot --script res://tests/run_benchmark.gd

const WARMUP_FRAMES: int = 15
const MEASURE_FRAMES: int = 60

var _frame_idx: int = 0
var _frame_times_ms: Array[float] = []
var _last_usec: int = 0
var _scene: Node


func _initialize() -> void:
	var packed: PackedScene = load("res://src/scenes/main.tscn")
	if packed == null:
		printerr("Benchmark FAILED: unable to load res://src/scenes/main.tscn")
		quit(1)
		return
	_scene = packed.instantiate()
	root.add_child(_scene)
	_last_usec = Time.get_ticks_usec()


func _process(_delta: float) -> bool:
	var now: int = Time.get_ticks_usec()
	var dt_ms: float = float(now - _last_usec) / 1000.0
	_last_usec = now
	_frame_idx += 1

	if _frame_idx > WARMUP_FRAMES:
		_frame_times_ms.append(dt_ms)

	if _frame_times_ms.size() >= MEASURE_FRAMES:
		_report_and_quit()
		return true
	return false


func _report_and_quit() -> void:
	var sorted: Array[float] = _frame_times_ms.duplicate()
	sorted.sort()
	var total: float = 0.0
	for v in sorted:
		total += v
	var avg_ms: float = total / float(sorted.size())
	var p95_idx: int = clampi(int(ceil(float(sorted.size()) * 0.95)) - 1, 0, sorted.size() - 1)
	var p95_ms: float = sorted[p95_idx]
	var max_ms: float = sorted[sorted.size() - 1]
	var fps: float = 1000.0 / maxf(avg_ms, 0.001)
	var nodes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var mem_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)

	var result: Dictionary = {
		"frames": sorted.size(),
		"avg_ms": snappedf(avg_ms, 0.01),
		"p95_ms": snappedf(p95_ms, 0.01),
		"max_ms": snappedf(max_ms, 0.01),
		"fps": snappedf(fps, 0.1),
		"nodes": nodes,
		"static_mem_mb": snappedf(mem_mb, 0.01),
		"renderer": RenderingServer.get_current_rendering_method(),
	}
	print("BENCHMARK_JSON: %s" % JSON.stringify(result))
	quit(0)
