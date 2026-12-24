extends Node
## Multi-touch controls for phones/tablets. Desktop input remains in PlayerController.
const LOOK_SENSITIVITY := 0.0032
const JOYSTICK_RADIUS := 66.0
const DEADZONE := 0.18

var _player: CharacterBody3D
var _head: Node3D
var _camera: Camera3D
var _layer: CanvasLayer
var _root: Control
var _stick_base: Panel
var _stick_knob: Panel
var _touch_modes: Dictionary = {}
var _move_touch := -1
var _look_touch := -1
var _move_origin := Vector2.ZERO
var _move_vector := Vector2.ZERO
var _button_rects: Dictionary = {}
var _active_actions: Dictionary = {}
var _is_mobile := false

func configure(player: CharacterBody3D, head: Node3D, camera: Camera3D) -> void:
	_player = player
	_head = head
	_camera = camera

func _ready() -> void:
	_is_mobile = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	_build_ui()
	get_viewport().size_changed.connect(_layout_ui)
	_layout_ui()
	set_process_input(_is_mobile)
	set_process_unhandled_input(false)

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 20
	add_child(_layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_root)

	_stick_base = _make_panel(Color(0.08, 0.11, 0.16, 0.42), 70)
	_root.add_child(_stick_base)
	_stick_knob = _make_panel(Color(0.86, 0.91, 1.0, 0.62), 38)
	_root.add_child(_stick_knob)

	_add_button("FIRE", "fire", Vector2(82, 82), Color(0.75, 0.19, 0.14, 0.78))
	_add_button("SKOK", "jump", Vector2(62, 62), Color(0.17, 0.42, 0.68, 0.82))
	_add_button("R", "reload", Vector2(52, 52), Color(0.20, 0.25, 0.32, 0.82))
	_add_button("1", "weapon_slot_1", Vector2(48, 48), Color(0.28, 0.34, 0.22, 0.82))
	_add_button("2", "weapon_slot_2", Vector2(48, 48), Color(0.28, 0.34, 0.22, 0.82))
	_add_button("3", "weapon_slot_3", Vector2(48, 48), Color(0.28, 0.34, 0.22, 0.82))
	_root.visible = _is_mobile

func _make_panel(color: Color, radius: int) -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(1, 1, 1, 0.24)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel

func _add_button(caption: String, action: String, size: Vector2, color: Color) -> void:
	var panel := _make_panel(color, int(size.x * 0.5))
	panel.size = size
	_root.add_child(panel)
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 15 if size.x > 60 else 13)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	_button_rects[action] = {"panel": panel, "size": size}

func _layout_ui() -> void:
	if not is_instance_valid(_root):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var center := Vector2(104, viewport_size.y - 112)
	_stick_base.position = center - Vector2.ONE * JOYSTICK_RADIUS
	_stick_base.size = Vector2.ONE * (JOYSTICK_RADIUS * 2.0)
	_stick_knob.position = center - Vector2.ONE * 19.0
	_stick_knob.size = Vector2.ONE * 38.0
	_place_button("fire", Vector2(viewport_size.x - 112, viewport_size.y - 120))
	_place_button("jump", Vector2(viewport_size.x - 215, viewport_size.y - 94))
	_place_button("reload", Vector2(viewport_size.x - 104, viewport_size.y - 222))
	_place_button("weapon_slot_1", Vector2(viewport_size.x - 325, viewport_size.y - 215))
	_place_button("weapon_slot_2", Vector2(viewport_size.x - 265, viewport_size.y - 215))
	_place_button("weapon_slot_3", Vector2(viewport_size.x - 205, viewport_size.y - 275))

func _place_button(action: String, center: Vector2) -> void:
	var entry: Dictionary = _button_rects[action]
	var panel: Panel = entry.panel
	panel.position = center - entry.size * 0.5

func _input(event: InputEvent) -> void:
	if not _is_mobile:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin_touch(event.index, event.position)
		else:
			_end_touch(event.index)
	elif event is InputEventScreenDrag:
		_update_touch(event.index, event.position, event.relative)

func _begin_touch(index: int, position: Vector2) -> void:
	if _touch_modes.has(index):
		return
	var action := _button_at(position)
	if not action.is_empty():
		_touch_modes[index] = "button:" + action
		_set_action(action, true)
		if action != "fire":
			_pulse_action(action)
		return
	var width := get_viewport().get_visible_rect().size.x
	if position.x < width * 0.43 and _move_touch == -1:
		_move_touch = index
		_move_origin = position
		_touch_modes[index] = "move"
		_update_move(position)
	elif _look_touch == -1:
		_look_touch = index
		_touch_modes[index] = "look"

func _update_touch(index: int, position: Vector2, relative: Vector2) -> void:
	if not _touch_modes.has(index):
		return
	match _touch_modes[index]:
		"move":
			_update_move(position)
		"look":
			if is_instance_valid(_player) and is_instance_valid(_head):
				_player.rotate_y(-relative.x * LOOK_SENSITIVITY)
				_head.rotate_x(-relative.y * LOOK_SENSITIVITY)
				_head.rotation.x = clampf(_head.rotation.x, deg_to_rad(-82), deg_to_rad(82))

func _end_touch(index: int) -> void:
	if not _touch_modes.has(index):
		return
	var mode: String = _touch_modes[index]
	if mode == "move":
		_move_touch = -1
		_move_vector = Vector2.ZERO
		_set_move_actions(Vector2.ZERO)
		_stick_knob.position = _stick_base.position + Vector2.ONE * (JOYSTICK_RADIUS - 19.0)
	elif mode == "look":
		_look_touch = -1
	elif mode.begins_with("button:"):
		var action := mode.trim_prefix("button:")
		if action == "fire":
			_set_action("fire", false)
	_touch_modes.erase(index)

func _update_move(position: Vector2) -> void:
	var delta := position - _move_origin
	_move_vector = delta.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
	_stick_knob.position = _stick_base.position + Vector2.ONE * JOYSTICK_RADIUS + _move_vector * (JOYSTICK_RADIUS - 19.0) - Vector2.ONE * 19.0
	_set_move_actions(_move_vector)

func _set_move_actions(value: Vector2) -> void:
	_set_action("move_left", value.x < -DEADZONE)
	_set_action("move_right", value.x > DEADZONE)
	_set_action("move_forward", value.y < -DEADZONE)
	_set_action("move_back", value.y > DEADZONE)

func _button_at(position: Vector2) -> String:
	for action in _button_rects:
		var panel: Panel = _button_rects[action].panel
		if Rect2(panel.global_position, panel.size).has_point(position):
			return action
	return ""

func _set_action(action: String, pressed: bool) -> void:
	var was_pressed := bool(_active_actions.get(action, false))
	if was_pressed == pressed:
		return
	_active_actions[action] = pressed
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _pulse_action(action: String) -> void:
	_set_action(action, true)
	await get_tree().create_timer(0.12).timeout
	_set_action(action, false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_release_all_inputs()

func _release_all_inputs() -> void:
	for action in _active_actions:
		if _active_actions[action]:
			Input.action_release(action)
	_active_actions.clear()
	_touch_modes.clear()
	_move_touch = -1
	_look_touch = -1
	_move_vector = Vector2.ZERO

func _exit_tree() -> void:
	_release_all_inputs()
