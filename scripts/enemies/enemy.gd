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

func _ready() -> void:
	add_to_group("enemies")

func take_damage(amount: float, _source: Node = null) -> void:
	health -= amount
	state = "hit"
	if health <= 0.0:
		_die()

func _die() -> void:
	died.emit(self)
	_drop_loot()
	queue_free()

func _drop_loot() -> void:
	var loot := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.2
	loot.mesh = sphere
	loot.global_position = global_position + Vector3(0, 0.5, 0)
	if get_tree().current_scene != null:
		get_tree().current_scene.add_child(loot)

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	match state:
		"idle":
			if dist < sight_range:
				state = "chase"
		"chase":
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
			else:
				if target.has_method("take_damage"):
					target.take_damage(10.0 * delta, self)
		"hit":
			state = "chase"
		"retreat":
			var dir := (global_position - target.global_position).normalized()
			velocity = dir * move_speed
			move_and_slide()
			if dist > sight_range:
				state = "idle"
