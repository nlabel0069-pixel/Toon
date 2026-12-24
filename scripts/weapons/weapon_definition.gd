extends Resource
class_name WeaponDefinition
## Immutable per-weapon tuning data. Runtime ammo belongs to the weapon instance/controller.

enum WeaponType {
	RANGED,
	MELEE,
	THROWABLE
}

@export var weapon_id: StringName = &"weapon"
@export var display_name: String = "Weapon"
@export var weapon_type: WeaponType = WeaponType.RANGED
@export_range(0, 1000, 1) var damage: int = 25
@export_range(0.01, 10.0, 0.01) var attack_interval: float = 0.25
@export_range(0.1, 500.0, 0.1) var range_meters: float = 3.0
@export_range(0, 500, 1) var magazine_size: int = 0
@export_range(0, 5000, 1) var starting_reserve: int = 0
@export_range(0.0, 10.0, 0.01) var reload_seconds: float = 0.0
@export var viewmodel_scene: PackedScene
@export var projectile_scene: PackedScene
