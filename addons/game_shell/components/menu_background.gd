@tool
class_name MenuBackground
extends Control
## Layered backdrop renderer combining solid surface tint, texture, optional video/frames, and shader overlay.

var _base_rect: ColorRect
var _texture_rect: TextureRect
var _video_clip: Control
var _video_player: VideoStreamPlayer
var _animated_frames: AnimatedSprite2D
var _shader_rect: ColorRect
var _current_preset: MenuPreset


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_layers()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not Engine.is_editor_hint():
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			if mm.has_signal("preset_changed") and not mm.preset_changed.is_connected(apply_preset):
				mm.preset_changed.connect(apply_preset)
			if mm.get("settings_service") != null and not mm.settings_service.settings_changed.is_connected(_on_settings_changed):
				mm.settings_service.settings_changed.connect(_on_settings_changed)
			if mm.has_method("get_active_preset"):
				var active: MenuPreset = mm.get_active_preset()
				if active != null:
					apply_preset(active)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_video_cover()
		_layout_animated_frames()


func _on_settings_changed(section: String, key: String, _val: Variant) -> void:
	if section == "general" and key == "reduce_motion" and _current_preset != null:
		apply_preset(_current_preset)


func _is_reduce_motion() -> bool:
	if Engine.is_editor_hint():
		return false
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.get("settings_service") != null:
		return bool(mm.settings_service.get_value("general", "reduce_motion", false))
	return false


func apply_preset(preset: MenuPreset) -> void:
	if preset == null:
		return
	_current_preset = preset
	_ensure_layers()
	_base_rect.color = preset.surface_color

	_texture_rect.texture = preset.background_texture
	_texture_rect.visible = preset.background_texture != null

	var allow_motion := not _is_reduce_motion()
	if allow_motion and preset.background_video != null and DisplayServer.get_name() != "headless":
		if _video_player.stream != preset.background_video:
			_video_player.stream = preset.background_video
		if _video_clip != null:
			_video_clip.visible = true
		_video_player.visible = true
		if not _video_player.is_playing():
			_video_player.play()
		_layout_video_cover()
	else:
		_video_player.stop()
		_video_player.visible = false
		if _video_clip != null:
			_video_clip.visible = false

	if allow_motion and preset.background_frames != null:
		_animated_frames.sprite_frames = preset.background_frames
		_animated_frames.visible = true
		_layout_animated_frames()
		if _animated_frames.sprite_frames.has_animation("default"):
			_animated_frames.play("default")
	else:
		_animated_frames.stop()
		_animated_frames.visible = false

	_shader_rect.material = preset.background_shader
	_shader_rect.visible = preset.background_shader != null


func _layout_video_cover() -> void:
	if _video_player == null:
		return
	var eff_size := size
	if eff_size.x <= 0.0 or eff_size.y <= 0.0:
		var vp := get_viewport_rect().size if is_inside_tree() else Vector2(1920, 1080)
		eff_size = vp if (vp.x > 0.0 and vp.y > 0.0) else Vector2(1920, 1080)
	var vid_tex := _video_player.get_video_texture()
	var vsz := vid_tex.get_size() if vid_tex != null else Vector2(1280, 720)
	if vsz.x <= 0.0 or vsz.y <= 0.0:
		vsz = Vector2(1280, 720)
	var cover := maxf(eff_size.x / vsz.x, eff_size.y / vsz.y)
	var draw_sz := vsz * cover
	_video_player.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_video_player.size = draw_sz
	_video_player.position = (eff_size - draw_sz) * 0.5


func _layout_animated_frames() -> void:
	if _animated_frames == null or _animated_frames.sprite_frames == null:
		return
	var eff_size := size
	if eff_size.x <= 0.0 or eff_size.y <= 0.0:
		var vp := get_viewport_rect().size if is_inside_tree() else Vector2(1920, 1080)
		eff_size = vp if (vp.x > 0.0 and vp.y > 0.0) else Vector2(1920, 1080)
	_animated_frames.centered = true
	_animated_frames.position = eff_size * 0.5
	var anim_name := &"default"
	if not _animated_frames.sprite_frames.has_animation(anim_name):
		var names := _animated_frames.sprite_frames.get_animation_names()
		if names.is_empty():
			return
		anim_name = StringName(names[0])
	if _animated_frames.sprite_frames.get_frame_count(anim_name) <= 0:
		return
	var tex := _animated_frames.sprite_frames.get_frame_texture(anim_name, 0)
	if tex == null:
		return
	var tsz := tex.get_size()
	if tsz.x > 0.0 and tsz.y > 0.0:
		var cover := maxf(eff_size.x / tsz.x, eff_size.y / tsz.y)
		_animated_frames.scale = Vector2(cover, cover)


func _ensure_layers() -> void:
	if _base_rect == null:
		_base_rect = get_node_or_null("BaseColor") as ColorRect
	if _base_rect == null:
		_base_rect = ColorRect.new()
		_base_rect.name = "BaseColor"
		_base_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_base_rect.color = Color("#182030")
		add_child(_base_rect)
		_base_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if _texture_rect == null:
		_texture_rect = get_node_or_null("BackdropTexture") as TextureRect
	if _texture_rect == null:
		_texture_rect = TextureRect.new()
		_texture_rect.name = "BackdropTexture"
		_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_texture_rect)
		_texture_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if _video_clip == null:
		_video_clip = get_node_or_null("BackdropVideoClip") as Control
	if _video_clip == null:
		_video_clip = Control.new()
		_video_clip.name = "BackdropVideoClip"
		_video_clip.clip_contents = true
		_video_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_video_clip.visible = false
		add_child(_video_clip)
		_video_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if _video_player == null:
		_video_player = _video_clip.get_node_or_null("BackdropVideo") as VideoStreamPlayer
		if _video_player == null:
			_video_player = get_node_or_null("BackdropVideo") as VideoStreamPlayer
			if _video_player != null and _video_player.get_parent() != _video_clip:
				_video_player.reparent(_video_clip)
	if _video_player == null:
		_video_player = VideoStreamPlayer.new()
		_video_player.name = "BackdropVideo"
		_video_player.expand = true
		_video_player.loop = true
		_video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_video_player.visible = false
		_video_clip.add_child(_video_player)
	_layout_video_cover()

	if _animated_frames == null:
		_animated_frames = get_node_or_null("BackdropFrames") as AnimatedSprite2D
	if _animated_frames == null:
		_animated_frames = AnimatedSprite2D.new()
		_animated_frames.name = "BackdropFrames"
		_animated_frames.visible = false
		add_child(_animated_frames)

	if _shader_rect == null:
		_shader_rect = get_node_or_null("ShaderOverlay") as ColorRect
	if _shader_rect == null:
		_shader_rect = ColorRect.new()
		_shader_rect.name = "ShaderOverlay"
		_shader_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shader_rect.color = Color(1, 1, 1, 1)
		add_child(_shader_rect)
		_shader_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
