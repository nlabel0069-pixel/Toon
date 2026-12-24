extends StaticBody3D

signal destroyed

@export var max_health: int = 100
var health: int = 100
var _base_color := Color(0.95, 0.38, 0.16, 1)

func _ready() -> void:
	health = max_health
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.55
	$Visual.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = _base_color
	material.roughness = 0.8
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.rim_enabled = true
	material.rim = 0.35
	material.rim_tint = 0.55
	$Visual.material_override = material
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.2
	marker_mesh.height = 0.4
	$Marker.mesh = marker_mesh
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(1.0, 0.82, 0.25)
	marker_material.emission_enabled = true
	marker_material.emission = Color(0.9, 0.55, 0.08)
	$Marker.material_override = marker_material

func apply_hit(damage: int) -> void:
	health -= damage
	if health <= 0:
		destroyed.emit()
		health = max_health
		_flash(Color(0.25, 0.95, 0.55))
	else:
		_flash(Color(1.0, 0.88, 0.25))

func _flash(tint: Color) -> void:
	var material := $Visual.material_override as StandardMaterial3D
	if material:
		material.albedo_color = tint
		await get_tree().create_timer(0.09).timeout
		if is_instance_valid(material):
			material.albedo_color = _base_color
