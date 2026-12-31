extends SceneTree
## Generates scenes/world/crown_spire.tscn.

const SCENE_PATH := "res://scenes/world/crown_spire.tscn"

func _initialize() -> void:
	var root := Node3D.new()
	root.name = "CrownSpire"
	root.set_script(load("res://scripts/world/crown_spire.gd"))

	for ring in 3:
		var ring_node := Node3D.new()
		ring_node.name = "Ring%d" % (ring + 1)
		ring_node.position = Vector3(0.0, ring * 18.0, 0.0)
		root.add_child(ring_node)
		for p in range(4):
			var plat := _make_platform(Vector3(4.0, 0.5, 4.0), Vector3(p * 6.0 - 9.0, 0.0, ring * 2.0), Color(0.5, 0.45, 0.4))
			ring_node.add_child(plat)
		# crumbling edge
		var edge := _make_platform(Vector3(2.0, 0.3, 2.0), Vector3(12.0, 0.0, 0.0), Color(0.6, 0.3, 0.3))
		edge.set_meta("crumbling", true)
		ring_node.add_child(edge)
		# wind area marker
		var wind := Node3D.new()
		wind.name = "Wind%d" % (ring + 1)
		wind.position = Vector3(0.0, 2.0, 0.0)
		ring_node.add_child(wind)

	# final trigger
	var trigger := Area3D.new()
	trigger.name = "FinalTrigger"
	trigger.position = Vector3(0.0, 54.0, 0.0)
	root.add_child(trigger)

	# sightline marker
	var sight := Node3D.new()
	sight.name = "Sightline"
	sight.position = Vector3(0.0, 60.0, 0.0)
	root.add_child(sight)

	_set_owner_recursive(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SCENE_PATH.get_base_dir()))
	ResourceSaver.save(packed, SCENE_PATH)
	print("[gen_crown_spire] wrote " + SCENE_PATH)
	quit(0)

func _make_platform(size: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_inst.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_inst.material_override = mat
	body.add_child(mesh_inst)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	body.position = pos
	return body

func _set_owner_recursive(node: Node, owner: Node) -> void:
	for child in node.get_children():
		child.owner = owner
		_set_owner_recursive(child, owner)
