extends RigidBody3D
## Thin damage proxy attached to each articulated body segment.

var ragdoll_root: Node

func configure(owner: Node) -> void:
	ragdoll_root = owner

func apply_hit(damage: int, hit_origin: Vector3 = Vector3.ZERO, force_scale: float = 1.0) -> void:
	if is_instance_valid(ragdoll_root) and ragdoll_root.has_method("apply_hit"):
		ragdoll_root.apply_hit(damage, hit_origin, force_scale, self)
