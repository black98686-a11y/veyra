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

	var room_spacing := 8.0
	var room_size := 6.0
	for i in range(rooms.size()):
		var z := float(i) * room_spacing
		var room_node := Node3D.new()
		room_node.name = rooms[i]
		room_node.position = Vector3(0, 0, z)
		root.add_child(room_node)

		var floor_mi := MeshInstance3D.new()
		floor_mi.name = "Floor"
		floor_mi.mesh = _plane_mesh(room_size)
		room_node.add_child(floor_mi)

		var half := room_size / 2.0
		var wall_h := 3.0
		var wall_t := 0.2
		_add_wall(room_node, "WallNLeft", Vector3(-half/2 - 0.5, wall_h/2, -half), Vector3(half - 1.0, wall_h, wall_t))
		_add_wall(room_node, "WallNRight", Vector3(half/2 + 0.5, wall_h/2, -half), Vector3(half - 1.0, wall_h, wall_t))
		if i < rooms.size() - 1:
			_add_wall(room_node, "WallSLeft", Vector3(-half/2 - 0.5, wall_h/2, half), Vector3(half - 1.0, wall_h, wall_t))
			_add_wall(room_node, "WallSRight", Vector3(half/2 + 0.5, wall_h/2, half), Vector3(half - 1.0, wall_h, wall_t))
		else:
			_add_wall(room_node, "WallS", Vector3(0, wall_h/2, half), Vector3(room_size, wall_h, wall_t))
		_add_wall(room_node, "WallE", Vector3(half, wall_h/2, 0), Vector3(wall_t, wall_h, room_size))
		_add_wall(room_node, "WallW", Vector3(-half, wall_h/2, 0), Vector3(wall_t, wall_h, room_size))

		var light := OmniLight3D.new()
		light.name = "Light"
		light.position = Vector3(0, 2.5, 0)
		light.omni_range = 8.0
		room_node.add_child(light)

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
