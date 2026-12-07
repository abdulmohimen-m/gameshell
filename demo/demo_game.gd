extends Node2D
## Playable sandbox arena demonstrating desktop + mobile TouchControlsHUD, preset syncing, pause, and SaveService state round-tripping.

const TOUCH_HUD_SCENE := preload("res://addons/game_shell/components/touch_controls_hud.tscn")

var player_pos: Vector2 = Vector2(960, 540)
var aim_dir: Vector2 = Vector2.RIGHT
var health: float = 84.0
var stamina: float = 100.0
var score: int = 0
var _orbs: Array[Vector2] = []
var _dash_timer: float = 0.0
var _dash_cooldown: float = 0.0
var _palette_primary: Color = Color("#4F8EF7")
var _palette_accent: Color = Color("#66BB6A")
var _palette_surface: Color = Color("#182030")
var _palette_text: Color = Color("#F5F7FA")
var _active_preset_id: StringName = &"storybook"

var _hud_layer: CanvasLayer
var _hud_root: Control
var _health_bar: ProgressBar
var _stamina_bar: CircularProgressBar
var _score_label: Label
var _sim_mobile_toggle: CheckButton
var _preset_dropdown: OptionButton
var _orient_btn: Button
var _pause_btn: Button
var _hint_panel: PanelContainer
var _hint_margin: MarginContainer
var _hint_lbl: Label
var _touch_hud: TouchControlsHUD
var _mobile_move_vec: Vector2 = Vector2.ZERO
var _mobile_aim_vec: Vector2 = Vector2.ZERO


func _ready() -> void:
	_spawn_initial_orbs()
	_build_hud()
	_touch_hud = TOUCH_HUD_SCENE.instantiate() as TouchControlsHUD
	_touch_hud.show_pause_button = false
	add_child(_touch_hud)
	_touch_hud.move_vector_changed.connect(func(v: Vector2) -> void: _mobile_move_vec = v)
	_touch_hud.aim_vector_changed.connect(func(v: Vector2) -> void:
		_mobile_aim_vec = v
		if v.length() > 0.15:
			aim_dir = v.normalized()
	)
	_touch_hud.primary_action_pressed.connect(_try_dash)

	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.register_managed_root(_hud_root)
		mm.set_pause_enabled(true)
		mm.register_game_state_handlers(_collect_save_data, _apply_save_data)
		mm.preset_changed.connect(_on_preset_changed)
		mm.locale_changed.connect(func(_l: String, _rtl: bool) -> void: _refresh_hud())
		mm.orientation_changed.connect(_on_orientation_changed)
		if mm.settings_service != null:
			mm.settings_service.settings_changed.connect(_on_settings_changed)
		var active: MenuPreset = mm.get_active_preset()
		if active != null:
			_on_preset_changed(active)
		_on_orientation_changed(mm.is_portrait())
	else:
		_reclamp_arena_entities()
	_refresh_hud()


func _exit_tree() -> void:
	var mm := get_node_or_null("/root/GameShell")
	if mm != null:
		mm.unregister_game_state_handlers()
		mm.set_pause_enabled(false)
		if is_instance_valid(_hud_root):
			mm.unregister_managed_root(_hud_root)


func _process(delta: float) -> void:
	var move_vec := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if _mobile_move_vec.length() > move_vec.length():
		move_vec = _mobile_move_vec

	if move_vec.length() > 0.1 and _mobile_aim_vec.length() <= 0.15:
		aim_dir = move_vec.normalized()

	if Input.is_action_just_pressed(&"action_primary"):
		_try_dash()

	_dash_timer = maxf(0.0, _dash_timer - delta)
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)
	if _dash_timer <= 0.0:
		stamina = minf(100.0, stamina + 22.0 * delta)

	var speed := 640.0 if _dash_timer > 0.0 else 320.0
	player_pos += move_vec * speed * delta
	var arena_rect := _get_arena_rect()
	player_pos.x = clampf(player_pos.x, arena_rect.position.x + 28.0, arena_rect.end.x - 28.0)
	player_pos.y = clampf(player_pos.y, arena_rect.position.y + 28.0, arena_rect.end.y - 28.0)

	# Collect orbs
	for i in range(_orbs.size() - 1, -1, -1):
		if player_pos.distance_to(_orbs[i]) < 42.0:
			score += 10
			health = minf(100.0, health + 4.0)
			_orbs[i] = _random_orb_pos()
			var mm := get_node_or_null("/root/GameShell")
			if mm != null:
				mm.play_ui_sfx(&"toggle_on")

	_refresh_hud()
	queue_redraw()


