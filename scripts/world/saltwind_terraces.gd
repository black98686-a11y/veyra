extends Node3D
## The Saltwind Terraces: a terraced salt garden at the east edge of the map.
## Wind tides shift the gusts across the terraces on a timer.

const REGION_NAME: String = "The Saltwind Terraces"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.TERRACE_PATH.duplicate()
var wind_tide_strength: float = 0.0
var wind_tide_rising: bool = true
var wind_tide_timer: float = 0.0
var terrace_count: int = 7
var salt_pans: int = 14

signal region_entered
signal region_unlocked
signal wind_tide_shifted(strength: float)

func _ready() -> void:
	add_to_group("regions")
	add_to_group("saltwind_terraces")
	_build_terraces()

func _build_terraces() -> void:
	if get_node_or_null("Terraces") != null:
		return
	var group := Node3D.new()
	group.name = "Terraces"
	var salt_mat := StandardMaterial3D.new()
	salt_mat.albedo_color = Color(0.86, 0.9, 0.94)
	salt_mat.roughness = 0.65
	for i in terrace_count:
		var step := MeshInstance3D.new()
		step.name = "Terrace%d" % (i + 1)
		var box := BoxMesh.new()
		box.size = Vector3(26.0 - i * 2.2, 0.5, 20.0 - i * 1.6)
		step.mesh = box
		step.material_override = salt_mat
		step.position = Vector3(0.0, i * 0.9, -i * 3.0)
		group.add_child(step)
	for p in salt_pans:
		var pan := MeshInstance3D.new()
		pan.name = "SaltPan%d" % (p + 1)
		var plane := PlaneMesh.new()
		plane.size = Vector2(1.6, 1.6)
		pan.mesh = plane
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.72, 0.88, 0.96)
		glass.emission_enabled = true
		glass.emission = Color(0.6, 0.8, 0.95)
		glass.emission_energy_multiplier = 0.6
		pan.material_override = glass
		var angle: float = TAU * float(p) / float(salt_pans)
		pan.position = Vector3(cos(angle) * 9.0, 0.75, sin(angle) * 9.0)
		group.add_child(pan)
	add_child(group)

func _process(delta: float) -> void:
	wind_tide_timer += delta
	if wind_tide_timer >= 6.0:
		wind_tide_timer = 0.0
		if wind_tide_rising:
			wind_tide_strength = minf(wind_tide_strength + 0.25, 1.0)
			if wind_tide_strength >= 1.0:
				wind_tide_rising = false
		else:
			wind_tide_strength = maxf(wind_tide_strength - 0.25, 0.0)
			if wind_tide_strength <= 0.0:
				wind_tide_rising = true
		wind_tide_shifted.emit(wind_tide_strength)

func current_wind_tide() -> float:
	return wind_tide_strength

func is_gusting() -> bool:
	return wind_tide_strength >= 0.5

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()

func harvest_salt() -> bool:
	return true
