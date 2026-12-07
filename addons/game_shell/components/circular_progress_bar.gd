@tool
class_name CircularProgressBar
extends Control
## Custom shader-backed radial progress bar synchronized with active MenuPreset colors.

const SHADER_PATH := "res://addons/game_shell/components/circular_progress.gdshader"

@export var min_value: float = 0.0:
	set(v):
		min_value = v
		_update_visuals()

@export var max_value: float = 100.0:
	set(v):
		max_value = maxf(v, min_value + 0.001)
		_update_visuals()

@export var value: float = 65.0:
	set(v):
		value = clampf(v, min_value, max_value)
		_update_visuals()

@export_range(0.04, 0.45, 0.01) var ring_thickness: float = 0.16:
	set(v):
		ring_thickness = v
		_update_visuals()

@export_range(-180.0, 180.0, 1.0) var start_angle_degrees: float = -90.0:
	set(v):
		start_angle_degrees = v
		_update_visuals()

@export var clockwise: bool = true:
	set(v):
		clockwise = v
		_update_visuals()

@export var rounded_caps: bool = true:
	set(v):
		rounded_caps = v
		_update_visuals()

@export var show_percentage: bool = true:
	set(v):
		show_percentage = v
		_update_visuals()

@export var custom_label_text: String = "":
	set(v):
		custom_label_text = v
		_update_visuals()

@export var sync_with_preset: bool = true:
	set(v):
		sync_with_preset = v
		_apply_preset_colors()

@export var fill_color: Color = Color("#4F8EF7"):
	set(v):
		fill_color = v
		_update_visuals()

@export var track_color: Color = Color(0.16, 0.2, 0.28, 0.75):
	set(v):
		track_color = v
		_update_visuals()

@export var under_texture: Texture2D:
	set(v):
		under_texture = v
		_update_visuals()

@export var progress_texture: Texture2D:
	set(v):
		progress_texture = v
		_update_visuals()

var _ring_rect: ColorRect
var _tex_ring: TextureProgressBar
var _label: Label
var _shader_mat: ShaderMaterial


func _ready() -> void:
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(96, 96)
	if size_flags_horizontal == Control.SIZE_FILL:
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if size_flags_vertical == Control.SIZE_FILL:
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ensure_nodes()
	_update_visuals()
	if not Engine.is_editor_hint():
		var mm := get_node_or_null("/root/GameShell")
		if mm != null and mm.has_signal("preset_changed"):
			if not mm.preset_changed.is_connected(_on_preset_changed):
				mm.preset_changed.connect(_on_preset_changed)
			_apply_preset_colors()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _label != null:
		_update_label_font_size()


func get_ratio() -> float:
	var span := max_value - min_value
	if span <= 0.0:
		return 0.0
	return clampf((value - min_value) / span, 0.0, 1.0)


func _ensure_nodes() -> void:
	if _ring_rect == null:
		_ring_rect = get_node_or_null("RingRect") as ColorRect
	if _ring_rect == null:
		_ring_rect = ColorRect.new()
		_ring_rect.name = "RingRect"
		_ring_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_ring_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_ring_rect)

	if _shader_mat == null:
		var sh := ResourceLoader.load(SHADER_PATH) as Shader
		if sh != null:
			_shader_mat = ShaderMaterial.new()
			_shader_mat.shader = sh
			_ring_rect.material = _shader_mat

	if _tex_ring == null:
		_tex_ring = get_node_or_null("TexRing") as TextureProgressBar
	if _tex_ring == null:
		_tex_ring = TextureProgressBar.new()
		_tex_ring.name = "TexRing"
		_tex_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_tex_ring.fill_mode = TextureProgressBar.FILL_CLOCKWISE
		_tex_ring.nine_patch_stretch = true
		_tex_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tex_ring.visible = false
		add_child(_tex_ring)

	if _label == null:
		_label = get_node_or_null("CenterLabel") as Label
	if _label == null:
		_label = Label.new()
		_label.name = "CenterLabel"
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_label)


func _update_visuals() -> void:
	if not is_inside_tree():
		return
	_ensure_nodes()
	var ratio := get_ratio()
	var use_tex := under_texture != null and progress_texture != null
	if _tex_ring != null:
		_tex_ring.visible = use_tex
		if use_tex:
			_tex_ring.texture_under = under_texture
			_tex_ring.texture_progress = progress_texture
			_tex_ring.min_value = min_value
			_tex_ring.max_value = max_value
			_tex_ring.value = value
			_tex_ring.fill_mode = TextureProgressBar.FILL_CLOCKWISE if clockwise else TextureProgressBar.FILL_COUNTER_CLOCKWISE
			_tex_ring.radial_initial_angle = wrapf(start_angle_degrees + 90.0, 0.0, 360.0)
			var is_light := fill_color.get_luminance() > 0.35 and track_color.get_luminance() > 0.6
			_tex_ring.tint_progress = fill_color.lightened(0.08) if is_light else (fill_color.lightened(0.32) if sync_with_preset else fill_color.lightened(0.16))
	if _ring_rect != null:
		_ring_rect.visible = not use_tex
	if _shader_mat != null and not use_tex:
		_shader_mat.set_shader_parameter("progress", ratio)
		_shader_mat.set_shader_parameter("thickness", ring_thickness)
		_shader_mat.set_shader_parameter("start_angle_rad", deg_to_rad(start_angle_degrees))
		_shader_mat.set_shader_parameter("clockwise", clockwise)
		_shader_mat.set_shader_parameter("rounded_caps", rounded_caps)
		_shader_mat.set_shader_parameter("fill_color", fill_color)
		_shader_mat.set_shader_parameter("track_color", track_color)
	if _label != null:
		_label.visible = show_percentage or not custom_label_text.is_empty()
		_label.text = custom_label_text if not custom_label_text.is_empty() else ("%d%%" % roundi(ratio * 100.0))
		_update_label_font_size()


func _update_label_font_size() -> void:
	if _label == null:
		return
	var dim := minf(size.x if size.x > 0.0 else custom_minimum_size.x, size.y if size.y > 0.0 else custom_minimum_size.y)
	_label.add_theme_font_size_override("font_size", clampi(roundi(dim * 0.24), 15, 32))


func _on_preset_changed(preset: MenuPreset) -> void:
	if preset == null:
		return
	under_texture = preset.circular_under_texture
	progress_texture = preset.circular_progress_texture
	if sync_with_preset:
		fill_color = preset.primary_color
	if preset.surface_color.get_luminance() > 0.5:
		track_color = Color(preset.surface_color.darkened(0.10), 0.95)
	else:
		track_color = Color(preset.surface_color.r, preset.surface_color.g, preset.surface_color.b, 0.72)
	if _label != null:
		_label.add_theme_color_override("font_color", preset.text_color)
		if under_texture != null and preset.surface_color.get_luminance() <= 0.5:
			_label.add_theme_color_override("font_outline_color", Color("#152542"))
			_label.add_theme_constant_override("outline_size", 3)
		else:
			_label.remove_theme_color_override("font_outline_color")
			_label.remove_theme_constant_override("outline_size")


func _apply_preset_colors() -> void:
	if Engine.is_editor_hint() or not is_inside_tree():
		return
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.has_method("get_active_preset"):
		var preset: MenuPreset = mm.get_active_preset()
		if preset != null:
			_on_preset_changed(preset)
