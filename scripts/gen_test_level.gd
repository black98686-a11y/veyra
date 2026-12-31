extends SceneTree

const TEST_LEVEL_PATH := "res://scenes/world/test_level.tscn"

func _initialize() -> void:
	var root := Node3D.new()
	root.name = "TestLevel"

	var ground := _make_box(Vector3(30, 0.5, 30), Vector3(0, -0.25, 0), Color(0.3, 0.5, 0.3))
	root.add_child(ground)

	var slope := _make_box(Vector3(4, 0.5, 6), Vector3(0, 0.5, 6), Color(0.4, 0.4, 0.3))
	slope.rotation_degrees = Vector3(-20, 0, 0)
	root.add_child(slope)

	var step := _make_box(Vector3(2, 0.3, 2), Vector3(6, 0.15, 0), Color(0.5, 0.5, 0.4))
	root.add_child(step)

	var ledge := _make_box(Vector3(3, 0.3, 3), Vector3(10, 1.5, 0), Color(0.6, 0.5, 0.4))
	root.add_child(ledge)

	var gap_a := _make_box(Vector3(2, 0.3, 2), Vector3(-6, 0.15, 0), Color(0.5, 0.4, 0.3))
	root.add_child(gap_a)

	var gap_b := _make_box(Vector3(2, 0.3, 2), Vector3(-2, 0.15, 0), Color(0.5, 0.4, 0.3))
	root.add_child(gap_b)

	_set_owner_recursive(root, root)
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, TEST_LEVEL_PATH)
	print("[gen_test_level] wrote %s" % TEST_LEVEL_PATH)
	quit(0)

func _make_box(size: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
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
