class_name RidgeSentinel
extends Enemy
## Guards and blocks.

func _ready() -> void:
	super._ready()
	max_health = 60.0
	health = max_health
	move_speed = 2.0
	sight_range = 10.0
	attack_range = 2.5
	state = "idle"

func take_damage(amount: float, source: Node = null) -> void:
	if state == "attack":
		amount *= 0.5
	super.take_damage(amount, source)
