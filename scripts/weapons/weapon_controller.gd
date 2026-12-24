extends Node
## Runtime weapon state. Definitions are shared Resources; ammo is kept per weapon id.

signal attack_started(weapon_type: int)

const DEFAULT_DEFINITION: WeaponDefinition = preload("res://resources/weapons/cartoon_rifle.tres")

var ammo := 0
var reserve_ammo := 0
var is_reloading := false

var _fire_cooldown := 0.0
var _reload_token := 0
var _player_body: CharacterBody3D
var _weapon_camera: Camera3D
var _hud: CanvasLayer
var _definition: WeaponDefinition
var _ammo_by_weapon: Dictionary = {}

func configure(player_body: CharacterBody3D, weapon_camera: Camera3D, hud: CanvasLayer, weapon_definition: WeaponDefinition = null) -> void:
	_player_body = player_body
	_weapon_camera = weapon_camera
	_hud = hud
	equip_definition(weapon_definition if weapon_definition != null else DEFAULT_DEFINITION)

func equip_definition(next_definition: WeaponDefinition) -> void:
	if next_definition == null:
		push_warning("WeaponController: cannot equip an empty definition.")
		return
	if is_instance_valid(_definition):
		_ammo_by_weapon[_definition.weapon_id] = [ammo, reserve_ammo]
	_reload_token += 1
	_definition = next_definition
	is_reloading = false
	if _ammo_by_weapon.has(_definition.weapon_id):
		var saved: Array = _ammo_by_weapon[_definition.weapon_id]
		ammo = int(saved[0])
		reserve_ammo = int(saved[1])
	else:
		ammo = _stat_int("magazine_size", 0)
		reserve_ammo = _stat_int("starting_reserve", 0)
	_update_hud()

func tick(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)

func fire() -> void:
	if is_reloading or _fire_cooldown > 0.0:
		return
	if not is_instance_valid(_player_body) or not is_instance_valid(_weapon_camera):
		push_warning("WeaponController: missing player body or camera.")
		return
	match int(_definition.weapon_type):
		WeaponDefinition.WeaponType.RANGED:
			_fire_ranged()
		WeaponDefinition.WeaponType.MELEE:
			_fire_melee()
		WeaponDefinition.WeaponType.THROWABLE:
			_throw_projectile()

func _fire_ranged() -> void:
	if ammo <= 0:
		reload()
		return
	ammo -= 1
	_fire_cooldown = _stat_float("attack_interval", 0.2)
	_raycast_hit(_stat_float("range_meters", 100.0), _stat_int("damage", 1))
	attack_started.emit(int(_definition.weapon_type))
	_update_hud()

func _fire_melee() -> void:
	_fire_cooldown = _stat_float("attack_interval", 0.6)
	_raycast_hit(_stat_float("range_meters", 2.8), _stat_int("damage", 30))
	attack_started.emit(int(_definition.weapon_type))
	_update_hud()

func _throw_projectile() -> void:
	# Validate every dependency before touching ammunition. A failed throw must be free.
	if not is_instance_valid(_definition):
		push_warning("WeaponController: no active weapon definition.")
		return
	var projectile_scene: PackedScene = _definition.projectile_scene
	if projectile_scene == null:
		push_warning("WeaponController: throwable has no projectile scene.")
		return
	var world := _player_body.get_tree().current_scene
	if world == null:
		push_warning("WeaponController: no active world to receive the projectile.")
		return
	if ammo <= 0 and reserve_ammo <= 0:
		_update_hud()
		return

	var projectile := projectile_scene.instantiate()
	if projectile == null or not projectile.has_method("launch"):
		if is_instance_valid(projectile):
			projectile.queue_free()
		push_warning("WeaponController: projectile scene must provide launch(direction).")
		return

	world.add_child(projectile)
	if projectile is Node3D:
		projectile.global_position = _weapon_camera.global_position + (-_weapon_camera.global_basis.z * 0.8) + (_weapon_camera.global_basis.x * 0.22) + (_weapon_camera.global_basis.y * -0.18)
	else:
		projectile.queue_free()
		push_warning("WeaponController: projectile root must be a Node3D.")
		return
	projectile.launch(-_weapon_camera.global_basis.z)
	attack_started.emit(int(_definition.weapon_type))

	if ammo > 0:
		ammo -= 1
	else:
		reserve_ammo -= 1
	_fire_cooldown = _stat_float("attack_interval", 0.9)
	_update_hud()

func _raycast_hit(distance: float, damage: int) -> void:
	var origin := _weapon_camera.global_position
	var endpoint := origin + (-_weapon_camera.global_basis.z * distance)
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint)
	query.exclude = [_player_body.get_rid()]
	var hit := _player_body.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider != null:
			if collider.has_method("apply_hit"):
				collider.apply_hit(damage, origin, 1.0)
			elif collider.has_method("apply_damage"):
				collider.apply_damage(damage)
	if is_instance_valid(_hud):
		_hud.show_hit_marker(not hit.is_empty())

func reload() -> void:
	var magazine_size := _stat_int("magazine_size", 0)
	if is_reloading or magazine_size <= 0 or ammo >= magazine_size or reserve_ammo <= 0:
		return
	is_reloading = true
	_reload_token += 1
	var active_reload_token := _reload_token
	_update_hud()
	await get_tree().create_timer(_stat_float("reload_seconds", 0.0)).timeout
	if not is_inside_tree() or active_reload_token != _reload_token:
		return
	var needed := magazine_size - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	is_reloading = false
	_update_hud()

func _stat_int(property_name: StringName, fallback: int) -> int:
	if not is_instance_valid(_definition):
		return fallback
	return int(_definition.get(property_name))

func _stat_float(property_name: StringName, fallback: float) -> float:
	if not is_instance_valid(_definition):
		return fallback
	return float(_definition.get(property_name))

func _update_hud() -> void:
	if not is_instance_valid(_hud):
		return
	_hud.update_ammo(ammo, reserve_ammo, is_reloading)
	_hud.update_weapon_name(_definition.display_name if is_instance_valid(_definition) else "BRAK BRONI")
