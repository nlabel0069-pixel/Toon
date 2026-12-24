extends Node3D
## Runtime-built articulated cartoon ragdoll with limited 6DOF joints and impact-driven activation.

signal destroyed

@export var max_health: int = 100
@export_range(0.0, 40.0, 0.5) var impact_impulse: float = 7.5
@export_range(0.2, 5.0, 0.1) var recovery_delay: float = 1.6

const PART_SCRIPT = preload("res://scripts/game/ragdoll_part.gd")
const BASE_COLOR := Color(0.95, 0.38, 0.16, 1.0)

var health: int = 100
var _parts: Dictionary = {}
var _materials: Array[StandardMaterial3D] = []
var _material_colors: Array[Color] = []
var _rest_positions: Dictionary = {}
var _is_down := false
var _ragdoll_active := false
var _flash_token := 0

func _ready() -> void:
	health = max_health
	_build_body()

func _build_body() -> void:
	# Local centers are measured from the feet; each capsule's long axis is Y.
	_add_part("Torso", Vector3(0, 1.12, 0), 0.27, 0.78, 8.0, Color(0.95, 0.38, 0.16))
	_add_part("Head", Vector3(0, 1.78, 0), 0.23, 0.48, 2.2, Color(1.0, 0.68, 0.38))
	_add_part("UpperArmL", Vector3(-0.37, 1.24, 0), 0.13, 0.48, 1.4, Color(0.95, 0.38, 0.16))
	_add_part("LowerArmL", Vector3(-0.40, 0.84, 0), 0.11, 0.43, 1.0, Color(1.0, 0.68, 0.38))
	_add_part("UpperArmR", Vector3(0.37, 1.24, 0), 0.13, 0.48, 1.4, Color(0.95, 0.38, 0.16))
	_add_part("LowerArmR", Vector3(0.40, 0.84, 0), 0.11, 0.43, 1.0, Color(1.0, 0.68, 0.38))
	_add_part("ThighL", Vector3(-0.15, 0.60, 0), 0.16, 0.58, 2.8, Color(0.16, 0.34, 0.62))
	_add_part("CalfL", Vector3(-0.15, 0.19, 0), 0.13, 0.48, 1.8, Color(0.16, 0.34, 0.62))
	_add_part("ThighR", Vector3(0.15, 0.60, 0), 0.16, 0.58, 2.8, Color(0.16, 0.34, 0.62))
	_add_part("CalfR", Vector3(0.15, 0.19, 0), 0.13, 0.48, 1.8, Color(0.16, 0.34, 0.62))

	_add_joint("Neck", "Torso", "Head", Vector3(0, 1.53, 0), Vector3(35, 45, 35))
	_add_joint("ShoulderL", "Torso", "UpperArmL", Vector3(-0.27, 1.38, 0), Vector3(95, 55, 75))
	_add_joint("ElbowL", "UpperArmL", "LowerArmL", Vector3(-0.39, 1.02, 0), Vector3(12, 8, 8))
	_add_joint("ShoulderR", "Torso", "UpperArmR", Vector3(0.27, 1.38, 0), Vector3(95, 55, 75))
	_add_joint("ElbowR", "UpperArmR", "LowerArmR", Vector3(0.39, 1.02, 0), Vector3(12, 8, 8))
	_add_joint("HipL", "Torso", "ThighL", Vector3(-0.14, 0.76, 0), Vector3(65, 35, 35))
	_add_joint("KneeL", "ThighL", "CalfL", Vector3(-0.15, 0.38, 0), Vector3(8, 5, 5))
	_add_joint("HipR", "Torso", "ThighR", Vector3(0.14, 0.76, 0), Vector3(65, 35, 35))
	_add_joint("KneeR", "ThighR", "CalfR", Vector3(0.15, 0.38, 0), Vector3(8, 5, 5))

