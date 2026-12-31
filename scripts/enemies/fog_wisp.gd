class_name FogWisp
extends Enemy
## Circles and fires from range.

func _ready() -> void:
	super._ready()
	max_health = 20.0
	health = max_health
	move_speed = 4.0
	sight_range = 18.0
	attack_range = 8.0
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	match state:
		"idle":
			if dist < sight_range:
				state = "chase"
		"chase":
			if dist < 4.0:
				state = "retreat"
			elif dist < attack_range:
				state = "attack"
			elif dist > sight_range * 1.5:
				state = "idle"
			else:
				var dir := (target.global_position - global_position).normalized()
				var perpendicular := Vector3(-dir.z, 0, dir.x)
				velocity = (dir * 0.3 + perpendicular * 0.7) * move_speed
				move_and_slide()
		"attack":
			if dist > attack_range * 1.2:
				state = "chase"
			else:
				if target.has_method("take_damage"):
					target.take_damage(5.0 * delta, self)
		"hit":
			state = "chase"
		"retreat":
			var dir := (global_position - target.global_position).normalized()
			velocity = dir * move_speed
			move_and_slide()
			if dist > sight_range * 0.8:
				state = "chase"
