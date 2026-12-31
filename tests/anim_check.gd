extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var ps := load("res://scenes/player/player.tscn")
	var player = ps.instantiate()
	get_tree().root.call_deferred("add_child", player)
	await get_tree().process_frame
	await get_tree().process_frame

	var states := []
	player.input_enabled = false
	player.global_position = Vector3(0, 1, 0)
	player.velocity = Vector3.ZERO
	player._physics_process(0.016)
	await get_tree().process_frame
	print("on_floor after idle: ", player.is_on_floor())
	states.append(_current_state(player))
	player.velocity = Vector3(5.0, 0.0, 0.0)
	player._physics_process(0.016)
	await get_tree().process_frame
	states.append(_current_state(player))
	player.velocity = Vector3(0.0, 5.0, 0.0)
	player._jump_anim_timer = 0.1
	player._physics_process(0.016)
	await get_tree().process_frame
	states.append(_current_state(player))

	print("[anim_state_check] states: ", states)
	if states[0] != states[1] or states[1] != states[2]:
		print("[anim_state_check] PASS")
	else:
		print("[anim_state_check] FAIL")
	get_tree().quit()

func _current_state(player) -> String:
	if player.anim_tree == null:
		return "<no tree>"
	var pb = player.anim_tree.get("parameters/playback")
	if pb == null:
		return "<no playback>"
	return pb.get_current_node()
