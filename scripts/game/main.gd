extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/Player.tscn")
const TARGET_SCENE: PackedScene = preload("res://scenes/TargetDummy.tscn")

func _ready() -> void:
	_build_arena()
	var player := PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 0.1, 7)
	add_child(player)
	for point in [Vector3(-5, 0, -7), Vector3(0, 0, -10), Vector3(5, 0, -7)]:
		var target := TARGET_SCENE.instantiate()
		target.position = point
		add_child(target)

func _build_arena() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.10, 0.16, 0.22)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.79, 0.92)
	environment.ambient_light_energy = 0.75
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.25
	add_child(sun)

	_add_box("Floor", Vector3(0, -0.25, -2), Vector3(24, 0.5, 32), Color(0.19, 0.24, 0.29))
	_add_box("BackWall", Vector3(0, 2, -18), Vector3(24, 4, 0.5), Color(0.18, 0.34, 0.43))
	_add_box("LeftWall", Vector3(-12, 2, -2), Vector3(0.5, 4, 32), Color(0.24, 0.39, 0.43))
	_add_box("RightWall", Vector3(12, 2, -2), Vector3(0.5, 4, 32), Color(0.24, 0.39, 0.43))
	_add_box("CoverA", Vector3(-4, 0.7, -2), Vector3(2.4, 1.4, 1.1), Color(0.88, 0.61, 0.22))
	_add_box("CoverB", Vector3(4, 0.7, -5), Vector3(2.4, 1.4, 1.1), Color(0.88, 0.61, 0.22))
	_add_box("CenterBlock", Vector3(0, 1, -12), Vector3(3.2, 2, 1.2), Color(0.31, 0.49, 0.48))

func _add_box(label: String, at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.rim_enabled = true
	material.rim = 0.22
	material.rim_tint = 0.45
	visual.material_override = material
	body.add_child(visual)
	add_child(body)
