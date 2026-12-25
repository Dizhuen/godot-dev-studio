extends Node
## SceneManager autoload handling smooth fade transitions and scene switching.

var current_scene_path: String = ""
var is_transitioning: bool = false

var _canvas_layer: CanvasLayer
var _fade_rect: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_overlay()
	var current: Node = get_tree().current_scene
	if current != null:
		current_scene_path = current.scene_file_path
	if EventBus.has_signal("scene_change_requested"):
		EventBus.scene_change_requested.connect(change_scene)


func _setup_overlay() -> void:
	_canvas_layer = CanvasLayer.new()
	_canvas_layer.name = "TransitionLayer"
	_canvas_layer.layer = 128
	add_child(_canvas_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeRect"
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas_layer.add_child(_fade_rect)


func change_scene(scene_path: String, transition_duration: float = 0.25) -> Error:
	if is_transitioning:
		return ERR_BUSY
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: scene does not exist: %s" % scene_path)
		return ERR_FILE_NOT_FOUND

	is_transitioning = true
	if transition_duration > 0.0 and is_inside_tree():
		var tween_out: Tween = create_tween()
		tween_out.tween_property(_fade_rect, "color:a", 1.0, transition_duration * 0.5)
		await tween_out.finished

	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err == OK:
		current_scene_path = scene_path
		EventBus.scene_changed.emit(scene_path)

	if transition_duration > 0.0 and is_inside_tree():
		var tween_in: Tween = create_tween()
		tween_in.tween_property(_fade_rect, "color:a", 0.0, transition_duration * 0.5)
		await tween_in.finished

	is_transitioning = false
	return err


func reload_current_scene(transition_duration: float = 0.2) -> Error:
	if current_scene_path.is_empty():
		var current: Node = get_tree().current_scene
		if current != null:
			current_scene_path = current.scene_file_path
	return await change_scene(current_scene_path, transition_duration)
