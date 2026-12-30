class_name LanternBearer
extends CharacterBody3D
## Third-person controller for the lantern-bearer: camera-relative movement,
## mouse + gamepad look, sprint, coyote-time jump, and KayKit animation blending.

signal jumped
signal landed
signal respawned

const WALK_SPEED: float = 4.4
const SPRINT_SPEED: float = 7.4
const ACCELERATION: float = 26.0
const AIR_ACCELERATION: float = 9.0
const JUMP_VELOCITY: float = 6.9
const GRAVITY: float = 19.5
const TURN_SPEED: float = 13.0
const STEP_DISTANCE: float = 2.1
const FALL_RESET_Y: float = -14.0

@export var camera_rig_path: NodePath
@export var visual_path: NodePath
@export var model_path: NodePath
@export var lantern_light_path: NodePath

var camera_rig: ThirdPersonCamera
var visual: Node3D
var model: Node3D
var anim: AnimationPlayer
var lantern_light: OmniLight3D

## Gameplay can switch this off (pause menu, cutscenes) without freeing the player.
var input_enabled: bool = true
var spawn_position: Vector3 = Vector3.ZERO

var _current_anim: String = ""
var _step_accum: float = 0.0
var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _jump_anim_timer: float = 0.0
var _land_anim_timer: float = 0.0
var _was_on_floor: bool = true
var _time: float = 0.0
var _lantern_base_energy: float = 1.7


func _ready() -> void:
	camera_rig = get_node_or_null(camera_rig_path) as ThirdPersonCamera
	visual = get_node_or_null(visual_path) as Node3D
	model = get_node_or_null(model_path) as Node3D
	lantern_light = get_node_or_null(lantern_light_path) as OmniLight3D
	spawn_position = global_position
	if model != null:
		_prepare_model()
		anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim != null:
			for anim_name in ["Idle", "Walking_A", "Walking_B", "Running_A", "Running_B", "Jump_Idle"]:
				var full := _anim_name(anim_name)
				if full != "":
					anim.get_animation(full).loop_mode = Animation.LOOP_LINEAR
		_set_anim("Idle", 0.0)
	if camera_rig != null and DisplayServer.get_name() != "headless":
		camera_rig.set_capture_mouse(true)


func _prepare_model() -> void:
	# The KayKit character file also contains weapons and a cape mesh; keep only the body.
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		var n: String = String(mesh_node.name)
		var keep: bool = n.begins_with("Rogue_Arm") or n.begins_with("Rogue_Body") or n.begins_with("Rogue_Head") or n.begins_with("Rogue_Leg")
		mesh_node.visible = keep


func _physics_process(delta: float) -> void:
	_time += delta

	# Gravity.
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = maxf(velocity.y, -0.5)

	# Movement input, relative to the camera yaw.
	var move_input := Vector2.ZERO
	if input_enabled:
		move_input = GameInput.get_move_vector()
	var yaw: float = camera_rig.yaw if camera_rig != null else 0.0
	var direction := Vector3(move_input.x, 0.0, move_input.y).rotated(Vector3.UP, yaw)
	if direction.length() > 1.0:
		direction = direction.normalized()

	var sprinting: bool = input_enabled and Input.is_action_pressed(&"sprint") and move_input.y < -0.05
	var target_speed: float = SPRINT_SPEED if sprinting else WALK_SPEED
	var target_velocity: Vector3 = direction * target_speed
	var accel: float = ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, target_velocity.x, accel * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, accel * delta)

	# Jump with coyote time and input buffering.
	if input_enabled and Input.is_action_just_pressed(&"jump"):
		_jump_buffer = 0.14
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	if is_on_floor():
		_coyote = 0.12
	else:
		_coyote = maxf(_coyote - delta, 0.0)
	if _jump_buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0
		_jump_anim_timer = 0.16
		jumped.emit()
		AudioDirector.play_ui(&"jump", -10.0, randf_range(0.92, 1.08))

	move_and_slide()

	# Landing.
	var on_floor: bool = is_on_floor()
	if on_floor and not _was_on_floor:
		_land_anim_timer = 0.22
		landed.emit()
		AudioDirector.play_ui(&"land", -11.0, randf_range(0.9, 1.05))
	_was_on_floor = on_floor

	# Fell into the sea or off the map: return to the last safe spot.
	if global_position.y < FALL_RESET_Y:
		respawn()

	_update_visual(delta, direction, sprinting, on_floor)


func _update_visual(delta: float, direction: Vector3, sprinting: bool, on_floor: bool) -> void:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	if visual != null and direction.length() > 0.15:
		var target_yaw: float = atan2(-direction.x, -direction.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, 1.0 - exp(-TURN_SPEED * delta))

	_jump_anim_timer = maxf(_jump_anim_timer - delta, 0.0)
	_land_anim_timer = maxf(_land_anim_timer - delta, 0.0)

	if not on_floor:
		_set_anim("Jump_Start" if _jump_anim_timer > 0.0 else "Jump_Idle", 0.1)
	elif _land_anim_timer > 0.0 and horizontal_speed < 1.5:
		_set_anim("Jump_Land", 0.06)
	elif horizontal_speed > 0.5:
		if sprinting and horizontal_speed > WALK_SPEED + 0.6:
			_set_anim("Running_A", 0.16)
		else:
			_set_anim("Walking_A", 0.18)
		# Footsteps on a distance accumulator.
		_step_accum += horizontal_speed * delta
		if _step_accum >= STEP_DISTANCE:
			_step_accum = 0.0
			AudioDirector.play_footstep(-15.0, 1.25 if sprinting else 1.0)
	else:
		_set_anim("Idle", 0.2)

	if lantern_light != null:
		var flicker: float = 0.9 + 0.07 * sin(_time * 9.7) + 0.04 * sin(_time * 21.3 + 0.7)
		lantern_light.light_energy = _lantern_base_energy * flicker


## Brightens the carried lantern after dark.
func set_lantern_for_night(night_factor: float) -> void:
	_lantern_base_energy = lerpf(1.1, 2.6, clampf(night_factor, 0.0, 1.0))


## Returns to the spawn point (used when falling off the island).
func respawn() -> void:
	velocity = Vector3.ZERO
	global_position = spawn_position + Vector3(0.0, 0.4, 0.0)
	if camera_rig != null:
		camera_rig.global_position = global_position + Vector3(0.0, camera_rig.follow_height, 0.0)
	respawned.emit()


## Smoothly turns the character model to face a direction (e.g. towards the beacon).
func face_direction(dir: Vector3) -> void:
	if visual != null and dir.length() > 0.01:
		visual.rotation.y = atan2(-dir.x, -dir.z)


func _set_anim(wanted: String, blend: float) -> void:
	if anim == null or wanted == _current_anim:
		return
	var full := _anim_name(wanted)
	if full == "":
		return
	anim.play(full, blend)
	_current_anim = wanted


func _anim_name(base_name: String) -> String:
	if anim == null:
		return ""
	if anim.has_animation(base_name):
		return base_name
	var prefixed: String = "default/" + base_name
	if anim.has_animation(prefixed):
		return prefixed
	return ""
