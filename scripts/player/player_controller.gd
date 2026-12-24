extends CharacterBody3D

const HUD_SCRIPT = preload("res://scripts/ui/combat_hud.gd")
const WALK_SPEED := 6.2
const JUMP_VELOCITY := 4.8
const MOUSE_SENSITIVITY := 0.0019
const MAGAZINE_SIZE := 24
const FIRE_INTERVAL := 0.115
const RELOAD_SECONDS := 1.35
const HIT_DISTANCE := 100.0
const DAMAGE := 34

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var ammo := MAGAZINE_SIZE
var reserve_ammo := 120
var health := 100
var is_reloading := false
var _fire_cooldown := 0.0
var _hud: CanvasLayer

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_hud = HUD_SCRIPT.new()
	add_child(_hud)
	_build_weapon_viewmodel()
	_update_hud()

func _physics_process(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)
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
		_fire()
	if Input.is_action_just_pressed("reload"):
		_reload()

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

func _fire() -> void:
	if is_reloading or _fire_cooldown > 0.0:
		return
	if ammo <= 0:
		_reload()
		return
	ammo -= 1
	_fire_cooldown = FIRE_INTERVAL
	var origin := camera.global_position
	var endpoint := origin + (-camera.global_basis.z * HIT_DISTANCE)
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method("apply_hit"):
			collider.apply_hit(DAMAGE)
		camera.rotation.x = clampf(camera.rotation.x - 0.012, deg_to_rad(-82), deg_to_rad(82))
	_hud.show_hit_marker(not hit.is_empty())
	_update_hud()

func _reload() -> void:
	if is_reloading or ammo == MAGAZINE_SIZE or reserve_ammo <= 0:
		return
	is_reloading = true
	_update_hud()
	await get_tree().create_timer(RELOAD_SECONDS).timeout
	var needed := MAGAZINE_SIZE - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	is_reloading = false
	_update_hud()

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

func _update_hud() -> void:
	if is_instance_valid(_hud):
		_hud.update_status(health, ammo, reserve_ammo, is_reloading)
