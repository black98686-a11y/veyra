extends CharacterBody3D
class_name LanternBearer
## Third-person controller for the lantern-bearer.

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
const MAX_HEALTH: float = 100.0
const LIGHT_ATTACK_DAMAGE: float = 15.0
const HEAVY_ATTACK_DAMAGE: float = 35.0
const FLAMEBURST_COST: float = 20.0
const FLAMEBURST_COOLDOWN: float = 3.0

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

var input_enabled: bool = true
var spawn_position: Vector3 = Vector3.ZERO

var stamina: float = MAX_STAMINA
var health: float = MAX_HEALTH
var lantern_charge: float = 100.0
var is_dodging: bool = false
var dodge_timer: float = 0.0
var dodge_cooldown: float = 0.0
var i_frames: float = 0.0

var _current_anim: String = ""
var _current_state: String = ""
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
var _combo_count: int = 0
var _combo_timer: float = 0.0
var _attack_timer: float = 0.0
var _blocking: bool = false
var _flameburst_cooldown: float = 0.0
var _hit_stop_timer: float = 0.0

var equipment_damage_bonus: float = 0.0
var equipment_defence: float = 0.0
var equipment_light_radius: float = 0.0
var equipment_burn_rate: float = 0.0
var lantern_burn_multiplier: float = 1.0
var damage_taken_multiplier: float = 1.0
var heavy_damage_multiplier: float = 1.0


func _ready() -> void:
	camera_rig = get_node_or_null(camera_rig_path) as ThirdPersonCamera
	visual = get_node_or_null(visual_path) as Node3D
	model = get_node_or_null(model_path) as Node3D
	lantern_light = get_node_or_null(lantern_light_path) as OmniLight3D
	add_to_group("player")
	anim = model.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim != null:
		anim_tree = AnimationTree.new()
		anim_tree.name = "AnimationTree"
		anim_tree.anim_player = anim.get_path()
		var sm := AnimationNodeStateMachine.new()
		var idle_node := _make_anim_node("Idle")
		var move_node := _make_anim_node("Move")
		var jump_node := _make_anim_node("Jump")
		var fall_node := _make_anim_node("Fall")
		var land_node := _make_anim_node("Land")
		var roll_node := _make_anim_node("Roll")
		sm.add_node("Idle", idle_node)
		sm.add_node("Move", move_node)
		sm.add_node("Jump", jump_node)
		sm.add_node("Fall", fall_node)
		sm.add_node("Land", land_node)
		sm.add_node("Roll", roll_node)
		sm.add_transition("Idle", "Move", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Move", "Idle", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Idle", "Jump", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Move", "Jump", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Jump", "Fall", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Fall", "Land", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Land", "Idle", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Idle", "Roll", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Move", "Roll", AnimationNodeStateMachineTransition.new())
		sm.add_transition("Roll", "Idle", AnimationNodeStateMachineTransition.new())
		anim_tree.tree_root = sm
		anim_tree.active = true
		model.add_child(anim_tree)
		_travel_state("Idle")


