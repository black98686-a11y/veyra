extends Area3D
## Steam hazard: vents hot steam, pushes and damages on contact.

var damage: float = 3.0
var cooldown_time: float = 2.0
var warning_cue: StringName = &"dodge"
var warning_time: float = 0.5
var active_time: float = 1.0
var push_force: float = 6.0
var dungeon_key: String = ""
var _cooldown: float = 0.0
var _cycle_timer: float = 0.0
var _state: String = "hidden"
var _player_in: bool = false
var _player: Node3D

func _ready() -> void:
	_load_from_data()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_visual()

func apply_dungeon(key: String) -> void:
	dungeon_key = key
	_load_from_data()

func _load_from_data() -> void:
	var f = FileAccess.open("res://data/hazards.json", FileAccess.READ)
	if f == null:
		return
	var txt = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if parsed == null or not (parsed is Array):
		return
	var chosen: Dictionary = {}
	for row in parsed:
		if not (row is Dictionary):
			continue
		if str(row.get("kind", "")) != "steam":
			continue
		if dungeon_key != "" and str(row.get("dungeon", "")) == dungeon_key:
			chosen = row
			break
	if chosen.is_empty():
		for row in parsed:
			if not (row is Dictionary):
				continue
			if str(row.get("kind", "")) != "steam":
				continue
			if str(row.get("dungeon", "")) == "":
				chosen = row
				break
	if chosen.is_empty():
		return
	damage = float(chosen.get("damage", damage))
	cooldown_time = float(chosen.get("cooldown", cooldown_time))
	warning_time = float(chosen.get("warning_time", warning_time))
	active_time = float(chosen.get("active_time", active_time))
	push_force = float(chosen.get("push_force", push_force))

func _build_visual() -> void:
	var mi = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(1.0, 0.3, 1.0)
	mi.mesh = box
	mi.name = "Visual"
	add_child(mi)
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(1.0, 0.5, 1.0)
	col.shape = shape
	add_child(col)
	_update_color()

func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_cycle_timer += delta
	match _state:
		"hidden":
			if _cycle_timer >= 1.0:
				_state = "warning"
				_cycle_timer = 0.0
				_update_color()
				_play_warning()
		"warning":
			if _cycle_timer >= warning_time:
				_state = "active"
				_cycle_timer = 0.0
				_update_color()
		"active":
			if _cycle_timer >= active_time:
				_state = "hidden"
				_cycle_timer = 0.0
				_update_color()
	if _player_in and _player != null and _state == "active" and _cooldown <= 0.0:
		if _player.has_method("take_damage"):
			_player.take_damage(damage, self)
		_cooldown = cooldown_time

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in = true
		_player = body

func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player_in = false

func _play_warning() -> void:
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_at(warning_cue, global_position, -6.0)

func _update_color() -> void:
	var mi = get_node_or_null("Visual")
	if mi == null:
		return
	var mat = StandardMaterial3D.new()
	match _state:
		"hidden":
			mat.albedo_color = Color(0.4, 0.4, 0.5)
		"warning":
			mat.albedo_color = Color(0.8, 0.8, 1.0)
		"active":
			mat.albedo_color = Color(0.6, 0.8, 1.0)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 1.5
	mi.material_override = mat
