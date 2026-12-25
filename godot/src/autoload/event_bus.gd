extends Node
## Global typed EventBus for decoupled communication across scenes and systems.

signal game_paused(is_paused: bool)
signal scene_change_requested(scene_path: String, transition_duration: float)
signal scene_changed(scene_path: String)
signal audio_sfx_requested(stream: AudioStream, bus: StringName, volume_db: float, pitch_scale: float)
signal audio_music_requested(stream: AudioStream, fade_duration: float)
signal save_requested(slot: String)
signal save_completed(slot: String, success: bool)
signal settings_changed(section: String, key: String, value: Variant)
signal toast_requested(message: String, duration: float)
