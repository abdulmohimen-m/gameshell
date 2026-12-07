class_name SafeAreaContainer
extends MarginContainer
## Applies DisplayServer.get_display_safe_area() notch/cutout insets plus configurable base padding.

@export var base_margin_horizontal: int = 32:
	set(v):
		base_margin_horizontal = v
		_apply_insets()

@export var base_margin_vertical: int = 24:
	set(v):
		base_margin_vertical = v
		_apply_insets()


func _ready() -> void:
	_apply_insets()
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.responsive_input_service != null:
		mm.responsive_input_service.safe_area_changed.connect(_on_safe_area_changed)
		mm.responsive_input_service.orientation_changed.connect(_on_orientation_changed)


func _on_safe_area_changed(_insets: Rect2i) -> void:
	_apply_insets()


func _on_orientation_changed(_is_portrait: bool) -> void:
	_apply_insets()


func _apply_insets() -> void:
	if not is_inside_tree():
		return
	var insets := Rect2i()
	var portrait := false
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.responsive_input_service != null:
		insets = mm.responsive_input_service.get_safe_area_insets()
		portrait = mm.responsive_input_service.is_portrait()
	var base_h := mini(base_margin_horizontal, 20) if portrait else base_margin_horizontal
	var base_v := mini(base_margin_vertical, 20) if portrait else base_margin_vertical
	add_theme_constant_override("margin_left", base_h + insets.position.x)
	add_theme_constant_override("margin_top", base_v + insets.position.y)
	add_theme_constant_override("margin_right", base_h + insets.size.x)
	add_theme_constant_override("margin_bottom", base_v + insets.size.y)
