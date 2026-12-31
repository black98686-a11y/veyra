extends Area3D
## Hidden collectible found with lantern light.

@export var secret_id: String = "secret_1"

func _ready() -> void:
	add_to_group("secrets")

func try_collect(with_lantern_light: bool) -> bool:
	if not with_lantern_light:
		return false
	if has_node("/root/SecretManager"):
		return get_node("/root/SecretManager").collect(secret_id)
	return false
