extends Node3D
## The Amber Reach: a wide dry steppe of tall red grass under a low amber sun.
## Dry river gullies, wind-worn stone arcs and humming telegraph poles.

const REGION_NAME: String = "The Amber Reach"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = []
var pole_count: int = 6

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("amber_reach")
	_build_poles()
	_build_fast_travel_point()

func _build_poles() -> void:
	if get_node_or_null("Poles") != null:
		return
	var group := Node3D.new()
	group.name = "Poles"
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.35, 0.25, 0.12)
	pole_mat.roughness = 0.9
	for i in pole_count:
		var pole := MeshInstance3D.new()
		pole.name = "Pole%d" % (i + 1)
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.15
		cyl.bottom_radius = 0.2
		cyl.height = 4.0
		pole.mesh = cyl
		pole.material_override = pole_mat
		var angle: float = TAU * float(i) / float(pole_count)
		pole.position = Vector3(cos(angle) * 14.0, 2.0, sin(angle) * 14.0)
		group.add_child(pole)
	add_child(group)

func _build_fast_travel_point() -> void:
	var ftp := Node3D.new()
	ftp.name = "FastTravelPoint"
	ftp.add_to_group("fast_travel_points")
	ftp.set_meta("unlocked", false)
	add_child(ftp)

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