func _draw() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(1920, 1080)
	var arena_rect := _get_arena_rect()
	if _active_preset_id == &"fantasy":
		_draw_fantasy_arena(vp, arena_rect)
		return
	if _active_preset_id == &"horror":
		_draw_horror_arena(vp, arena_rect)
		return
	if _active_preset_id == &"action":
		_draw_action_arena(vp, arena_rect)
		return
	if _active_preset_id == &"casual":
		_draw_casual_arena(vp, arena_rect)
		return
	if _active_preset_id == &"storybook":
		_draw_storybook_arena(vp, arena_rect)
		return
	draw_rect(Rect2(Vector2.ZERO, vp), _palette_surface.darkened(0.25))
	draw_rect(arena_rect, _palette_surface, true)
	draw_rect(arena_rect, _palette_primary, false, 3.0)

	# Subtle grid
	var grid_col := Color(_palette_primary.r, _palette_primary.g, _palette_primary.b, 0.14)
	for x in range(int(arena_rect.position.x), int(arena_rect.end.x), 80):
		draw_line(Vector2(x, arena_rect.position.y), Vector2(x, arena_rect.end.y), grid_col, 1.0)
	for y in range(int(arena_rect.position.y), int(arena_rect.end.y), 80):
		draw_line(Vector2(arena_rect.position.x, y), Vector2(arena_rect.end.x, y), grid_col, 1.0)

	# Collectible orbs
	for orb in _orbs:
		draw_circle(orb, 16.0, _palette_accent)
		draw_arc(orb, 22.0, 0.0, TAU, 24, Color(_palette_accent.r, _palette_accent.g, _palette_accent.b, 0.45), 2.0)

	# Player avatar + aim indicator
	draw_circle(player_pos, 26.0, _palette_primary)
	draw_arc(player_pos, 28.0, 0.0, TAU, 32, _palette_text, 2.5)
	draw_line(player_pos, player_pos + aim_dir * 42.0, _palette_text, 4.0)


