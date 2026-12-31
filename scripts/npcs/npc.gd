extends CharacterBody3D
## Base NPC: walks a route, looks at player, talks when near.

class_name VeyraNpc

@export var npc_id: String = ""
@export var npc_name: String = "Villager"
@export var role: String = "Villager"
@export var dialogue_start: String = "start"
@export var route: Array[Vector3] = []
@export var walk_speed: float = 1.2

var _route_index: int = 0
var _wait_timer: float = 0.0
var _player: Node3D = null

func _ready() -> void:
	add_to_group("npcs")

func _physics_process(delta: float) -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null:
		var dist := global_position.distance_to(_player.global_position)
		if dist < 3.0:
			var dir := (_player.global_position - global_position)
			dir.y = 0
			if dir.length() > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-6.0 * delta))
			velocity = Vector3.ZERO
			if Input.is_action_just_pressed(&"interact"):
				DialogueManager.start_dialogue(npc_id, dialogue_start)
			move_and_slide()
			return
	if route.size() > 1:
		var target := route[_route_index]
		var dir := target - global_position
		dir.y = 0
		if dir.length() < 0.5:
			_route_index = (_route_index + 1) % route.size()
			_wait_timer = 1.0
		else:
			if _wait_timer > 0:
				_wait_timer -= delta
			else:
				velocity = dir.normalized() * walk_speed
				rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-4.0 * delta))
	move_and_slide()
