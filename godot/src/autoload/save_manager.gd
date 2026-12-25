extends Node
## Versioned JSON SaveManager with atomic temp-file writes and backup recovery.

const SAVE_DIR: String = "user://saves"
const SCHEMA_VERSION: int = 1

var _base_dir: String = SAVE_DIR


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(_base_dir)


func set_base_dir(path: String) -> void:
	_base_dir = path
	DirAccess.make_dir_recursive_absolute(_base_dir)


func get_slot_path(slot: String) -> String:
	var safe_slot: String = slot.strip_edges().replace("/", "_").replace("\\", "_")
	if safe_slot.is_empty():
		safe_slot = "default"
	return "%s/%s.json" % [_base_dir, safe_slot]


func save_data(slot: String, payload: Dictionary) -> Error:
	DirAccess.make_dir_recursive_absolute(_base_dir)
	var target_path: String = get_slot_path(slot)
	var tmp_path: String = target_path + ".tmp"
	var bak_path: String = target_path + ".bak"

	var envelope: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"data": payload,
	}
	var json_text: String = JSON.stringify(envelope, "\t")

	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		var err: Error = FileAccess.get_open_error()
		EventBus.save_completed.emit(slot, false)
		return err
	file.store_string(json_text)
	file.flush()
	file.close()

	if FileAccess.file_exists(target_path):
		DirAccess.copy_absolute(target_path, bak_path)

	var rename_err: Error = DirAccess.rename_absolute(tmp_path, target_path)
	EventBus.save_completed.emit(slot, rename_err == OK)
	return rename_err


func load_data(slot: String, default_payload: Dictionary = {}) -> Dictionary:
	var target_path: String = get_slot_path(slot)
	var parsed: Dictionary = _read_json_file(target_path)
	if not parsed.is_empty():
		return _migrate_if_needed(parsed)

	var bak_path: String = target_path + ".bak"
	parsed = _read_json_file(bak_path)
	if not parsed.is_empty():
		return _migrate_if_needed(parsed)

	return default_payload.duplicate(true)


func has_save(slot: String) -> bool:
	return FileAccess.file_exists(get_slot_path(slot))


func delete_save(slot: String) -> void:
	var target_path: String = get_slot_path(slot)
	for p in [target_path, target_path + ".bak", target_path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _read_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		return {}
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data as Dictionary


func _migrate_if_needed(envelope: Dictionary) -> Dictionary:
	var data: Variant = envelope.get("data", {})
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return (data as Dictionary).duplicate(true)
