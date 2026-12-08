class_name GameShellSceneConfig
extends Node
## Drop-in helper node for any gameplay level scene (.tscn).
## Enables Esc/Gamepad pause, stops menu BGM, crossfades into level music, or overrides the active UI preset with zero code.

enum MusicMode {
	USE_MENU_CONFIG_DEFAULT = 0,
	KEEP_CURRENT_MUSIC = 1,
	STOP_MENU_BGM = 2,
	CROSSFADE_CUSTOM_TRACK = 3,
}

@export var enable_pause_in_scene: bool = true
@export var music_mode: MusicMode = MusicMode.USE_MENU_CONFIG_DEFAULT
@export var custom_bgm_stream: AudioStream
@export_range(0.0, 3.0, 0.05) var music_fade_sec: float = 0.5
@export var preset_override_id: StringName = &""


func _ready() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm == null:
		return
	if not preset_override_id.is_empty():
		mm.apply_preset(preset_override_id, false, false)
	if enable_pause_in_scene:
		mm.set_pause_enabled(true)
	match music_mode:
		MusicMode.STOP_MENU_BGM:
			mm.stop_bgm(music_fade_sec)
		MusicMode.CROSSFADE_CUSTOM_TRACK:
			if custom_bgm_stream != null:
				mm.crossfade_bgm(custom_bgm_stream, music_fade_sec)
			else:
				mm.stop_bgm(music_fade_sec)
		MusicMode.USE_MENU_CONFIG_DEFAULT:
			if mm.config != null and mm.config.stop_menu_bgm_on_gameplay:
				mm.stop_bgm(mm.config.menu_bgm_fade_sec)
		MusicMode.KEEP_CURRENT_MUSIC:
			pass


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and enable_pause_in_scene:
		mm.set_pause_enabled(false)
