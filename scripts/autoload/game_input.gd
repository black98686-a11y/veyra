extends Node
## Registers every gameplay input action at startup.
##
## The actions live in code (not in project.godot) so a clean clone always has
## the same bindings: WASD + arrows, mouse look, and an Xbox-style gamepad.

const DEADZONE: float = 0.22


func _enter_tree() -> void:
	_register(&"move_forward", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_register(&"move_back", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_register(&"move_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_register(&"move_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)])

	_register(&"jump", [_key(KEY_SPACE), _button(JOY_BUTTON_A)])
	_register(&"sprint", [_key(KEY_SHIFT), _button(JOY_BUTTON_RIGHT_SHOULDER), _button(JOY_BUTTON_LEFT_STICK)])
	_register(&"interact", [_key(KEY_E), _key(KEY_F), _button(JOY_BUTTON_X)])
	_register(&"dodge", [_key(KEY_Q), _button(JOY_BUTTON_B)])

	_register(&"attack_light", [_mouse(MOUSE_BUTTON_LEFT), _button(JOY_BUTTON_X)])
	_register(&"attack_heavy", [_mouse(MOUSE_BUTTON_RIGHT), _button(JOY_BUTTON_Y)])
	_register(&"block", [_key(KEY_B), _button(JOY_BUTTON_LEFT_SHOULDER)])
	_register(&"flameburst", [_key(KEY_R), _button(JOY_BUTTON_RIGHT_SHOULDER)])

	_register(&"look_left", [_axis(JOY_AXIS_RIGHT_X, -1.0)])
	_register(&"look_right", [_axis(JOY_AXIS_RIGHT_X, 1.0)])
	_register(&"look_up", [_axis(JOY_AXIS_RIGHT_Y, -1.0)])
	_register(&"look_down", [_axis(JOY_AXIS_RIGHT_Y, 1.0)])

	_register(&"skip_time", [_key(KEY_T), _button(JOY_BUTTON_BACK)])
	_register(&"pause", [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)])


## Returns the movement stick / WASD vector. X = strafe right, Y = back (up is -1).
func get_move_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back", DEADZONE)


## Returns the right-stick look vector. X = turn right, Y = look down.
func get_look_vector() -> Vector2:
	return Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down", DEADZONE)


## True when the player is using a gamepad right now (used for button hints).
func is_using_gamepad() -> bool:
	var pads: PackedInt32Array = Input.get_connected_joypads()
	for pad in pads:
		if Input.get_joy_axis(pad, JOY_AXIS_LEFT_X) != 0.0 or Input.get_joy_axis(pad, JOY_AXIS_RIGHT_X) != 0.0:
			return true
	return false


func _register(action: StringName, events: Array[InputEvent]) -> void:
	if InputMap.has_action(action):
		InputMap.action_erase_events(action)
	else:
		InputMap.add_action(action, DEADZONE)
	for event in events:
		InputMap.action_add_event(action, event)


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	return event


func _mouse(button_index: MouseButton) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button_index
	return event


func _button(button_index: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	return event


func _axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	return event
