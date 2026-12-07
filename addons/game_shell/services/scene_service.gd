class_name SceneService
extends Node
## Orchestrates scene transitions, threaded loading, and loading progress reporting.

signal scene_transition_started(target_scene: String, transition_id: StringName)
signal loading_progress_updated(progress: float)
signal scene_transition_completed(target_scene: String)

var _is_transitioning: bool = false
var _transition_overlay: CanvasLayer
var _loading_screen: CanvasLayer
var _min_loading_time_sec: float = 0.65
var _scene_history: Array[String] = []


func configure_overlays(transition_overlay: CanvasLayer, loading_screen: CanvasLayer, min_load_sec: float = 0.65) -> void:
	_transition_overlay = transition_overlay
	_loading_screen = loading_screen
	_min_loading_time_sec = min_load_sec


func is_transitioning() -> bool:
	return _is_transitioning


func get_previous_scene() -> String:
	if _scene_history.size() < 2:
		return ""
	return _scene_history[_scene_history.size() - 2]


func change_scene(target_path: String, transition_id: StringName = &"fade", show_loading_screen: bool = true, reduce_motion: bool = false) -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(target_path):
		push_error("SceneService: Target scene does not exist: %s" % target_path)
		return

	_is_transitioning = true
	scene_transition_started.emit(target_path, transition_id)

	var current := get_tree().current_scene
	if current != null and not current.scene_file_path.is_empty():
		if _scene_history.is_empty() or _scene_history.back() != current.scene_file_path:
			_scene_history.append(current.scene_file_path)

	var effective_transition := &"fade" if reduce_motion else transition_id
	if _transition_overlay != null and _transition_overlay.has_method("transition_in"):
		await _transition_overlay.transition_in(effective_transition, 0.28 if reduce_motion else 0.42)

	if show_loading_screen and _loading_screen != null and _loading_screen.has_method("show_loading"):
		_loading_screen.show_loading()
		if _transition_overlay != null and _transition_overlay.has_method("transition_out"):
			await _transition_overlay.transition_out(effective_transition, 0.22)

	var packed: PackedScene = await _load_scene_async(target_path, show_loading_screen and not reduce_motion)

	if show_loading_screen and _loading_screen != null and _loading_screen.has_method("hide_loading"):
		if _transition_overlay != null and _transition_overlay.has_method("transition_in"):
			await _transition_overlay.transition_in(effective_transition, 0.22)
		_loading_screen.hide_loading()

	if packed != null:
		get_tree().paused = false
		get_tree().change_scene_to_packed(packed)
		await get_tree().process_frame
		_scene_history.append(target_path)

	if _transition_overlay != null and _transition_overlay.has_method("transition_out"):
		await _transition_overlay.transition_out(effective_transition, 0.28 if reduce_motion else 0.42)

	_is_transitioning = false
	scene_transition_completed.emit(target_path)


func _load_scene_async(target_path: String, enforce_min_time: bool) -> PackedScene:
	var start_ms := Time.get_ticks_msec()
	if DisplayServer.get_name() == "headless":
		loading_progress_updated.emit(1.0)
		return ResourceLoader.load(target_path) as PackedScene

	if not OS.has_feature("threads"):
		var min_web_ms := int(_min_loading_time_sec * 1000.0) if enforce_min_time else 0
		while min_web_ms > 0:
			var elapsed_web := Time.get_ticks_msec() - start_ms
			var ratio := clampf(float(elapsed_web) / float(min_web_ms), 0.0, 1.0)
			_update_loading_ui(ratio)
			if elapsed_web >= min_web_ms:
				break
			await get_tree().process_frame
		_update_loading_ui(1.0)
		return ResourceLoader.load(target_path) as PackedScene

	var req_err := ResourceLoader.load_threaded_request(target_path)
	if req_err != OK:
		loading_progress_updated.emit(1.0)
		return ResourceLoader.load(target_path) as PackedScene

	var progress_arr: Array = []
	var smooth_progress: float = 0.0
	var min_ms := int(_min_loading_time_sec * 1000.0) if enforce_min_time else 0

	while true:
		var status := ResourceLoader.load_threaded_get_status(target_path, progress_arr)
		var raw_prog := float(progress_arr[0]) if not progress_arr.is_empty() else 0.0
		var elapsed := Time.get_ticks_msec() - start_ms
		var time_ratio := 1.0 if min_ms <= 0 else clampf(float(elapsed) / float(min_ms), 0.0, 1.0)

		if status == ResourceLoader.THREAD_LOAD_LOADED:
			smooth_progress = minf(1.0, time_ratio)
			_update_loading_ui(smooth_progress)
			if elapsed >= min_ms:
				_update_loading_ui(1.0)
				return ResourceLoader.load_threaded_get(target_path) as PackedScene
		elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			smooth_progress = minf(raw_prog, time_ratio if min_ms > 0 else raw_prog)
			_update_loading_ui(smooth_progress)
		else:
			push_error("SceneService: Threaded load failed for %s (status=%d)" % [target_path, status])
			return null

		await get_tree().process_frame
	return null


func _update_loading_ui(progress: float) -> void:
	loading_progress_updated.emit(progress)
	if _loading_screen != null and _loading_screen.has_method("set_progress"):
		_loading_screen.set_progress(progress)