func _draw_storybook_arena(vp: Vector2, arena_rect: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#18110B"))
	draw_rect(arena_rect, Color("#1F2318"), true)

	# Soft organic woodland moss glade patches across the storybook map board
	var moss_spots := [
		Vector3(0.22, 0.34, 150.0),
		Vector3(0.48, 0.28, 175.0),
		Vector3(0.74, 0.42, 160.0),
		Vector3(0.35, 0.68, 145.0),
		Vector3(0.64, 0.72, 155.0),
	]
	for ms in moss_spots:
		var mp := arena_rect.position + Vector2(arena_rect.size.x * ms.x, arena_rect.size.y * ms.y)
		draw_circle(mp, ms.z, Color(0.28, 0.38, 0.21, 0.14))
		draw_circle(mp, ms.z * 0.62, Color(0.34, 0.46, 0.25, 0.11))

	# Warm parchment cartography grid lines
	var grid_col := Color(0.85, 0.68, 0.36, 0.11)
	for x in range(int(arena_rect.position.x) + 48, int(arena_rect.end.x), 88):
		draw_line(Vector2(x, arena_rect.position.y), Vector2(x, arena_rect.end.y), grid_col, 1.2)
	for y in range(int(arena_rect.position.y) + 48, int(arena_rect.end.y), 88):
		draw_line(Vector2(arena_rect.position.x, y), Vector2(arena_rect.end.x, y), grid_col, 1.2)

	# Double-rimmed antique brass (#D9A852), woodland moss-sage (#7CA858) & sepia-ink perimeter border
	draw_rect(arena_rect.grow(5.0), Color("#160E09"), false, 5.0)
	draw_rect(arena_rect.grow(2.0), Color("#D9A852"), false, 3.2)
	draw_rect(arena_rect.grow(-4.0), Color("#7CA858"), false, 1.8)
	draw_rect(arena_rect.grow(-9.0), Color(0.85, 0.66, 0.32, 0.55), false, 1.4)

	# Corner golden ivy-diamond pips
	for cx_s in [0.0, 1.0]:
		for cy_s in [0.0, 1.0]:
			var cp := Vector2(
				arena_rect.position.x + arena_rect.size.x * cx_s,
				arena_rect.position.y + arena_rect.size.y * cy_s
			)
			draw_circle(cp, 8.0, Color("#160E09"))
			draw_circle(cp, 5.8, Color("#E6B84C"))
			draw_circle(cp, 2.8, Color("#7CA858"))

	# Glowing golden firefly-acorn collectible orbs matching S08
	for orb in _orbs:
		draw_circle(orb, 32.0, Color(0.90, 0.68, 0.25, 0.16))
		draw_circle(orb, 21.0, Color(0.95, 0.76, 0.32, 0.28))
		draw_circle(orb, 12.5, Color("#160E09"))
		draw_circle(orb, 10.5, Color("#E6B84C"))
		draw_circle(orb + Vector2(0.0, 2.0), 6.5, Color("#FFF2BE"))
		# Tiny brown acorn cap arc on top
		draw_arc(orb + Vector2(0.0, -3.5), 6.5, PI * 1.12, PI * 1.88, 12, Color("#6E4624"), 3.2)

	# Circular warm honey-amber storybook adventurer token + gilded arrow pointer matching S08
	draw_circle(player_pos, 35.0, Color("#160E09"))
	draw_circle(player_pos, 32.5, Color("#FAF0DF"))
	draw_circle(player_pos, 28.5, Color("#160E09"))
	draw_circle(player_pos, 26.8, Color("#C98236"))
	draw_arc(player_pos, 24.5, PI * 1.1, PI * 1.9, 20, Color("#F5D082"), 2.2)

	var dir := aim_dir.normalized() if aim_dir.length() > 0.01 else Vector2.RIGHT
	var perp := Vector2(-dir.y, dir.x)
	var tip := player_pos + dir * 24.0
	var tail := player_pos - dir * 13.0
	var wing_l := player_pos - dir * 6.0 + perp * 12.0
	var wing_r := player_pos - dir * 6.0 - perp * 12.0
	var arrow_pts := PackedVector2Array([tip, wing_l, tail + dir * 4.0, wing_r])
	draw_colored_polygon(arrow_pts, Color("#E6B84C"))
	var outline_pts := PackedVector2Array([tip, wing_l, tail + dir * 4.0, wing_r, tip])
	draw_polyline(outline_pts, Color("#160E09"), 2.6)


func _draw_fantasy_arena(vp: Vector2, arena_rect: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#080612"))
	draw_rect(arena_rect, Color("#0E0C1D"), true)

	# Sacred geometry floor reticle & delicate grid
	var center := arena_rect.position + arena_rect.size * 0.5
	var grid_col := Color(0.49, 0.36, 0.90, 0.08)
	for x in range(int(arena_rect.position.x) + 40, int(arena_rect.end.x), 96):
		draw_line(Vector2(x, arena_rect.position.y), Vector2(x, arena_rect.end.y), grid_col, 1.0)
	for y in range(int(arena_rect.position.y) + 40, int(arena_rect.end.y), 96):
		draw_line(Vector2(arena_rect.position.x, y), Vector2(arena_rect.end.x, y), grid_col, 1.0)

	var geo_col := Color(0.55, 0.42, 0.95, 0.14)
	for rad in [120.0, 220.0, 320.0]:
		if rad < minf(arena_rect.size.x, arena_rect.size.y) * 0.48:
			draw_arc(center, rad, 0.0, TAU, 72, geo_col, 1.5)
	var sq_r := minf(arena_rect.size.x, arena_rect.size.y) * 0.25
	draw_rect(Rect2(center - Vector2(sq_r, sq_r), Vector2(sq_r * 2.0, sq_r * 2.0)), geo_col, false, 1.5)
	draw_polyline([center + Vector2(0, -sq_r * 1.41), center + Vector2(sq_r * 1.41, 0), center + Vector2(0, sq_r * 1.41), center + Vector2(-sq_r * 1.41, 0), center + Vector2(0, -sq_r * 1.41)], geo_col, 1.5)

	# Double-walled glowing purple runic perimeter frame with carved elder runes
	draw_rect(arena_rect.grow(5.0), Color(0.55, 0.36, 1.0, 0.35), false, 12.0)
	draw_rect(arena_rect, Color("#B794F4"), false, 2.8)
	var inner_frame := arena_rect.grow(-22.0)
	draw_rect(inner_frame, Color("#8B5CF6"), false, 2.0)
	var rune_col := Color(0.84, 0.75, 1.0, 0.85)
	var top_mid := arena_rect.position.y + 11.0
	var bot_mid := arena_rect.end.y - 11.0
	var rx := arena_rect.position.x + 36.0
	var idx := 0
	while rx < arena_rect.end.x - 36.0:
		for ry in [top_mid, bot_mid]:
			_draw_rune_glyph(Vector2(rx, ry), idx % 4, rune_col)
		rx += 34.0
		idx += 1
	var l_mid := arena_rect.position.x + 10.0
	var r_mid := arena_rect.end.x - 10.0
	var ry2 := arena_rect.position.y + 36.0
	while ry2 < arena_rect.end.y - 36.0:
		for rx2 in [l_mid, r_mid]:
			_draw_rune_glyph(Vector2(rx2, ry2), idx % 4, rune_col)
		ry2 += 34.0
		idx += 1

	# Radiant golden arcane orbs
	for orb in _orbs:
		draw_circle(orb, 34.0, Color(0.95, 0.72, 0.25, 0.14))
		draw_circle(orb, 23.0, Color(0.98, 0.78, 0.32, 0.28))
		draw_circle(orb, 14.0, Color("#F6C958"))
		draw_arc(orb, 15.5, 0.0, TAU, 24, Color("#FFF4C8"), 2.0)
		draw_circle(orb, 6.0, Color("#FFFDF2"))

	# Arcane sigil player avatar + glowing chevron pointer
	draw_circle(player_pos, 46.0, Color(0.66, 0.48, 1.0, 0.26))
	draw_circle(player_pos, 36.0, Color(0.18, 0.13, 0.38, 0.94))
	draw_arc(player_pos, 37.0, 0.0, TAU, 44, Color("#EDE9FE"), 3.0)
	draw_arc(player_pos, 28.0, 0.0, TAU, 40, Color("#B794F4"), 1.8)
	var tri1 := PackedVector2Array()
	var tri2 := PackedVector2Array()
	for k in range(3):
		var a1 := -PI * 0.5 + float(k) * TAU / 3.0
		var a2 := PI * 0.5 + float(k) * TAU / 3.0
		tri1.append(player_pos + Vector2(cos(a1), sin(a1)) * 25.0)
		tri2.append(player_pos + Vector2(cos(a2), sin(a2)) * 25.0)
	tri1.append(tri1[0])
	tri2.append(tri2[0])
	draw_polyline(tri1, Color("#DDD6FE"), 1.8)
	draw_polyline(tri2, Color("#DDD6FE"), 1.8)
	draw_circle(player_pos, 13.0, Color("#9F7AEA"))
	draw_arc(player_pos, 13.0, 0.0, TAU, 24, Color("#F5F3FF"), 2.0)

	var perp := Vector2(-aim_dir.y, aim_dir.x)
	var tip := player_pos + aim_dir * 60.0
	var base_l := player_pos + aim_dir * 40.0 + perp * 11.0
	var base_r := player_pos + aim_dir * 40.0 - perp * 11.0
	draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), Color("#FAF5FF"))


