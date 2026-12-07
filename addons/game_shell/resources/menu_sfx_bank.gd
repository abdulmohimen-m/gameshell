class_name MenuSfxBank
extends Resource
## Audio bank holding UI interaction sound effects for a MenuPreset.

@export var hover: AudioStream
@export var click: AudioStream
@export var back: AudioStream
@export var toggle_on: AudioStream
@export var toggle_off: AudioStream
@export var slider_tick: AudioStream
@export var tab_switch: AudioStream
@export var pause_open: AudioStream
@export var pause_close: AudioStream
@export var error: AudioStream

@export_group("Playback Tuning")
@export_range(0.5, 1.5, 0.01) var pitch_min: float = 0.96
@export_range(0.5, 1.5, 0.01) var pitch_max: float = 1.04
@export_range(10, 250, 5) var slider_cooldown_ms: int = 45


func get_stream(event_id: StringName) -> AudioStream:
	match event_id:
		&"hover":
			return hover
		&"click":
			return click
		&"back":
			return back
		&"toggle_on":
			return toggle_on
		&"toggle_off":
			return toggle_off
		&"slider_tick":
			return slider_tick
		&"tab_switch":
			return tab_switch
		&"pause_open":
			return pause_open
		&"pause_close":
			return pause_close
		&"error":
			return error
		_:
			return click
