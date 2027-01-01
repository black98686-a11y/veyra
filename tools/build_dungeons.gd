extends SceneTree
## Builds dungeon scenes under scenes/dungeons/ with floors, walls, lights and exit doors.

const DUNGEON_DIR := "res://scripts/dungeons/"
const OUT_DIR := "res://scenes/dungeons/"

func _initialize() -> void:
	var failures: Array[String] = []
	var dir := DirAccess.open(DUNGEON_DIR)
	if dir == null:
		printerr("cannot open " + DUNGEON_DIR)
		quit(1)
		return
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(".gd") and fname not in ["dungeon.gd", "dungeon_root.gd", "dungeon_exit.gd"]:
			var script_path := DUNGEON_DIR + fname
			var dname := fname.replace(".gd", "")
			var err := _build_one(script_path, dname)
			if err != "":
				failures.append(err)
		fname = dir.get_next()
	dir.list_dir_end()
	if failures.is_empty():
		print("[build_dungeons] OK")
		quit(0)
	else:
		for f in failures:
			printerr("[build_dungeons] FAILED: " + f)
		quit(1)

func _build_one(script_path: String, dname: String) -> String:
	var script = load(script_path)
	if script == null:
		return "load script " + script_path
	var inst = script.new()
	inst._build_mode = true
	inst._ready()
	var rooms: Array = inst.get("rooms")
	if rooms == null or rooms.size() == 0:
		rooms = ["Entrance", "BossRoom"]
	var dungeon_name: String = inst.get("dungeon_name")
	if dungeon_name == "":
		dungeon_name = dname

	var root := Node3D.new()
	var _parts = dname.split("_")
	var _pname = ""
	for _p in _parts:
		_pname += _p.capitalize()
	root.name = _pname
	root.set_script(script)

	# build rooms along Z
	var room_spacing := 8.0
	var room_size := 6.0
	for i in range(rooms.size()):
		var z := float(i) * room_spacing
		var room_node := Node3D.new()
		room_node.name = rooms[i]
		room_node.position = Vector3(0, 0, z)
		root.add_child(room_node)

		# floor
		var floor_mi := MeshInstance3D.new()
		floor_mi.name = "Floor"
		floor_mi.mesh = _plane_mesh(room_size)
		room_node.add_child(floor_mi)

		# walls (4)
		var half := room_size / 2.0
		var wall_h := 3.0
		var wall_t := 0.2
		# North (z = -half) with doorway gap
		_add_wall(room_node, "WallNLeft", Vector3(-half/2 - 0.5, wall_h/2, -half), Vector3(half - 1.0, wall_h, wall_t))
		_add_wall(room_node, "WallNRight", Vector3(half/2 + 0.5, wall_h/2, -half), Vector3(half - 1.0, wall_h, wall_t))
		# South (z = +half) with doorway gap (last room closed)
		if i < rooms.size() - 1:
			_add_wall(room_node, "WallSLeft", Vector3(-half/2 - 0.5, wall_h/2, half), Vector3(half - 1.0, wall_h, wall_t))
			_add_wall(room_node, "WallSRight", Vector3(half/2 + 0.5, wall_h/2, half), Vector3(half - 1.0, wall_h, wall_t))
		else:
			_add_wall(room_node, "WallS", Vector3(0, wall_h/2, half), Vector3(room_size, wall_h, wall_t))
		# East/West
		_add_wall(room_node, "WallE", Vector3(half, wall_h/2, 0), Vector3(wall_t, wall_h, room_size))
		_add_wall(room_node, "WallW", Vector3(-half, wall_h/2, 0), Vector3(wall_t, wall_h, room_size))

		# light
		var light := OmniLight3D.new()
		light.name = "Light"
		light.position = Vector3(0, 2.5, 0)
		light.omni_range = 8.0
		room_node.add_child(light)

		# Collision: one StaticBody3D per room with shapes matching floor + walls.
		var body := StaticBody3D.new()
		body.name = "Collision"
		room_node.add_child(body)
		var floor_shape := CollisionShape3D.new()
		floor_shape.name = "Floor"
		floor_shape.shape = _box_shape(Vector3(room_size, 0.2, room_size))
		floor_shape.position = Vector3(0, -0.1, 0)
		body.add_child(floor_shape)
		var s1 := CollisionShape3D.new()
		s1.name = "WallNLeft"
		s1.shape = _box_shape(Vector3(half - 1.0, wall_h, wall_t))
		s1.position = Vector3(-half/2 - 0.5, wall_h/2, -half)
		body.add_child(s1)
		var s2 := CollisionShape3D.new()
		s2.name = "WallNRight"
		s2.shape = _box_shape(Vector3(half - 1.0, wall_h, wall_t))
		s2.position = Vector3(half/2 + 0.5, wall_h/2, -half)
		body.add_child(s2)
		if i < rooms.size() - 1:
			var s3 := CollisionShape3D.new()
			s3.name = "WallSLeft"
			s3.shape = _box_shape(Vector3(half - 1.0, wall_h, wall_t))
			s3.position = Vector3(-half/2 - 0.5, wall_h/2, half)
			body.add_child(s3)
			var s4 := CollisionShape3D.new()
			s4.name = "WallSRight"
			s4.shape = _box_shape(Vector3(half - 1.0, wall_h, wall_t))
			s4.position = Vector3(half/2 + 0.5, wall_h/2, half)
			body.add_child(s4)
		else:
			var s3b := CollisionShape3D.new()
			s3b.name = "WallS"
			s3b.shape = _box_shape(Vector3(room_size, wall_h, wall_t))
			s3b.position = Vector3(0, wall_h/2, half)
			body.add_child(s3b)
		var se := CollisionShape3D.new()
		se.name = "WallE"
		se.shape = _box_shape(Vector3(wall_t, wall_h, room_size))
		se.position = Vector3(half, wall_h/2, 0)
		body.add_child(se)
		var sw := CollisionShape3D.new()
		sw.name = "WallW"
		sw.shape = _box_shape(Vector3(wall_t, wall_h, room_size))
		sw.position = Vector3(-half, wall_h/2, 0)
		body.add_child(sw)

	# exit door in entrance room (first) and boss room (last)
	var exit_scene = load("res://scenes/dungeons/dungeon_exit.tscn")
	for room_idx in [0, rooms.size() - 1]:
		var room_node = root.get_node(rooms[room_idx])
		var exit_node = null
		if exit_scene != null:
			exit_node = exit_scene.instantiate()
		else:
			exit_node = Node3D.new()
			exit_node.set_script(load("res://scripts/dungeons/dungeon_exit.gd"))
		exit_node.name = "DungeonExit"
		exit_node.position = Vector3(0, 0, 0)
		room_node.add_child(exit_node)

	# Hazard: one Area3D in a non-boss room.
	var haz_room_idx := rooms.size() - 2 if rooms.size() >= 2 else 0
	var haz_room = root.get_node(rooms[haz_room_idx])
	var hazard = Area3D.new()
	hazard.name = "Hazard"
	hazard.set_script(load("res://scripts/dungeons/dungeon_hazard.gd"))
	var haz_shape = CollisionShape3D.new()
	haz_shape.name = "HazardShape"
	haz_shape.shape = _box_shape(Vector3(2.0, 2.0, 2.0))
	haz_shape.position = Vector3(0, 1.0, 0)
	hazard.add_child(haz_shape)
	haz_room.add_child(hazard)

	# save
	_set_owners(root, root)
	var packed := PackedScene.new()
	var pack_err := packed.pack(root)
	if pack_err != OK:
		root.queue_free()
		return "pack " + dname + " err " + str(pack_err)
	var out_path := OUT_DIR + dname + ".tscn"
	var save_err := ResourceSaver.save(packed, out_path)
	root.queue_free()
	if save_err != OK:
		return "save " + dname + " err " + str(save_err)
	# Strip unique_id attributes to keep files small.
	var f := FileAccess.open(out_path, FileAccess.READ)
	if f != null:
		var txt := f.get_as_text()
		f.close()
		var re := RegEx.new()
		re.compile(" unique_id=[0-9]+")
		txt = re.sub(txt, "", true)
		var fw := FileAccess.open(out_path, FileAccess.WRITE)
		if fw != null:
			fw.store_string(txt)
			fw.close()
	return ""

func _set_owners(node: Node, owner: Node) -> void:
	for c in node.get_children():
		c.owner = owner
		_set_owners(c, owner)

func _add_wall(parent: Node, name: String, pos: Vector3, size: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.position = pos
	mi.mesh = _box_mesh(size)
	parent.add_child(mi)

var _mesh_cache: Dictionary = {}
var _shape_cache: Dictionary = {}
var _plane_cache: Dictionary = {}

func _box_mesh(size: Vector3) -> BoxMesh:
	var key := str(size)
	if not _mesh_cache.has(key):
		var m := BoxMesh.new()
		m.size = size
		_mesh_cache[key] = m
	return _mesh_cache[key]

func _box_shape(size: Vector3) -> BoxShape3D:
	var key := str(size)
	if not _shape_cache.has(key):
		var s := BoxShape3D.new()
		s.size = size
		_shape_cache[key] = s
	return _shape_cache[key]

func _plane_mesh(sz: float) -> PlaneMesh:
	var key := str(sz)
	if not _plane_cache.has(key):
		var p := PlaneMesh.new()
		p.size = Vector2(sz, sz)
		_plane_cache[key] = p
	return _plane_cache[key]