func _draw_horror_arena(vp: Vector2, arena_rect: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#090708"))
	draw_rect(arena_rect, Color("#120E10"), true)

	# Dark crimson-iron tactical chamber grid matching S08_gameplay_touch_hud.png
	var grid_col := Color(0.45, 0.14, 0.16, 0.20)
	for x in range(int(arena_rect.position.x) + 120, int(arena_rect.end.x), 140):
		draw_line(Vector2(x, arena_rect.position.y), Vector2(x, arena_rect.end.y), grid_col, 1.2)
	for y in range(int(arena_rect.position.y) + 120, int(arena_rect.end.y), 140):
		draw_line(Vector2(arena_rect.position.x, y), Vector2(arena_rect.end.x, y), grid_col, 1.2)

	# Sharp arterial-crimson perimeter border with rich outer dread bloom (visible through pause_blur too)
	draw_rect(arena_rect.grow(10.0), Color(0.84, 0.16, 0.18, 0.28), false, 20.0)
	draw_rect(arena_rect.grow(4.0), Color(0.92, 0.20, 0.22, 0.55), false, 10.0)
	draw_rect(arena_rect, Color("#D63036"), false, 3.5)
	draw_rect(arena_rect.grow(-5.0), Color(0.37, 0.39, 0.42, 0.35), false, 1.0)

	# Glowing blood-ember orbs
	for orb in _orbs:
		draw_circle(orb, 48.0, Color(0.86, 0.22, 0.22, 0.16))
		draw_circle(orb, 34.0, Color(0.90, 0.26, 0.26, 0.32))
		draw_circle(orb, 24.0, Color("#E34540"))

	# Crimson & bone-ivory segmented target reticle player token + crimson aim pointer
	draw_circle(player_pos, 48.0, Color(0.76, 0.18, 0.20, 0.24))
	draw_circle(player_pos, 38.0, Color("#962428"))
	draw_arc(player_pos, 38.0, 0.0, TAU, 48, Color("#070506"), 3.0)
	for q in range(4):
		var a0 := float(q) * PI * 0.5 + 0.15
		var a1 := float(q + 1) * PI * 0.5 - 0.15
		draw_arc(player_pos, 31.0, a0, a1, 16, Color("#ECE3DF"), 5.0)
	var perp := Vector2(-aim_dir.y, aim_dir.x)
	var tip := player_pos + aim_dir * 60.0
	var base_l := player_pos + aim_dir * 42.0 + perp * 9.5
	var base_r := player_pos + aim_dir * 42.0 - perp * 9.5
	draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), Color("#D63B3F"))


func _chamfer_rect_pts(r: Rect2, c: float) -> PackedVector2Array:
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	return PackedVector2Array([
		Vector2(x0 + c, y0),
		Vector2(x1 - c, y0),
		Vector2(x1, y0 + c),
		Vector2(x1, y1 - c),
		Vector2(x1 - c, y1),
		Vector2(x0 + c, y1),
		Vector2(x0, y1 - c),
		Vector2(x0, y0 + c),
		Vector2(x0 + c, y0),
	])


