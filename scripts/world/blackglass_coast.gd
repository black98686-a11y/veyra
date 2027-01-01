extends Node3D
## Black Glass Coast: a dark, glassy shoreline at the north-east edge.
## Shards of black glass litter the beach and ring like bells in the wind.

const REGION_NAME: String = "Black Glass Coast"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.BLACKGLASS_COAST_PATH.duplicate()
var shard_count: int = 8
var shard_angle: float = 0.0

signal region_entered
signal region_unlocked
signal shard_shifted

func _ready() -> void:
	add_to_group("regions")
	add_to_group("blackglass_coast")
	_build_shards()
	_build_fast_travel_point()

func _build_shards() -> void:
	if get_node_or_null("Shards") != null:
		return
	var group := Node3D.new()
	group.name = "Shards"
	var shard_mat := StandardMaterial3D.new()
	shard_mat.albedo_color = Color(0.08, 0.1, 0.14)
	shard_mat.metallic = 0.9
	shard_mat.roughness = 0.1
	shard_mat.emission_enabled = true
	shard_mat.emission = Color(0.2, 0.3, 0.5)
	shard_mat.emission_energy_multiplier = 0.4
	for i in shard_count:
		var s := MeshInstance3D.new()
		s.name = "Shard%d" % (i + 1)
		var box := BoxMesh.new()
		box.size = Vector3(0.4, 1.6, 0.2)
		s.mesh = box
		s.material_override = shard_mat
		var angle: float = TAU * float(i) / float(shard_count)
		s.position = Vector3(cos(angle) * 9.0, 0.8, sin(angle) * 9.0)
		s.rotation.y = angle
		group.add_child(s)
	add_child(group)

func _build_fast_travel_point() -> void:
	var ftp := Node3D.new()
	ftp.name = "FastTravelPoint"
	ftp.add_to_group("fast_travel_points")
	ftp.set_meta("unlocked", false)
	add_child(ftp)

func _process(delta: float) -> void:
	shard_angle = fposmod(shard_angle + delta * 0.3, TAU)

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()
	unlock_fast_travel()

func unlock_fast_travel() -> void:
	for c in get_children():
		if c.is_in_group("fast_travel_points"):
			c.set_meta("unlocked", true)

func read_shards() -> bool:
	return true