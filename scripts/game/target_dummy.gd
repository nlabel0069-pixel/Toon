extends RigidBody3D
## Single-body physics target prototype. Damage produces physical knockback and hit feedback.

signal destroyed

@export var max_health: int = 100
@export_range(0.0, 30.0, 0.5) var impact_impulse: float = 5.5

var health: int = 100
var _base_color := Color(0.95, 0.38, 0.16, 1.0)
var _flash_token := 0
var _is_down := false

@onready var visual: MeshInstance3D = $Visual

func _ready() -> void:
	health = max_health
	contact_monitor = true
	max_contacts_reported = 4
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.55
	visual.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = _base_color
	material.roughness = 0.8
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.rim_enabled = true
	material.rim = 0.35
	material.rim_tint = 0.55
	visual.material_override = material
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.2
	marker_mesh.height = 0.4
	$Marker.mesh = marker_mesh
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(1.0, 0.82, 0.25)
	marker_material.emission_enabled = true
	marker_material.emission = Color(0.9, 0.55, 0.08)
	$Marker.material_override = marker_material

func apply_hit(damage: int, hit_origin: Vector3 = Vector3.ZERO, force_scale: float = 1.0) -> void:
	if damage <= 0 or health <= 0 or _is_down:
		return
	health = maxi(0, health - damage)
	var away := global_position - hit_origin
	if away.length_squared() < 0.0001:
		away = -global_basis.z
	away.y = maxf(away.y, 0.16)
	apply_central_impulse(away.normalized() * impact_impulse * clampf(force_scale, 0.25, 3.0))
	apply_torque_impulse(Vector3(randf_range(-1.0, 1.0), randf_range(-0.7, 0.7), randf_range(-1.0, 1.0)) * impact_impulse * 0.16)
	_flash(Color(0.25, 0.95, 0.55) if health == 0 else Color(1.0, 0.88, 0.25))
	if health == 0:
		_is_down = true
		destroyed.emit()
		await get_tree().create_timer(1.4).timeout
		if is_instance_valid(self):
			health = max_health
			_is_down = false
			linear_velocity = Vector3.ZERO
			angular_velocity = Vector3.ZERO
			global_position.y = maxf(global_position.y, 0.78)
			sleeping = false

func _flash(tint: Color) -> void:
	if not is_instance_valid(visual):
		return
	var material := visual.material_override as StandardMaterial3D
	if material == null:
		return
	_flash_token += 1
	var token := _flash_token
	material.albedo_color = tint
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(material) and token == _flash_token:
		material.albedo_color = _base_color
