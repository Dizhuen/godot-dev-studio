extends Control
## Default entry scene for Godot Dev Studio.
## Replace or branch from this scene when starting a new game.

@onready var _status_label: Label = $CenterContainer/Panel/MarginContainer/VBox/StatusLabel
@onready var _metrics_label: Label = $CenterContainer/Panel/MarginContainer/VBox/MetricsLabel

var _elapsed: float = 0.0


func _ready() -> void:
	var ver: Dictionary = Engine.get_version_info()
	var version_str: String = "%d.%d.%d-%s" % [
		int(ver.get("major", 4)),
		int(ver.get("minor", 8)),
		int(ver.get("patch", 0)),
		String(ver.get("status", "stable")),
	]
	_status_label.text = "Godot %s  |  Renderer: %s" % [
		version_str,
		RenderingServer.get_current_rendering_method(),
	]


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= 0.25:
		_elapsed = 0.0
		var fps: float = Performance.get_monitor(Performance.TIME_FPS)
		var mem_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
		var nodes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		_metrics_label.text = "FPS: %.1f  |  Nodes: %d  |  Static RAM: %.1f MB" % [fps, nodes, mem_mb]
