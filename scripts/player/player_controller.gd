extends CharacterBody3D

const HUD_SCRIPT = preload("res://scripts/ui/combat_hud.gd")
const WEAPON_CONTROLLER_SCRIPT = preload("res://scripts/weapons/weapon_controller.gd")
const INVENTORY_SCRIPT = preload("res://scripts/weapons/weapon_inventory.gd")
const WALK_SPEED := 6.2
const JUMP_VELOCITY := 4.8
const MOUSE_SENSITIVITY := 0.0019

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var health := 100
var _hud: CanvasLayer
var _weapon_controller: Node
var _inventory: Node

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_hud = HUD_SCRIPT.new()
	add_child(_hud)
	_inventory = INVENTORY_SCRIPT.new()
	_inventory.name = "WeaponInventory"
	add_child(_inventory)
	_weapon_controller = WEAPON_CONTROLLER_SCRIPT.new()
	_weapon_controller.name = "WeaponController"
	add_child(_weapon_controller)
	_weapon_controller.configure(self, camera, _hud, _inventory.get_active_definition())
	_inventory.weapon_changed.connect(_on_weapon_changed)
	_hud.update_health(health)
	_hud.update_weapon_slot(1, _inventory.get_slot_count())
	_build_weapon_viewmodel()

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

func _build_weapon_viewmodel() -> void:
	var weapon := MeshInstance3D.new()
	weapon.name = "CartoonRiflePlaceholder"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.16, 0.19, 0.72)
	weapon.mesh = mesh
	weapon.position = Vector3(0.32, -0.28, -0.58)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.13, 0.19, 0.24)
	material.metallic = 0.22
	material.roughness = 0.58
	weapon.material_override = material
	camera.add_child(weapon)
