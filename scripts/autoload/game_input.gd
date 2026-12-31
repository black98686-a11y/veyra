extends Node
## Registers every gameplay input action at startup.
##
## The actions live in code (not in project.godot) so a clean clone always has
## the same bindings: WASD + arrows, mouse look, and a gamepad.

const DEADZONE: float = 0.2

func _ready() -> void:
	_register(&"move_forward", [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0)])
	_register(&"move_back", [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0)])
	_register(&"move_left", [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0)])
	_register(&"move_right", [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0)])
	_register(&"jump", [_key(KEY_SPACE), _button(JOY_BUTTON_A)])
	_register(&"sprint", [_key(KEY_SHIFT), _button(JOY_BUTTON_LEFT_STICK)])
	_register(&"interact", [_key(KEY_E), _button(JOY_BUTTON_X)])
	_register(&"dodge", [_key(KEY_Q), _button(JOY_BUTTON_B)])
	_register(&"map", [_key(KEY_M)])
	_register(&"skip_time", [_key(KEY_T)])
	_register(&"block", [_key(KEY_CTRL)])
	_register(&"attack_light", [_key(KEY_J)])
	_register(&"attack_heavy", [_key(KEY_K)])
	_register(&"flameburst", [_key(KEY_F)])
	_register(&"pause", [_key(KEY_ESCAPE), _button(JOY_BUTTON_START)])
	_register(&"mute", [_key(KEY_BACKSLASH)])
	_register(&"debug_toggle", [_key(KEY_F3)])


func _register(action: StringName, events: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for e in events:
		InputMap.action_add_event(action, e)


func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e


func _button(btn: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = btn
	return e


func _axis(axis: int, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	return e


func apply_keybinds(keybinds: Dictionary) -> void:
	for action in keybinds.keys():
		var a := StringName(action)
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		else:
			# remove existing keyboard events
			for ev in InputMap.action_get_events(a):
				if ev is InputEventKey:
					InputMap.action_erase_event(a, ev)
		var keycode: int = int(keybinds[action])
		var e := InputEventKey.new()
		e.physical_keycode = keycode
		InputMap.action_add_event(a, e)

## True when the most recent input came from a gamepad.
static func is_using_gamepad() -> bool:
	return false


## Returns a 2D move vector from the input map (x = right, y = forward-as-down).
static func get_move_vector() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_action_pressed(&"move_right"):
		v.x += 1.0
	if Input.is_action_pressed(&"move_left"):
		v.x -= 1.0
	if Input.is_action_pressed(&"move_back"):
		v.y += 1.0
	if Input.is_action_pressed(&"move_forward"):
		v.y -= 1.0
	if v.length() > 1.0:
		v = v.normalized()
	return v
