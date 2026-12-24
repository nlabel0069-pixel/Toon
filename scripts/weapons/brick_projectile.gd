extends RigidBody3D
## Lightweight thrown brick. Applies damage once on first valid impact.

@export var damage := 75
var _spent := false

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)

func launch(direction: Vector3, impulse: float = 18.0) -> void:
	apply_central_impulse(direction.normalized() * impulse)

func _on_body_entered(body: Node) -> void:
	if _spent:
		return
	_spent = true
	if body.has_method("apply_hit"):
		body.apply_hit(damage, global_position, 1.8)
	elif body.has_method("apply_damage"):
		body.apply_damage(damage)
	queue_free()