func _add_part(part_name: String, local_center: Vector3, radius: float, height: float, body_mass: float, tint: Color) -> void:
	var body := RigidBody3D.new()
	body.name = part_name
	body.position = local_center
	body.mass = body_mass
	body.linear_damp = 1.8
	body.angular_damp = 3.0
	body.continuous_cd = true
	body.can_sleep = false
	body.freeze = true
	body.collision_layer = 1
	body.collision_mask = 1
	body.set_script(PART_SCRIPT)
	for existing_part in _parts.values():
		var other := existing_part as RigidBody3D
		if is_instance_valid(other):
			body.add_collision_exception_with(other)
			other.add_collision_exception_with(body)
	add_child(body)
	body.call("configure", self)

	var shape_node := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = height
	shape_node.shape = shape
	body.add_child(shape_node)

	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.rim_enabled = true
	material.rim = 0.3
	material.rim_tint = 0.55
	visual.material_override = material
	body.add_child(visual)

	_parts[part_name] = body
	_rest_positions[part_name] = local_center
	_materials.append(material)
	_material_colors.append(tint)

func _add_joint(joint_name: String, parent_part: String, child_part: String, anchor: Vector3, angular_limits_degrees: Vector3) -> void:
	var joint := Generic6DOFJoint3D.new()
	joint.name = joint_name
	joint.position = anchor
	joint.node_a = NodePath("../" + parent_part)
	joint.node_b = NodePath("../" + child_part)
	joint.exclude_nodes_from_collision = true
	for axis in ["x", "y", "z"]:
		joint.set("linear_limit_" + axis + "/enabled", true)
		joint.set("linear_limit_" + axis + "/lower_distance", 0.0)
		joint.set("linear_limit_" + axis + "/upper_distance", 0.0)
		joint.set("angular_limit_" + axis + "/enabled", true)
		joint.set("angular_limit_" + axis + "/damping", 2.5)
		joint.set("angular_limit_" + axis + "/softness", 0.7)
	joint.set("angular_limit_x/lower_angle", deg_to_rad(-angular_limits_degrees.x))
	joint.set("angular_limit_x/upper_angle", deg_to_rad(angular_limits_degrees.x))
	joint.set("angular_limit_y/lower_angle", deg_to_rad(-angular_limits_degrees.y))
	joint.set("angular_limit_y/upper_angle", deg_to_rad(angular_limits_degrees.y))
	joint.set("angular_limit_z/lower_angle", deg_to_rad(-angular_limits_degrees.z))
	joint.set("angular_limit_z/upper_angle", deg_to_rad(angular_limits_degrees.z))
	add_child(joint)

func apply_hit(damage: int, hit_origin: Vector3 = Vector3.ZERO, force_scale: float = 1.0, hit_body: RigidBody3D = null) -> void:
	if damage <= 0 or _is_down:
		return
	_set_ragdoll_active(true)
	health = maxi(0, health - damage)
	var body := hit_body if is_instance_valid(hit_body) else _parts.get("Torso") as RigidBody3D
	if is_instance_valid(body):
		var away := body.global_position - hit_origin
		if away.length_squared() < 0.0001:
			away = -body.global_basis.z
		away.y = maxf(away.y, 0.12)
		var impulse := away.normalized() * impact_impulse * clampf(force_scale, 0.25, 3.0)
		body.apply_central_impulse(impulse)
		body.apply_torque_impulse(Vector3(randf_range(-1.0, 1.0), randf_range(-0.7, 0.7), randf_range(-1.0, 1.0)) * impact_impulse * 0.22)
	_flash(Color(0.25, 0.95, 0.55) if health == 0 else Color(1.0, 0.88, 0.25))
	if health == 0:
		_is_down = true
		destroyed.emit()
		_recover_after_delay()

func _recover_after_delay() -> void:
	await get_tree().create_timer(recovery_delay).timeout
	if not is_inside_tree():
		return
	for part_name in _parts:
		var body := _parts[part_name] as RigidBody3D
		if not is_instance_valid(body):
			continue
		body.freeze = true
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.global_transform = global_transform * Transform3D(Basis.IDENTITY, _rest_positions[part_name])
	_ragdoll_active = false
	health = max_health
	_is_down = false

func _set_ragdoll_active(active: bool) -> void:
	if _ragdoll_active == active:
		return
	_ragdoll_active = active
	for body_value in _parts.values():
		var body := body_value as RigidBody3D
		if is_instance_valid(body):
			body.freeze = not active
			if active:
				body.sleeping = false

func _flash(tint: Color) -> void:
	_flash_token += 1
	var token := _flash_token
	for material in _materials:
		material.albedo_color = tint
	await get_tree().create_timer(0.1).timeout
	if token != _flash_token:
		return
	for index in range(_materials.size()):
		if is_instance_valid(_materials[index]):
			_materials[index].albedo_color = _material_colors[index]
