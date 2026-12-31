extends Node3D
## The Lantern Orchard: a drowned orchard of lantern fruit trees north-east of the spire.

const REGION_NAME: String = "The Lantern Orchard"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.ORCHARD_PATH.duplicate()
var lantern_trees: int = 12
var fruit_ripe: bool = true
var water_level: float = 0.4

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("lantern_orchard")
	_build_lantern_trees()

func _build_lantern_trees() -> void:
	if get_node_or_null("LanternTrees") != null:
		return
	var group := Node3D.new()
	group.name = "LanternTrees"
	for i in 6:
		var tree := Node3D.new()
		tree.name = "LanternTree%d" % (i + 1)
		var angle: float = TAU * float(i) / 6.0
		tree.position = Vector3(cos(angle) * 14.0, 0.0, sin(angle) * 14.0)
		var fruit := MeshInstance3D.new()
		fruit.name = "Fruit"
		var sphere := SphereMesh.new()
		sphere.radius = 0.35
		sphere.height = 0.7
		fruit.mesh = sphere
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.72, 0.28)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.62, 0.22)
		mat.emission_energy_multiplier = 2.5
		fruit.material_override = mat
		fruit.position = Vector3(0.0, 3.2, 0.0)
		tree.add_child(fruit)
		group.add_child(tree)
	add_child(group)

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()

func pick_fruit() -> bool:
	if not fruit_ripe:
		return false
	return true
