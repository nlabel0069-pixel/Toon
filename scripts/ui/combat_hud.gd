extends CanvasLayer

var _root: Control
var _health_label: Label
var _ammo_label: Label
var _weapon_label: Label
var _hint_label: Label
var _crosshair: Label
var _hit_timer := 0.0

func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	_crosshair = _make_label("+", 34, Color(1.0, 0.96, 0.82))
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	_crosshair.position = Vector2(-12, -24)
	__root.add_child(_crosshair)

	_health_label = _make_label("HP 100", 23, Color(0.45, 1.0, 0.63))
	_health_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_root.add_child(_health_label)

	_weapon_label = _make_label("KARABIN", 17, Color(0.9, 0.93, 1.0))
	_weapon_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_root.add_child(_weapon_label)

	_ammo_label = _make_label("24 / 120", 25, Color(1.0, 0.86, 0.42))
	_ammo_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_root.add_child(_ammo_label)

	_hint_label = _make_label("WASD — ruch   MYSZ — celowanie   LPM — strzał   R — przeładuj   ESC — kursor", 15, Color(0.9, 0.93, 1.0))
	_hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint_label.position = Vector2(0, -31)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(_hint_label)
	get_viewport().size_changed.connect(_layout_hud)
	_layout_hud()

func _layout_hud() -> void:
	if not is_instance_valid(_root):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var compact := viewport_size.x < 900.0
	var touch_device := OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	_health_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_health_label.position = Vector2(20, 18)
	_health_label.add_theme_font_size_override("font_size", 18 if compact else 23)
	_weapon_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_weapon_label.position = Vector2(-230, 18)
	_weapon_label.size = Vector2(210, 26)
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_weapon_label.add_theme_font_size_override("font_size", 14 if compact else 17)
	_ammo_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_ammo_label.position = Vector2(-230, 44)
	_ammo_label.size = Vector2(210, 32)
	_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ammo_label.add_theme_font_size_override("font_size", 20 if compact else 25)
	_hint_label.visible = not touch_device
	_hint_label.position = Vector2(0, -28 if compact else -31)
	_hint_label.add_theme_font_size_override("font_size", 12 if compact else 15)

func update_health(health: int) -> void:
	if is_instance_valid(_health_label):
		_health_label.text = "HP %d" % maxi(0, health)

func update_ammo(ammo: int, reserve: int, reloading: bool) -> void:
	if is_instance_valid(_ammo_label):
		_ammo_label.text = "PRZEŁADOWANIE…" if reloading else "%02d / %03d" % [ammo, reserve]

func update_weapon_name(value: String) -> void:
	if is_instance_valid(_weapon_label):
		_weapon_label.text = value

func update_weapon_slot(active: int, total: int) -> void:
	if is_instance_valid(_hint_label):
		_hint_label.text = "WASD — RUCH   MYSZ — CELOWANIE   LPM — ATAK   R — PRZEŁADUJ   1/2/3 — BROŃ   ESC — KURSOR"

func update_status(health: int, ammo: int, reserve: int, reloading: bool) -> void:
	update_health(health)
	update_ammo(ammo, reserve, reloading)

func show_hit_marker(hit: bool) -> void:
	if not is_instance_valid(_crosshair):
		return
	_crosshair.text = "×" if hit else "+"
	_crosshair.modulate = Color(1.0, 0.55, 0.3) if hit else Color(1.0, 0.96, 0.82)
	_hit_timer = 0.12
	_restore_crosshair()

func _restore_crosshair() -> void:
	await get_tree().create_timer(_hit_timer).timeout
	if is_instance_valid(_crosshair):
		_crosshair.text = "+"
		_crosshair.modulate = Color(1.0, 0.96, 0.82)

func _make_label(value: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.05, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label
