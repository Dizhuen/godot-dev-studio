extends Node
## Persistent user settings backed by ConfigFile (user://settings.cfg).

const SETTINGS_PATH: String = "user://settings.cfg"

var _config := ConfigFile.new()
var _path: String = SETTINGS_PATH


func _ready() -> void:
	load_settings()


func set_settings_path(path: String) -> void:
	_path = path


func load_settings() -> Error:
	var err: Error = _config.load(_path)
	if err != OK:
		_apply_defaults()
		return err
	return OK


func save_settings() -> Error:
	return _config.save(_path)


func get_value(section: String, key: String, default_value: Variant = null) -> Variant:
	return _config.get_value(section, key, default_value)


func set_value(section: String, key: String, value: Variant, auto_save: bool = true) -> void:
	_config.set_value(section, key, value)
	EventBus.settings_changed.emit(section, key, value)
	if auto_save:
		save_settings()


func _apply_defaults() -> void:
	_config.set_value("audio", "master_volume", 1.0)
	_config.set_value("audio", "music_volume", 0.8)
	_config.set_value("audio", "sfx_volume", 1.0)
	_config.set_value("audio", "ui_volume", 1.0)
	_config.set_value("video", "vsync", true)
	_config.set_value("video", "fullscreen", false)
	_config.set_value("gameplay", "locale", "en")
