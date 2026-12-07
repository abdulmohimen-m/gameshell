class_name MobileLineEdit
extends LineEdit
## LineEdit tailored for mobile virtual keyboards and clean focus feedback.

@export var ensure_visible_on_keyboard: bool = true

var _original_scroll_y: int = -1


func _ready() -> void:
	clear_button_enabled = true
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)


func _on_focus_entered() -> void:
	if not ensure_visible_on_keyboard or DisplayServer.get_name() == "headless":
		return
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return
	var kb_h := DisplayServer.virtual_keyboard_get_height()
	if kb_h > 0:
		var scroller := _find_parent_scroll()
		if scroller != null:
			_original_scroll_y = scroller.scroll_vertical
			scroller.ensure_control_visible(self)


func _on_focus_exited() -> void:
	if _original_scroll_y >= 0:
		var scroller := _find_parent_scroll()
		if scroller != null:
			scroller.scroll_vertical = _original_scroll_y
		_original_scroll_y = -1


func _find_parent_scroll() -> ScrollContainer:
	var p := get_parent()
	while p != null:
		if p is ScrollContainer:
			return p as ScrollContainer
		p = p.get_parent()
	return null
