extends CharacterBody3D
class_name LanternBearer
## Third-person controller for the lantern-bearer: camera-relative movement,
## mouse + gamepad look, sprint with stamina, dodge roll, coyote-time jump,
## step-up, slope handling and KayKit animation blending.

signal jumped
signal landed
signal respawned
signal dodged

const WALK_SPEED: float = 4.4
const SPRINT_SPEED: float = 7.4
const ACCEL_WALK: float = 18.0
const ACCEL_SPRINT: float = 22.0
const DECEL: float = 28.0
const AIR_ACCEL: float = 9.0
const JUMP_VELOCITY: float = 6.9
const GRAVITY: float = 19.5
const TURN_SPEED: float = 13.0
const STEP_DISTANCE: float = 2.1
const FALL_RESET_Y: float = -14.0
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN: float = 25.0
const STAMINA_REGEN: float = 15.0
const DODGE_COOLDOWN: float = 1.0
const DODGE_DURATION: float = 0.4
const DODGE_SPEED: float = 9.0
const I_FRAMES: float = 0.3
const STEP_UP_HEIGHT: float = 0.5

@export var camera_rig_path: NodePath
@export var visual_path: NodePath
@export var model_path: NodePath
@export var lantern_light_path: NodePath

var camera_rig: ThirdPersonCamera
var visual: Node3D
var model: Node3D
var anim: AnimationPlayer
var anim_tree: AnimationTree
var lantern_light: OmniLight3D
var lantern_pivot: Node3D

## Gameplay can switch this off (pause menu, cutscenes) without freeing the player.
var input_enabled: bool = true
var spawn_position: Vector3 = Vector3.ZERO

var stamina: float = MAX_STAMINA
var is_dodging: bool = false
var dodge_timer: float = 0.0
var dodge_cooldown: float = 0.0
var i_frames: float = 0.0

var _current_anim: String = ""
var _step_accum: float = 0.0
var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _jump_anim_timer: float = 0.0
var _land_anim_timer: float = 0.0
var _was_on_floor: bool = true
var _time: float = 0.0
var _lantern_base_energy: float = 1.7
var _lantern_swing: float = 0.0
var _dodge_dir: Vector3 = Vector3.ZERO


func _ready() -> void:
	camera_rig = get_node_or_null(camera_rig_path) as ThirdPersonCamera
	visual = get_node_or_null(visual_path) as Node3D
	model = get_node_or_null(model_path) as Node3D
	lantern_light = get_node_or_null(lantern_light_path) as OmniLight3D
	if visual != null:
		lantern_pivot = visual.get_node_or_null("LanternPivot") as Node3D
	spawn_position = global_position
	if model != null:
		_prepare_model()
		anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim != null:
			anim_tree = AnimationTree.new()
			anim_tree.name = "AnimationTree"
			anim_tree.anim_player = anim.get_path()
			var sm := AnimationNodeStateMachine.new()
			anim_tree.tree_root = sm
			anim_tree.active = false
			model.add_child(anim_tree)
			for anim_name in ["Idle", "Walking_A", "Walking_B", "Running_A", "Running_B", "Jump_Idle", "Dodge_Forward", "Jump_Start", "Jump_Land"]:
				var full := _anim_name(anim_name)
				if full != "":
					anim.get_animation(full).loop_mode = Animation.LOOP_LINEAR if anim_name in ["Idle", "Walking_A", "Walking_B", "Running_A", "Running_B"] else Animation.LOOP_NONE
		_set_anim("Idle", 0.0)
	if camera_rig != null and DisplayServer.get_name() != "headless":
		camera_rig.set_capture_mouse(true)


func _prepare_model() -> void:
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		var n: String = String(mesh_node.name)
		var keep: bool = n.begins_with("Rogue_Arm") or n.begins_with("Rogue_Body") or n.begins_with("Rogue_Head") or n.begins_with("Rogue_Leg")
		mesh_node.visible = keep


