extends Node
## Runtime state for a ranged weapon. Tuning is supplied by a WeaponDefinition Resource.

const DEFAULT_DEFINITION: WeaponDefinition = preload("res://resources/weapons/cartoon_rifle.tres")

var ammo := 0
var reserve_ammo := 0
var is_reloading := false

var _fire_cooldown := 0.0
var _player_body: CharacterBody3D
var _weapon_camera: Camera3D
var _hud: CanvasLayer
var _definition: WeaponDefinition

func configure(player_body: CharacterBody3D, weapon_camera: Camera3D, hud: CanvasLayer, weapon_definition: WeaponDefinition = null) -> void:
	_player_body = player_body
	_weapon_camera = weapon_camera
	_hud = hud
	_definition = weapon_definition if weapon_definition != null else DEFAULT_DEFINITION
	ammo = _stat_int("magazine_size", 0)
	reserve_ammo = _stat_int("starting_reserve", 0)
	_update_hud()

func tick(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)

func fire() -> void:
	if is_reloading or _fire_cooldown > 0.0:
		return
	if ammo <= 0:
		reload()
		return
	if not is_instance_valid(_player_body) or not is_instance_valid(_weapon_camera):
		push_warning("WeaponController: missing player body or camera.")
		return

	ammo -= 1
	_fire_cooldown = _stat_float("attack_interval", 0.2)
	var origin := _weapon_camera.global_position
	var distance := _stat_float("range_meters", 100.0)
	var endpoint := origin + (-_weapon_camera.global_basis.z * distance)
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint)
	query.exclude = [_player_body.get_rid()]
	var hit := _player_body.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method("apply_hit"):
			collider.apply_hit(_stat_int("damage", 1))
		_weapon_camera.rotation.x = clampf(_weapon_camera.rotation.x - 0.012, deg_to_rad(-82), deg_to_rad(82))
	if is_instance_valid(_hud):
		_hud.show_hit_marker(not hit.is_empty())
	_update_hud()

func reload() -> void:
	var magazine_size := _stat_int("magazine_size", 0)
	if is_reloading or magazine_size <= 0 or ammo >= magazine_size or reserve_ammo <= 0:
		return
	is_reloading = true
	_update_hud()
	await get_tree().create_timer(_stat_float("reload_seconds", 0.0)).timeout
	if not is_inside_tree():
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
	if is_instance_valid(_hud):
		_hud.update_ammo(ammo, reserve_ammo, is_reloading)