func _draw_action_arena(vp: Vector2, arena_rect: Rect2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#080B10"))
	var floor_pts := _chamfer_rect_pts(arena_rect, 28.0)
	draw_colored_polygon(floor_pts.slice(0, 8), Color("#0E131B"))

	# Tactical HUD grid matching S08_gameplay_touch_hud.png
	var grid_col := Color(0.22, 0.74, 0.97, 0.08)
	for x in range(int(arena_rect.position.x) + 120, int(arena_rect.end.x), 140):
		draw_line(Vector2(x, arena_rect.position.y + 8), Vector2(x, arena_rect.end.y - 8), grid_col, 1.2)
	for y in range(int(arena_rect.position.y) + 110, int(arena_rect.end.y), 140):
		draw_line(Vector2(arena_rect.position.x + 8, y), Vector2(arena_rect.end.x - 8, y), grid_col, 1.2)

	# Double-walled 45-deg chamfered kinetic blaze-orange & electric holo-cyan perimeter
	draw_polyline(_chamfer_rect_pts(arena_rect.grow(8.0), 32.0), Color(1.0, 0.34, 0.13, 0.24), 16.0)
	draw_polyline(_chamfer_rect_pts(arena_rect.grow(3.0), 29.0), Color("#FF5722"), 4.2)
	draw_polyline(_chamfer_rect_pts(arena_rect.grow(-8.0), 24.0), Color("#38BDF8"), 2.8)

	# Glowing cyber-amber energy cores with concentric holo-cyan telemetry rings
	for orb in _orbs:
		draw_arc(orb, 40.0, 0.0, TAU, 36, Color(0.22, 0.74, 0.97, 0.48), 1.6)
		draw_arc(orb, 34.0, 0.0, TAU, 32, Color(0.22, 0.74, 0.97, 0.26), 1.2)
		draw_circle(orb, 26.0, Color(1.0, 0.70, 0.0, 0.22))
		draw_circle(orb, 17.0, Color("#FFB300"))
		draw_circle(orb, 8.5, Color("#FFF6CC"))

	# Cyber-operator reticle player token + sharp holo-cyan chevron pointer matching S08
	draw_circle(player_pos, 46.0, Color(0.22, 0.74, 0.97, 0.14))
	draw_circle(player_pos, 34.0, Color("#111722"))
	for q in range(4):
		var a0 := float(q) * PI * 0.5 + 0.22
		var a1 := float(q + 1) * PI * 0.5 - 0.22
		draw_arc(player_pos, 40.0, a0, a1, 16, Color("#38BDF8"), 3.6)
	draw_arc(player_pos, 31.0, 0.0, TAU, 40, Color("#FF5722"), 4.0)
	for c_i in range(4):
		var ca := float(c_i) * PI * 0.5
		var d_v := Vector2(cos(ca), sin(ca))
		var p_v := Vector2(-d_v.y, d_v.x)
		draw_colored_polygon(PackedVector2Array([
			player_pos + d_v * 46.0,
			player_pos + d_v * 33.0 + p_v * 5.5,
			player_pos + d_v * 33.0 - p_v * 5.5,
		]), Color("#FF6D24"))
	var aim_ang := aim_dir.angle()
	var cv_tip := player_pos - aim_dir * 7.0
	var cv_u := player_pos + aim_dir.rotated(2.35) * 14.0
	var cv_d := player_pos + aim_dir.rotated(-2.35) * 14.0
	var cv_in := player_pos + aim_dir * 2.5
	draw_colored_polygon(PackedVector2Array([
		player_pos + aim_dir * 13.0,
		cv_u,
		cv_in,
		cv_d,
	]), Color("#7DD3FC"))
	var _unused_tip := cv_tip.x + aim_ang * 0.0


func _draw_casual_arena(vp: Vector2, arena_rect: Rect2) -> void:
	# Sunny pastel sky margin + fluffy cloud bokeh circles matching S08_gameplay_touch_hud.png
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#CFE8FB"))
	draw_circle(Vector2(vp.x * 0.10, vp.y * 0.24), 190.0, Color(1.0, 1.0, 1.0, 0.42))
	draw_circle(Vector2(vp.x * 0.22, vp.y * 0.18), 140.0, Color(1.0, 1.0, 1.0, 0.35))
	draw_circle(Vector2(vp.x * 0.90, vp.y * 0.26), 210.0, Color(1.0, 1.0, 1.0, 0.40))
	draw_circle(Vector2(vp.x * 0.88, vp.y * 0.82), 180.0, Color(1.0, 1.0, 1.0, 0.36))

	# Outer sky-blue & sunny-gold double toy bumper frame with #152847 slate-navy contours
	var outer_sb := StyleBoxFlat.new()
	outer_sb.bg_color = Color("#4DA2F0")
	outer_sb.border_color = Color("#152847")
	outer_sb.set_border_width_all(4)
	outer_sb.set_corner_radius_all(34)
	outer_sb.shadow_color = Color(0.08, 0.20, 0.38, 0.16)
	outer_sb.shadow_size = 14
	outer_sb.shadow_offset = Vector2(0, 6)
	draw_style_box(outer_sb, arena_rect.grow(26.0))

	var gold_sb := StyleBoxFlat.new()
	gold_sb.bg_color = Color("#F8C346")
	gold_sb.border_color = Color("#D9941C")
	gold_sb.set_border_width_all(3)
	gold_sb.set_corner_radius_all(24)
	draw_style_box(gold_sb, arena_rect.grow(8.0))

	var floor_sb := StyleBoxFlat.new()
	floor_sb.bg_color = Color("#E8F4FD")
	floor_sb.border_color = Color("#BFDDF6")
	floor_sb.set_border_width_all(2)
	floor_sb.set_corner_radius_all(18)
	draw_style_box(floor_sb, arena_rect)

	# Crisp soft sky-board tile grid
	var grid_col := Color(0.48, 0.72, 0.92, 0.26)
	for x in range(int(arena_rect.position.x) + 110, int(arena_rect.end.x), 110):
		draw_line(Vector2(x, arena_rect.position.y + 8), Vector2(x, arena_rect.end.y - 8), grid_col, 1.5)
	for y in range(int(arena_rect.position.y) + 105, int(arena_rect.end.y), 105):
		draw_line(Vector2(arena_rect.position.x + 8, y), Vector2(arena_rect.end.x - 8, y), grid_col, 1.5)

	# Alternating glossy mint-emerald & sunny-gold collectible orbs with sparkle stars matching S08
	for idx in range(_orbs.size()):
		var orb := _orbs[idx]
		var is_gold := (idx % 3 == 1)
		var ring_tint := Color(0.96, 0.78, 0.32, 0.36) if is_gold else Color(0.20, 0.82, 0.48, 0.34)
		var core_col := Color("#FFC238") if is_gold else Color("#32D278")
		var rim_col := Color("#D98E16") if is_gold else Color("#1B9652")
		draw_circle(orb, 34.0, Color(1.0, 1.0, 1.0, 0.65))
		draw_arc(orb, 34.0, 0.0, TAU, 36, ring_tint, 2.6)
		draw_circle(orb, 24.5, Color("#152847"))
		draw_circle(orb, 22.0, rim_col)
		draw_circle(orb + Vector2(0, -1.5), 20.0, core_col)
		draw_circle(orb + Vector2(-6.5, -7.0), 5.0, Color(1.0, 1.0, 1.0, 0.85))

	# Plump glossy candy sky-blue & cloud-white circular player token + cute rounded aim triangle matching S08
	var tip_c := player_pos + aim_dir * 52.0
	var p_perp := Vector2(-aim_dir.y, aim_dir.x)
	draw_colored_polygon(PackedVector2Array([
		tip_c + aim_dir * 5.0,
		player_pos + aim_dir * 34.0 + p_perp * 15.0,
		player_pos + aim_dir * 34.0 - p_perp * 15.0,
	]), Color("#152847"))
	draw_colored_polygon(PackedVector2Array([
		tip_c,
		player_pos + aim_dir * 36.5 + p_perp * 11.5,
		player_pos + aim_dir * 36.5 - p_perp * 11.5,
	]), Color("#4BA3F2"))

	draw_circle(player_pos + Vector2(0, 3), 40.0, Color(0.08, 0.20, 0.38, 0.18))
	draw_circle(player_pos, 39.0, Color("#152847"))
	draw_circle(player_pos, 35.5, Color("#FFFFFF"))
	draw_circle(player_pos, 30.0, Color("#152847"))
	draw_circle(player_pos, 27.5, Color("#247CE0"))
	draw_circle(player_pos + Vector2(0, -2.0), 25.0, Color("#4BA8FA"))
	draw_circle(player_pos + Vector2(-8.0, -9.0), 6.5, Color(1.0, 1.0, 1.0, 0.78))


func _draw_rune_glyph(p: Vector2, variant: int, col: Color) -> void:
	match variant:
		0:
			draw_line(p + Vector2(-3, -5), p + Vector2(-3, 5), col, 1.3)
			draw_line(p + Vector2(-3, -4), p + Vector2(3, 0), col, 1.3)
			draw_line(p + Vector2(3, 0), p + Vector2(-3, 4), col, 1.3)
		1:
			draw_line(p + Vector2(-3, -5), p + Vector2(3, 5), col, 1.3)
			draw_line(p + Vector2(3, -5), p + Vector2(-3, 5), col, 1.3)
		2:
			draw_line(p + Vector2(0, -5), p + Vector2(0, 5), col, 1.3)
			draw_line(p + Vector2(-4, -1), p + Vector2(0, -5), col, 1.3)
			draw_line(p + Vector2(4, -1), p + Vector2(0, -5), col, 1.3)
		_:
			draw_polyline([p + Vector2(0, -5), p + Vector2(4, 0), p + Vector2(0, 5), p + Vector2(-4, 0), p + Vector2(0, -5)], col, 1.3)


func _try_dash() -> void:
	if _dash_cooldown > 0.0 or stamina < 25.0:
		return
	stamina -= 25.0
	_dash_timer = 0.16
	_dash_cooldown = 0.45


func _spawn_initial_orbs() -> void:
	_orbs.clear()
	for i in range(6):
		_orbs.append(_random_orb_pos())


func _random_orb_pos() -> Vector2:
	var arena_rect := _get_arena_rect()
	var min_p := arena_rect.position + Vector2(60, 60)
	var max_p := arena_rect.end - Vector2(60, 60)
	if max_p.x < min_p.x:
		max_p.x = min_p.x
	if max_p.y < min_p.y:
		max_p.y = min_p.y
	return Vector2(
		randf_range(min_p.x, max_p.x),
		randf_range(min_p.y, max_p.y)
	)


func _get_arena_rect() -> Rect2:
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2(1920, 1080)
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(1920, 1080)
	var portrait: bool = vp.y > vp.x
	if portrait:
		var top_pad := 255.0
		var bot_pad := 305.0
		var aw := maxf(320.0, minf(656.0, vp.x - 56.0))
		var ah := maxf(260.0, minf(720.0, vp.y - top_pad - bot_pad))
		var center := Vector2(vp.x * 0.5, top_pad + ah * 0.5)
		return Rect2(center - Vector2(aw, ah) * 0.5, Vector2(aw, ah))
	if _active_preset_id in [&"fantasy", &"horror", &"action", &"storybook"]:
		return Rect2(Vector2(48, 116), Vector2(maxf(480.0, vp.x - 96.0), maxf(340.0, vp.y - 252.0)))
	var lw := maxf(480.0, minf(1200.0, vp.x - 160.0))
	var lh := maxf(340.0, minf(680.0, vp.y - 260.0))
	return Rect2(vp * 0.5 - Vector2(lw, lh) * 0.5, Vector2(lw, lh))


func _reclamp_arena_entities() -> void:
	var arena_rect := _get_arena_rect()
	player_pos.x = clampf(player_pos.x, arena_rect.position.x + 28.0, arena_rect.end.x - 28.0)
	player_pos.y = clampf(player_pos.y, arena_rect.position.y + 28.0, arena_rect.end.y - 28.0)
	for i in range(_orbs.size()):
		_orbs[i] = Vector2(
			clampf(_orbs[i].x, arena_rect.position.x + 56.0, arena_rect.end.x - 56.0),
			clampf(_orbs[i].y, arena_rect.position.y + 56.0, arena_rect.end.y - 56.0)
		)


func _on_orientation_changed(portrait: bool) -> void:
	if _orient_btn != null:
		_orient_btn.text = "MENU_ORIENT_LANDSCAPE" if portrait else "MENU_ORIENT_PORTRAIT"
	if _hint_lbl != null:
		var wrap_cas := (not portrait) and _active_preset_id == &"casual"
		_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if (portrait or wrap_cas) else TextServer.AUTOWRAP_OFF
		_hint_lbl.custom_minimum_size = Vector2(210, 0) if portrait else (Vector2(500, 0) if wrap_cas else Vector2.ZERO)
		if portrait:
			_hint_lbl.add_theme_font_size_override("font_size", 14)
		elif wrap_cas:
			_hint_lbl.add_theme_font_size_override("font_size", 20)
		elif _active_preset_id == &"storybook":
			_hint_lbl.remove_theme_font_size_override("font_size")
		else:
			_hint_lbl.add_theme_font_size_override("font_size", 25)
	if _hint_margin != null:
		_hint_margin.add_theme_constant_override("margin_left", 10 if portrait else 16)
		_hint_margin.add_theme_constant_override("margin_right", 10 if portrait else 16)
	_reclamp_arena_entities()
	queue_redraw()


func _collect_save_data() -> Dictionary:
	return {
		"player_pos": {"x": player_pos.x, "y": player_pos.y},
		"score": score,
		"health": health,
		"stamina": stamina,
	}


func _apply_save_data(data: Dictionary) -> void:
	var pos_dict: Variant = data.get("player_pos", {})
	if pos_dict is Dictionary:
		player_pos = Vector2(float(pos_dict.get("x", 960.0)), float(pos_dict.get("y", 540.0)))
	score = int(data.get("score", 0))
	health = float(data.get("health", 84.0))
	stamina = float(data.get("stamina", 100.0))
	_refresh_hud()
	queue_redraw()


func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 10
	add_child(_hud_layer)

	_hud_root = Control.new()
	_hud_root.name = "DemoHudRoot"
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(_hud_root)

	var safe := SafeAreaContainer.new()
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.base_margin_horizontal = 32
	safe.base_margin_vertical = 20
	_hud_root.add_child(safe)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(vbox)

	var top_bar := PanelContainer.new()
	top_bar.theme_type_variation = &"CardPanel"
	vbox.add_child(top_bar)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_bottom", 10)
	top_bar.add_child(m)

	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 8)
	m.add_child(row)

	var hp_lbl := Label.new()
	hp_lbl.text = "DEMO_HEALTH"
	hp_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_lbl.add_theme_font_size_override("font_size", 23)
	row.add_child(hp_lbl)

	_health_bar = ProgressBar.new()
	_health_bar.min_value = 0.0
	_health_bar.max_value = 100.0
	_health_bar.value = health
	_health_bar.custom_minimum_size = Vector2(210, 30)
	_health_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_health_bar)

	var stam_lbl := Label.new()
	stam_lbl.text = "DEMO_STAMINA"
	stam_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stam_lbl.add_theme_font_size_override("font_size", 23)
	row.add_child(stam_lbl)

	_stamina_bar = CircularProgressBar.new()
	_stamina_bar.custom_minimum_size = Vector2(60, 60)
	_stamina_bar.ring_thickness = 0.2
	_stamina_bar.value = stamina
	row.add_child(_stamina_bar)

	_score_label = Label.new()
	_score_label.theme_type_variation = &"SubtitleLabel"
	_score_label.add_theme_font_size_override("font_size", 27)
	_score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_score_label)

	_sim_mobile_toggle = CheckButton.new()
	_sim_mobile_toggle.text = "SETTINGS_SIMULATE_MOBILE"
	_sim_mobile_toggle.add_theme_font_size_override("font_size", 22)
	_sim_mobile_toggle.toggled.connect(func(on: bool) -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null and mm.settings_service != null:
			mm.settings_service.set_value("input", "simulate_mobile_hud", on)
	)
	row.add_child(_sim_mobile_toggle)

	_preset_dropdown = OptionButton.new()
	_preset_dropdown.custom_minimum_size = Vector2(180, 46)
	_preset_dropdown.add_theme_font_size_override("font_size", 23)
	_preset_dropdown.item_selected.connect(func(idx: int) -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.apply_preset(StringName(str(_preset_dropdown.get_item_metadata(idx))), true, true)
	)
	row.add_child(_preset_dropdown)

	_orient_btn = Button.new()
	_orient_btn.text = "MENU_ORIENT_PORTRAIT"
	_orient_btn.theme_type_variation = &"SecondaryButton"
	_orient_btn.custom_minimum_size = Vector2(148, 46)
	_orient_btn.add_theme_font_size_override("font_size", 23)
	_orient_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.toggle_screen_orientation()
	)
	row.add_child(_orient_btn)

	_pause_btn = Button.new()
	_pause_btn.text = "MENU_PAUSE"
	_pause_btn.theme_type_variation = &"PrimaryButton"
	_pause_btn.custom_minimum_size = Vector2(148, 46)
	_pause_btn.add_theme_font_size_override("font_size", 23)
	_pause_btn.pressed.connect(func() -> void:
		var mm := get_node_or_null("/root/GameShell")
		if mm != null:
			mm.toggle_pause()
	)
	row.add_child(_pause_btn)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(spacer)

	var hint_panel := PanelContainer.new()
	_hint_panel = hint_panel
	hint_panel.theme_type_variation = &"CardPanel"
	hint_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(hint_panel)

	_hint_margin = MarginContainer.new()
	_hint_margin.add_theme_constant_override("margin_left", 16)
	_hint_margin.add_theme_constant_override("margin_top", 6)
	_hint_margin.add_theme_constant_override("margin_right", 16)
	_hint_margin.add_theme_constant_override("margin_bottom", 6)
	hint_panel.add_child(_hint_margin)

	_hint_lbl = Label.new()
	_hint_lbl.text = "DEMO_CONTROLS_HINT"
	_hint_lbl.theme_type_variation = &"MutedLabel"
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_margin.add_child(_hint_lbl)