func _physics_process(delta: float) -> void:
	_time += delta
	dodge_cooldown = maxf(dodge_cooldown - delta, 0.0)
	i_frames = maxf(i_frames - delta, 0.0)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = maxf(velocity.y, -0.5)

	var move_input := Vector2.ZERO
	if input_enabled and not is_dodging:
		move_input = GameInput.get_move_vector()
	var yaw: float = camera_rig.yaw if camera_rig != null else 0.0
	var direction := Vector3(move_input.x, 0.0, move_input.y).rotated(Vector3.UP, yaw)
	if direction.length() > 1.0:
		direction = direction.normalized()

	if input_enabled and not is_dodging and dodge_cooldown <= 0.0 and Input.is_action_just_pressed(&"dodge"):
		var dodge_dir := direction
		if dodge_dir.length() < 0.1:
			dodge_dir = -Vector3.FORWARD.rotated(Vector3.UP, yaw)
		_dodge_dir = dodge_dir.normalized()
		is_dodging = true
		dodge_timer = DODGE_DURATION
		i_frames = I_FRAMES
		dodge_cooldown = DODGE_COOLDOWN
		_set_anim("Dodge_Forward", 0.05)
		dodged.emit()
		AudioDirector.play_ui(&"ui_click", -12.0)

	if is_dodging:
		dodge_timer -= delta
		velocity.x = _dodge_dir.x * DODGE_SPEED
		velocity.z = _dodge_dir.z * DODGE_SPEED
		if dodge_timer <= 0.0:
			is_dodging = false
			velocity.x *= 0.4
			velocity.z *= 0.4

	if not is_dodging:
		var sprinting: bool = input_enabled and Input.is_action_pressed(&"sprint") and move_input.y < -0.05 and stamina > 5.0
		var target_speed: float = SPRINT_SPEED if sprinting else WALK_SPEED
		var target_velocity: Vector3 = direction * target_speed
		var accel: float
		if is_on_floor():
			if direction.length() > 0.1:
				accel = ACCEL_SPRINT if sprinting else ACCEL_WALK
			else:
				accel = DECEL
		else:
			accel = AIR_ACCEL
		if direction.length() < 0.1:
			velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)
			velocity.z = move_toward(velocity.z, 0.0, DECEL * delta)
		else:
			velocity.x = move_toward(velocity.x, target_velocity.x, accel * delta)
			velocity.z = move_toward(velocity.z, target_velocity.z, accel * delta)

		if sprinting:
			stamina = maxf(stamina - STAMINA_DRAIN * delta, 0.0)
		else:
			stamina = minf(stamina + STAMINA_REGEN * delta, MAX_STAMINA)

	if input_enabled and not is_dodging and Input.is_action_just_pressed(&"jump"):
		_jump_buffer = 0.14
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	if is_on_floor():
		_coyote = 0.12
	else:
		_coyote = maxf(_coyote - delta, 0.0)
	if _jump_buffer > 0.0 and _coyote > 0.0 and not is_dodging:
		velocity.y = JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0
		_jump_anim_timer = 0.16
		jumped.emit()
		AudioDirector.play_ui(&"jump", -10.0, randf_range(0.92, 1.08))

	if is_on_floor() and direction.length() > 0.1 and not is_dodging:
		_try_step_up(direction, delta)

	move_and_slide()

	if is_on_floor():
		var floor_normal := get_floor_normal()
		if floor_normal.dot(Vector3.UP) < cos(deg_to_rad(48.0)):
			velocity.x *= 0.5
			velocity.z *= 0.5

	var on_floor: bool = is_on_floor()
	if on_floor and not _was_on_floor:
		_land_anim_timer = 0.22
		landed.emit()
		AudioDirector.play_ui(&"land", -11.0, randf_range(0.9, 1.05))
	_was_on_floor = on_floor

	if global_position.y < FALL_RESET_Y:
		respawn()

	var sprinting_now: bool = input_enabled and Input.is_action_pressed(&"sprint") and move_input.y < -0.05 and stamina > 5.0
	_update_visual(delta, direction, sprinting_now, on_floor)


func _try_step_up(direction: Vector3, delta: float) -> void:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0.0, 0.1, 0.0)
	var to := from + direction.normalized() * 0.5
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	var step_pos := global_position + Vector3(0.0, STEP_UP_HEIGHT, 0.0) + direction.normalized() * 0.3
	var test_query := PhysicsRayQueryParameters3D.create(step_pos + Vector3(0.0, 0.5, 0.0), step_pos + Vector3(0.0, -STEP_UP_HEIGHT, 0.0))
	test_query.collision_mask = 1
	var ground_hit := space.intersect_ray(test_query)
	if not ground_hit.is_empty():
		var step_height: float = ground_hit.position.y - global_position.y
		if step_height > 0.05 and step_height <= STEP_UP_HEIGHT:
			global_position.y = ground_hit.position.y + 0.01


func _update_visual(delta: float, direction: Vector3, sprinting: bool, on_floor: bool) -> void:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	if visual != null and direction.length() > 0.15:
		var target_yaw: float = atan2(-direction.x, -direction.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, 1.0 - exp(-TURN_SPEED * delta))
	elif visual != null and direction.length() > 0.02 and direction.length() <= 0.15:
		var target_yaw: float = atan2(-direction.x, -direction.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, 1.0 - exp(-4.0 * delta))

	_jump_anim_timer = maxf(_jump_anim_timer - delta, 0.0)
	_land_anim_timer = maxf(_land_anim_timer - delta, 0.0)

	if is_dodging:
		_set_anim("Dodge_Forward", 0.05)
	elif not on_floor:
		_set_anim("Jump_Start" if _jump_anim_timer > 0.0 else "Jump_Idle", 0.1)
	elif _land_anim_timer > 0.0 and horizontal_speed < 1.5:
		_set_anim("Jump_Land", 0.06)
	elif horizontal_speed > 0.5:
		if sprinting and horizontal_speed > WALK_SPEED + 0.6:
			_set_anim("Running_A", 0.16)
		else:
			_set_anim("Walking_A", 0.18)
		_step_accum += horizontal_speed * delta
		if _step_accum >= STEP_DISTANCE:
			_step_accum = 0.0
			AudioDirector.play_footstep(-15.0, 1.25 if sprinting else 1.0)
	else:
		_set_anim("Idle", 0.2)

	if lantern_light != null:
		var flicker: float = 0.9 + 0.07 * sin(_time * 9.7) + 0.04 * sin(_time * 21.3 + 0.7)
		if GameSettings.reduced_flashing:
			flicker = 1.0
		lantern_light.light_energy = _lantern_base_energy * flicker
		lantern_light.omni_range = lerpf(6.0, 12.0, clampf(_lantern_base_energy / 2.6, 0.0, 1.0))

	if lantern_pivot != null:
		_lantern_swing = lerpf(_lantern_swing, horizontal_speed * 0.03, 1.0 - exp(-6.0 * delta))
		lantern_pivot.rotation.z = sin(_time * 4.0) * 0.06 + _lantern_swing
		lantern_pivot.rotation.x = cos(_time * 3.0) * 0.04


func set_lantern_for_night(night_factor: float) -> void:
	_lantern_base_energy = lerpf(1.1, 2.6, clampf(night_factor, 0.0, 1.0))


func respawn() -> void:
	velocity = Vector3.ZERO
	global_position = spawn_position + Vector3(0.0, 0.4, 0.0)
	if camera_rig != null:
		camera_rig.global_position = global_position + Vector3(0.0, camera_rig.follow_height, 0.0)
	respawned.emit()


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
