class_name ShoreCrawler
extends Enemy
## Charges at the player.

func _ready() -> void:
	super._ready()
	max_health = 30.0
	health = max_health
	move_speed = 5.0
	sight_range = 12.0
	attack_range = 1.5
	state = "idle"
