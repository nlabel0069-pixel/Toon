extends Node
## Owns the available loadout and active weapon definition.

signal weapon_changed(definition: WeaponDefinition)

const RIFLE: WeaponDefinition = preload("res://resources/weapons/cartoon_rifle.tres")
const BAT: WeaponDefinition = preload("res://resources/weapons/baseball_bat.tres")
const BRICK: WeaponDefinition = preload("res://resources/weapons/brick.tres")

var _slots: Array[WeaponDefinition] = []
var _active_index := 0

func _ready() -> void:
	_slots = [RIFLE, BAT, BRICK]
	weapon_changed.emit(get_active_definition())

func select_slot(index: int) -> void:
	if index < 0 or index >= _slots.size() or index == _active_index:
		return
	_active_index = index
	weapon_changed.emit(get_active_definition())

func get_active_definition() -> WeaponDefinition:
	if _slots.is_empty():
		return RIFLE
	return _slots[_active_index]

func get_active_index() -> int:
	return _active_index

func get_slot_count() -> int:
	return _slots.size()