func _physics_process(delta: float) -> void:
	_time += delta
	dodge_cooldown = maxf(dodge_cooldown - delta, 0.0)
	i_frames = maxf(i_frames - delta, 0.0)
	_hit_stop_timer = maxf(_hit_stop_timer - delta, 0.0)
	if _hit_stop_timer <= 0.0 and Engine.time_scale != 1.0:
		Engine.time_scale = 1.0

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
		_travel_state("Roll")
		dodged.emit()
		AudioDirector.play_sfx(&"dodge")

	if is_dodging:
		dodge_timer -= delta
		velocity.x = _dodge_dir.x * DODGE_SPEED
		velocity.z = _dodge_dir.z * DODGE_SPEED
		if dodge_timer <= 0.0:
			is_dodging = false
			velocity.x *= 0.4
			velocity.z *= 0.4

	if not is_dodging:
		_combo_timer = maxf(_combo_timer - delta, 0.0)
		_attack_timer = maxf(_attack_timer - delta, 0.0)
		_flameburst_cooldown = maxf(_flameburst_cooldown - delta, 0.0)
		if _combo_timer <= 0.0:
			_combo_count = 0

		if input_enabled and Input.is_action_just_pressed(&"block"):
			AudioDirector.play_sfx(&"block")
		_blocking = input_enabled and Input.is_action_pressed(&"block")

		if input_enabled and Input.is_action_just_pressed(&"attack_light") and _attack_timer <= 0.0:
			AudioDirector.play_sfx(&"melee_swing")
			_combo_count = (_combo_count + 1) % 4
			if _combo_count == 0:
				_combo_count = 1
			_attack_timer = 0.35
			_combo_timer = 1.2
			_travel_state("Jump")
			_deal_damage((LIGHT_ATTACK_DAMAGE + equipment_damage_bonus) * (1.0 + 0.2 * (_combo_count - 1)))

		if input_enabled and Input.is_action_just_pressed(&"attack_heavy") and _attack_timer <= 0.0:
			AudioDirector.play_sfx(&"heavy_swing")
			_attack_timer = 0.6
			_travel_state("Jump")
			_deal_damage((HEAVY_ATTACK_DAMAGE + equipment_damage_bonus) * heavy_damage_multiplier)

		if input_enabled and Input.is_action_just_pressed(&"flameburst") and _flameburst_cooldown <= 0.0 and lantern_charge >= FLAMEBURST_COST:
			AudioDirector.play_sfx(&"flameburst")
			lantern_charge -= FLAMEBURST_COST
			_flameburst_cooldown = FLAMEBURST_COOLDOWN
			_spawn_flameburst()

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

		if sprinting and direction.length() > 0.1:
			stamina = maxf(stamina - STAMINA_DRAIN * delta, 0.0)
		else:
			stamina = minf(stamina + STAMINA_REGEN * delta, MAX_STAMINA)

		if is_on_floor() and direction.length() > 0.1:
			var step_check := _try_step_up(direction, delta)
			if step_check:
				pass

		_update_visual(delta, direction, sprinting if not is_dodging else false, is_on_floor())

	if is_on_floor():
		_coyote = 0.12
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer = 0.12
	else:
		_jump_buffer = maxf(_jump_buffer - delta, 0.0)

	if _jump_buffer > 0.0 and (_coyote > 0.0 or is_on_floor()):
		velocity.y = JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0
		_jump_anim_timer = 0.35
		jumped.emit()

	move_and_slide()

	_lantern_swing += delta * (8.0 if direction.length() > 0.1 else 3.0)
	if lantern_pivot != null:
		lantern_pivot.rotation.z = sin(_lantern_swing) * 0.06

	if global_position.y < FALL_RESET_Y:
		global_position = spawn_position
		velocity = Vector3.ZERO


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
		_travel_state("Roll")
	elif not on_floor:
		_travel_state("Jump" if _jump_anim_timer > 0.0 else "Fall")
	elif _land_anim_timer > 0.0 and horizontal_speed < 1.5:
		_travel_state("Land")
	elif horizontal_speed > 0.5:
		_travel_state("Move")
		var blend_val: float = clampf((horizontal_speed - WALK_SPEED) / (SPRINT_SPEED - WALK_SPEED), 0.0, 1.0)
		if anim_tree != null:
			anim_tree.set("parameters/Move/blend_position", blend_val)
		_step_accum += horizontal_speed * delta
		if _step_accum >= STEP_DISTANCE:
			_step_accum = 0.0
			AudioDirector.play_footstep("grass", -15.0, 1.25 if sprinting else 1.0)
	else:
		_travel_state("Idle")


func _make_anim_node(anim_name: String) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = _anim_name(anim_name)
	return node


func _travel_state(state: String) -> void:
	if anim_tree == null or state == _current_state:
		return
	var playback := anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback != null:
		playback.travel(state)
		_current_state = state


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


func _try_step_up(direction: Vector3, _delta: float) -> bool:
	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	var origin := global_position + Vector3(0, 0.3, 0)
	var forward := direction.normalized()
	var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 0.6)
	var result := space.intersect_ray(query)
	if result.has("collider"):
		var hit_pos: Vector3 = result.position
		var height_diff: float = hit_pos.y - global_position.y
		if height_diff > 0.05 and height_diff < STEP_UP_HEIGHT:
			global_position.y = hit_pos.y + 0.05
			return true
	return false


func set_lantern_for_night(night_factor: float) -> void:
	if lantern_light != null:
		lantern_light.light_energy = lerpf(_lantern_base_energy, _lantern_base_energy * 1.6, night_factor)
		lantern_light.omni_range = lerpf(12.0, 18.0, night_factor)


func _deal_damage(amount: float) -> void:
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var origin := global_position + Vector3(0, 1.0, 0)
	var forward := -visual.global_transform.basis.z if visual != null else Vector3.FORWARD
	var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * 2.5)
	var result := space.intersect_ray(query)
	if result.has("collider"):
		var collider = result.collider
		if collider != null and collider.has_method("take_damage"):
			collider.take_damage(amount, self)
	_hit_stop_timer = 0.06
	Engine.time_scale = 0.1


func _spawn_flameburst() -> void:
	var proj := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.3
	proj.mesh = sphere
	proj.global_position = global_position + Vector3(0, 1.2, 0) - (visual.global_transform.basis.z if visual != null else Vector3.FORWARD) * 1.0
	get_tree().current_scene.add_child(proj)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.6, 0.2)
	light.light_energy = 3.0
	light.omni_range = 8.0
	proj.add_child(light)
	var tween := create_tween()
	var forward := -(visual.global_transform.basis.z if visual != null else Vector3.FORWARD)
	tween.tween_property(proj, "global_position", proj.global_position + forward * 15.0, 0.6)
	tween.tween_callback(proj.queue_free)


func take_damage(amount: float, _source: Node = null) -> void:
	if i_frames > 0.0:
		return
	if _blocking:
		amount *= 0.3
	amount *= damage_taken_multiplier
	amount = maxf(amount - equipment_defence, 0.0)
	health -= amount
	if health <= 0.0:
		_die()


func apply_skill_effect(effect: String) -> void:
	match effect:
		"dash_trail":
			pass
		"lantern_burst":
			pass
		"counter":
			pass


func _die() -> void:
	health = MAX_HEALTH
	lantern_charge = 100.0
	global_position = spawn_position
	velocity = Vector3.ZERO
	respawned.emit()
