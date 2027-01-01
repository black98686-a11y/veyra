extends Area3D
## Simple dungeon hazard: damages the player on contact.

var damage: float = 6.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(5.0)
