class_name Enemy
extends CharacterBody3D
## Base enemy with health, AI states and loot drop.

signal died(enemy: Enemy)

var health: float = 50.0
var max_health: float = 50.0
var sight_range: float = 15.0
var attack_range: float = 2.0
var move_speed: float = 3.0
var state: String = "idle"
var target: Node3D
var hit_timer: float = 0.0
var attack_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemies")

func take_damage(amount: float, _source: Node = null) -> void:
	health -= amount
	hit_timer = 0.25
	state = "hit"
	if health <= 0.0:
		_die()

var _alerted: bool = false

func _die() -> void:
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_at(&"enemy_death_1", global_position)
	died.emit(self)
	_drop_loot()
	queue_free()

func _drop_loot() -> void:
	# Drop coins, lantern fuel and crafting materials (visual markers).
	var colors: Array[Color] = [Color(1.0, 0.85, 0.2), Color(1.0, 0.6, 0.2), Color(0.6, 0.8, 0.4), Color(0.7, 0.5, 0.9)]
	for i in 4:
		var loot := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.15 + 0.05 * i
		loot.mesh = sphere
		var mat := StandardMaterial3D.new()
		mat.albedo_color = colors[i]
		mat.emission_enabled = true
		mat.emission = colors[i]
		mat.emission_energy_multiplier = 2.0
		loot.material_override = mat
		loot.global_position = global_position + Vector3(randf_range(-0.6, 0.6), 0.5 + i * 0.3, randf_range(-0.6, 0.6))
		if get_tree().current_scene != null:
			get_tree().current_scene.add_child(loot)

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	attack_cooldown = maxf(attack_cooldown - delta, 0.0)
	var dist: float = global_position.distance_to(target.global_position)
	match state:
		"idle":
			if dist < sight_range:
				state = "chase"
		"hit":
			hit_timer -= delta
			if hit_timer <= 0.0:
				state = "chase"
		"chase":
			if not _alerted:
				_alerted = true
				if has_node("/root/AudioDirector"):
					get_node("/root/AudioDirector").play_at(&"enemy_alert", global_position)
			if dist < attack_range:
				state = "attack"
			elif dist > sight_range * 1.5:
				state = "idle"
			else:
				var dir := (target.global_position - global_position).normalized()
				velocity = dir * move_speed
				move_and_slide()
		"attack":
			if dist > attack_range * 1.2:
				state = "chase"
			elif attack_cooldown <= 0.0:
				if target.has_method("take_damage"):
					target.take_damage(10.0, self)
				attack_cooldown = 1.0
		"retreat":
			var dir := (global_position - target.global_position).normalized()
			velocity = dir * move_speed
			move_and_slide()
			if dist > sight_range:
				state = "idle"
