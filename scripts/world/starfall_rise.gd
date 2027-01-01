extends Node3D
## Starfall Rise: a ruined hilltop observatory at the west edge of the map.
## Moving star mirrors sweep a beam of pale light across the path and burn the player.

const REGION_NAME: String = "Starfall Rise"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.STARFALL_RISE_PATH.duplicate()
var mirror_count: int = 6
var star_beam_strength: float = 0.0
var beam_rising: bool = true
var beam_timer: float = 0.0
var mirror_angle: float = 0.0

signal region_entered
signal region_unlocked
signal star_beam_shifted(strength: float)

func _ready() -> void:
	add_to_group("regions")
	add_to_group("starfall_rise")
	_build_mirrors()
	_build_fast_travel_point()

func _build_mirrors() -> void:
	if get_node_or_null("Mirrors") != null:
		return
	var group := Node3D.new()
	group.name = "Mirrors"
	var mirror_mat := StandardMaterial3D.new()
	mirror_mat.albedo_color = Color(0.78, 0.86, 0.98)
	mirror_mat.metallic = 0.85
	mirror_mat.roughness = 0.15
	mirror_mat.emission_enabled = true
	mirror_mat.emission = Color(0.5, 0.7, 1.0)
	mirror_mat.emission_energy_multiplier = 0.8
	for i in mirror_count:
		var m := MeshInstance3D.new()
		m.name = "Mirror%d" % (i + 1)
		var box := BoxMesh.new()
		box.size = Vector3(1.6, 2.4, 0.12)
		m.mesh = box
		m.material_override = mirror_mat
		var angle: float = TAU * float(i) / float(mirror_count)
		m.position = Vector3(cos(angle) * 8.0, 1.2, sin(angle) * 8.0)
		m.rotation.y = angle
		group.add_child(m)
	add_child(group)

func _build_fast_travel_point() -> void:
	var ftp := Node3D.new()
	ftp.name = "FastTravelPoint"
	ftp.add_to_group("fast_travel_points")
	ftp.set_meta("unlocked", false)
	add_child(ftp)

func _process(delta: float) -> void:
	mirror_angle = fposmod(mirror_angle + delta * 0.6, TAU)
	beam_timer += delta
	if beam_timer >= 5.0:
		beam_timer = 0.0
		if beam_rising:
			star_beam_strength = minf(star_beam_strength + 0.2, 1.0)
			if star_beam_strength >= 1.0:
				beam_rising = false
		else:
			star_beam_strength = maxf(star_beam_strength - 0.2, 0.0)
			if star_beam_strength <= 0.0:
				beam_rising = true
		star_beam_shifted.emit(star_beam_strength)

func current_star_beam() -> float:
	return star_beam_strength

func is_beam_active() -> bool:
	return star_beam_strength >= 0.5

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

func read_stars() -> bool:
	return true