func _refresh_hud() -> void:
	if _health_bar != null:
		_health_bar.value = health
	if _stamina_bar != null:
		_stamina_bar.value = stamina
	if _score_label != null:
		_score_label.text = "%s: %d" % [tr("DEMO_SCORE"), score]
	var mm := get_node_or_null("/root/GameShell")
	if mm != null and mm.settings_service != null and _sim_mobile_toggle != null:
		_sim_mobile_toggle.set_pressed_no_signal(bool(mm.settings_service.get_value("input", "simulate_mobile_hud", false)))


func _on_preset_changed(preset: MenuPreset) -> void:
	if preset == null:
		return
	_active_preset_id = preset.preset_id
	_palette_primary = preset.primary_color
	_palette_accent = preset.accent_color
	_palette_surface = preset.surface_color
	_palette_text = preset.text_color
	if _stamina_bar != null:
		if preset.preset_id == &"action":
			_stamina_bar.sync_with_preset = false
			_stamina_bar.fill_color = Color("#38BDF8")
		else:
			_stamina_bar.sync_with_preset = true
			_stamina_bar.fill_color = preset.primary_color
	if _hint_panel != null:
		if preset.preset_id in [&"fantasy", &"horror", &"action"]:
			_hint_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			_hint_panel.remove_theme_stylebox_override("panel")
	_sync_preset_dropdown()
	var vp_cur := get_viewport_rect().size if is_inside_tree() else Vector2(1920, 1080)
	_on_orientation_changed(vp_cur.y > vp_cur.x)
	_reclamp_arena_entities()
	queue_redraw()


func _sync_preset_dropdown() -> void:
	if _preset_dropdown == null:
		return
	_preset_dropdown.clear()
	var mm := get_node_or_null("/root/GameShell")
	if mm == null:
		return
	var presets: Array[MenuPreset] = mm.get_available_presets()
	var active: MenuPreset = mm.get_active_preset()
	for i in range(presets.size()):
		var p := presets[i]
		_preset_dropdown.add_item(tr(p.title_translation_key), i)
		_preset_dropdown.set_item_metadata(i, p.preset_id)
		if active != null and p.preset_id == active.preset_id:
			_preset_dropdown.select(i)


func _on_settings_changed(section: String, key: String, val: Variant) -> void:
	if section == "input" and key == "simulate_mobile_hud" and _sim_mobile_toggle != null:
		_sim_mobile_toggle.set_pressed_no_signal(bool(val))
