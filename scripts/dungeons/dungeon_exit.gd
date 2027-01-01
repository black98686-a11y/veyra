extends Area3D
## Exit door inside a dungeon: returns the player to the saved return point.

var _player_in: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in = true
		var hud = _hud()
		if hud != null:
			hud.set_prompt("Exit dungeon", true)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in = false
		var hud = _hud()
		if hud != null:
			hud.set_prompt("", false)

func _process(_delta: float) -> void:
	if _player_in and Input.is_action_just_pressed(&"interact"):
		_exit()

func _exit() -> void:
	var hud = _hud()
	if hud != null:
		hud.set_prompt("", false)
	SceneFlow.go_to(SceneFlow.dungeon_return_scene)

func _hud() -> Node:
	var scene = get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("HUD")
