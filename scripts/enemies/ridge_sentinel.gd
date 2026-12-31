class_name RidgeSentinel
extends Enemy
## Guards and blocks.

var _guard_pos: Vector3

func _ready() -> void:
	super._ready()
	max_health = 60.0
	health = max_health
	move_speed = 2.0
	sight_range = 10.0
	attack_range = 2.5
	state = "idle"
	_guard_pos = global_position

func take_damage(amount: float, source: Node = null) -> void:
	if state == "attack" or state == "chase":
		amount *= 0.4
	super.take_damage(amount, source)

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	# Guard: only engage within a short leash; retreat if player far.
	if dist > sight_range * 1.2:
		state = "idle"
		# Return to guard post.
		var dir := (_guard_pos - global_position)
		if dir.length() > 0.5:
			velocity = dir.normalized() * move_speed
			move_and_slide()
		return
	super._physics_process(delta)
