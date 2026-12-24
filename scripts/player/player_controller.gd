extends CharacterBody3D

const HUD_SCRIPT = preload("res://scripts/ui/combat_hud.gd")
const WEAPON_CONTROLLER_SCRIPT = preload("res://scripts/weapons/weapon_controller.gd")
const INVENTORY_SCRIPT = preload("res://scripts/weapons/weapon_inventory.gd")
const MOBILE_CONTROLS_SCRIPT = preload("res://scripts/player/mobile_touch_controls.gd")
const WALK_SPEED := 6.2
const JUMP_VELOCITY := 4.8
const MOUSE_SENSITIVITY := 0.0019

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var health := 100
var _hud: CanvasLayer
var _weapon_controller: Node
var _inventory: Node
var _mobile_controls: Node
var _viewmodel: MeshInstance3D
var _viewmodel_tween: Tween
var _viewmodel_rest_position := Vector3.ZERO
var _viewmodel_rest_rotation := Vector3.ZERO

func _ready() -> void:
	# Browsers require a real user gesture before pointer lock can be requested.
	# Capture is requested on the first left click in _unhandled_input().
	_hud = HUD_SCRIPT.new()
	add_child(_hud)
	_inventory = INVENTORY_SCRIPT.new()
	_inventory.name = "WeaponInventory"
	add_child(_inventory)
	_weapon_controller = WEAPON_CONTROLLER_SCRIPT.new()
	_weapon_controller.name = "WeaponController"
	add_child(_weapon_controller)
	_weapon_controller.configure(self, camera, _hud, _inventory.get_active_definition())
	_weapon_controller.attack_started.connect(_animate_weapon)
	_inventory.weapon_changed.connect(_on_weapon_changed)
	_hud.update_health(health)
	_hud.update_weapon_slot(1, _inventory.get_slot_count())
	_build_weapon_viewmodel()
	_mobile_controls = MOBILE_CONTROLS_SCRIPT.new()
	_mobile_controls.name = "MobileTouchControls"
	_mobile_controls.configure(self, head, camera)
	add_child(_mobile_controls)

func _physics_process(delta: float) -> void:
	_weapon_controller.tick(delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	if direction.length_squared() > 0.0001:
		velocity.x = direction.x * WALK_SPEED
		velocity.z = direction.z * WALK_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 5.0 * delta)
	move_and_slide()

	if Input.is_action_just_pressed("fire"):
		_weapon_controller.fire()
	if Input.is_action_just_pressed("reload"):
		_weapon_controller.reload()
	for slot in range(3):
		if Input.is_action_just_pressed("weapon_slot_%d" % [slot + 1]):
			_inventory.select_slot(slot)
			_hud.update_weapon_slot(slot + 1, _inventory.get_slot_count())

func _on_weapon_changed(definition: WeaponDefinition) -> void:
	_weapon_controller.equip_definition(definition)
	_build_weapon_viewmodel(definition)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		head.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-82), deg_to_rad(82))
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func apply_damage(amount: int) -> void:
	if amount <= 0 or health <= 0:
		return
	health = maxi(0, health - amount)
	if is_instance_valid(_hud):
		_hud.update_health(health)

func _build_weapon_viewmodel(definition: WeaponDefinition = null) -> void:
	var previous := camera.get_node_or_null("WeaponViewmodel")
	if previous != null:
		previous.queue_free()
	if is_instance_valid(_viewmodel_tween):
		_viewmodel_tween.kill()
	_viewmodel = null
	var weapon := MeshInstance3D.new()
	weapon.name = "WeaponViewmodel"
	var material := StandardMaterial3D.new()
	material.roughness = 0.62
	if definition == null or definition.weapon_type == WeaponDefinition.WeaponType.RANGED:
		var rifle := BoxMesh.new()
		rifle.size = Vector3(0.16, 0.19, 0.72)
		weapon.mesh = rifle
		weapon.position = Vector3(0.32, -0.28, -0.58)
		material.albedo_color = Color(0.13, 0.19, 0.24)
		material.metallic = 0.22
	elif definition.weapon_type == WeaponDefinition.WeaponType.MELEE:
		var bat := CylinderMesh.new()
		bat.top_radius = 0.045
		bat.bottom_radius = 0.075
		bat.height = 0.82
		weapon.mesh = bat
		weapon.position = Vector3(0.34, -0.25, -0.62)
		weapon.rotation_degrees = Vector3(12, 0, -38)
		material.albedo_color = Color(0.48, 0.25, 0.11)
	else:
		var brick_mesh := BoxMesh.new()
		brick_mesh.size = Vector3(0.25, 0.14, 0.38)
		weapon.mesh = brick_mesh
		weapon.position = Vector3(0.32, -0.28, -0.55)
		weapon.rotation_degrees = Vector3(8, 12, -8)
		material.albedo_color = Color(0.62, 0.24, 0.16)
	weapon.material_override = material
	camera.add_child(weapon)
	_viewmodel = weapon
	_viewmodel_rest_position = weapon.position
	_viewmodel_rest_rotation = weapon.rotation

func _animate_weapon(weapon_type: int) -> void:
	if not is_instance_valid(_viewmodel):
		return
	if is_instance_valid(_viewmodel_tween):
		_viewmodel_tween.kill()
	_viewmodel.position = _viewmodel_rest_position
	_viewmodel.rotation = _viewmodel_rest_rotation
	_viewmodel_tween = create_tween()
	_viewmodel_tween.set_trans(Tween.TRANS_BACK)
	_viewmodel_tween.set_ease(Tween.EASE_OUT)
	match weapon_type:
		WeaponDefinition.WeaponType.RANGED:
			_viewmodel_tween.tween_property(_viewmodel, "position", _viewmodel_rest_position + Vector3(0, 0.015, 0.10), 0.055)
			_viewmodel_tween.tween_property(_viewmodel, "position", _viewmodel_rest_position, 0.13).set_trans(Tween.TRANS_SINE)
		WeaponDefinition.WeaponType.MELEE:
			_viewmodel_tween.tween_property(_viewmodel, "rotation", _viewmodel_rest_rotation + Vector3(deg_to_rad(-48), 0, deg_to_rad(24)), 0.12)
			_viewmodel_tween.tween_property(_viewmodel, "rotation", _viewmodel_rest_rotation, 0.20).set_trans(Tween.TRANS_ELASTIC)
		WeaponDefinition.WeaponType.THROWABLE:
			_viewmodel_tween.tween_property(_viewmodel, "position", _viewmodel_rest_position + Vector3(0, -0.10, 0.16), 0.08)
			_viewmodel_tween.tween_property(_viewmodel, "position", _viewmodel_rest_position, 0.18).set_trans(Tween.TRANS_SINE)
