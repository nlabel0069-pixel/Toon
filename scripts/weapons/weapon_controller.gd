extends Node
## Owns the active ranged weapon state and firing lifecycle.
## Kept separate from player locomotion so melee and throwable weapons can be added independently.

const MAGAZINE_SIZE := 24
const FIRE_INTERVAL := 0.115
const RELOAD_SECONDS := 1.35
const HIT_DISTANCE := 100.0
const DAMAGE := 34

var ammo := MAGAZINE_SIZE
var reserve_ammo := 120
var is_reloading := false

var _fire_cooldown := 0.0
var _player_body: CharacterBody3D
var _weapon_camera: Camera3D
var _hud: CanvasLayer

func configure(player_body: CharacterBody3D, weapon_camera: Camera3D, hud: CanvasLayer) -> void:
	_player_body = player_body
	_weapon_camera = weapon_camera
	_hud = hud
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
	_fire_cooldown = FIRE_INTERVAL
	var origin := _weapon_camera.global_position
	var endpoint := origin + (-_weapon_camera.global_basis.z * HIT_DISTANCE)
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint)
	query.exclude = [_player_body.get_rid()]
	var hit := _player_body.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method("apply_hit"):
			collider.apply_hit(DAMAGE)
		_weapon_camera.rotation.x = clampf(_weapon_camera.rotation.x - 0.012, deg_to_rad(-82), deg_to_rad(82))
	if is_instance_valid(_hud):
		_hud.show_hit_marker(not hit.is_empty())
	_update_hud()

func reload() -> void:
	if is_reloading or ammo == MAGAZINE_SIZE or reserve_ammo <= 0:
		return
	is_reloading = true
	_update_hud()
	await get_tree().create_timer(RELOAD_SECONDS).timeout
	if not is_inside_tree():
		return
	var needed := MAGAZINE_SIZE - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	is_reloading = false
	_update_hud()

func _update_hud() -> void:
	if is_instance_valid(_hud):
		_hud.update_ammo(ammo, reserve_ammo, is_reloading)
