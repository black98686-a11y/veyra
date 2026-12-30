class_name CottageKit
extends RefCounted
## Assembles small village cottages from the Kenney Fantasy Town Kit's 1 m modular
## wall and roof pieces. Returns a list of {mesh, transform} in kit units (1 cell = 1 m);
## WorldBuilder scales the cottage root by UNIT.

const TOWN_DIR: String = "res://assets/thirdparty/kenney_fantasy_town_kit/models/glb_format/"
const UNIT: float = 1.9
const WALL_ROWS: int = 2

static var _cache: Dictionary = {}


static func build(width: int, depth: int, style: String) -> Array:
	var pieces: Array = []
	var wood: bool = style == "wood"
	var names: Dictionary = {
		"plain": "wall-wood" if wood else "wall",
		"win_shutters": "wall-wood-window-shutters" if wood else "wall-window-shutters",
		"win_small": "wall-wood-window-small" if wood else "wall-window-small",
		"door": "wall-wood-doorway-square" if wood else "wall-doorway-square",
	}
	var door_x: float = -0.5 if width % 2 == 0 else 0.0

	for ix in width:
		for iz in depth:
			var cx: float = float(ix) - float(width - 1) * 0.5
			var cz: float = float(iz) - float(depth - 1) * 0.5

			# South wall (faces +Z, towards the plaza in most placements).
			if iz == depth - 1:
				var south_is_door: bool = is_equal_approx(cx, door_x)
				_add_wall(pieces, names, cx, cz + 0.5, 90.0, 0, south_is_door, ix + iz * 2)
				_add_wall(pieces, names, cx, cz + 0.5, 90.0, 1, false, ix * 5 + iz)
			# North wall.
			if iz == 0:
				_add_wall(pieces, names, cx, cz - 0.5, -90.0, 0, false, ix + 1)
				_add_wall(pieces, names, cx, cz - 0.5, -90.0, 1, false, ix * 7 + iz + 2)
			# East wall.
			if ix == width - 1:
				_add_wall(pieces, names, cx + 0.5, cz, 0.0, 0, false, iz + 3)
				_add_wall(pieces, names, cx + 0.5, cz, 0.0, 1, false, iz * 3 + 1)
			# West wall.
			if ix == 0:
				_add_wall(pieces, names, cx - 0.5, cz, 180.0, 0, false, iz + 2)
				_add_wall(pieces, names, cx - 0.5, cz, 180.0, 1, false, iz * 5 + 3)

	# Gable roof: ridge along Z at x = 0 (even widths only).
	for ix in width:
		var cx: float = float(ix) - float(width - 1) * 0.5
		var piece_name: String = "roof-high-gable"
		var rot: float = 0.0
		if cx < -0.01:
			rot = 0.0
		elif cx > 0.01:
			rot = 180.0
		else:
			piece_name = "roof-high-gable-top"
			rot = 0.0
		for iz in depth:
			var cz: float = float(iz) - float(depth - 1) * 0.5
			_add(pieces, piece_name, Vector3(cx, WALL_ROWS, cz), rot)

	return pieces


static func _add_wall(pieces: Array, names: Dictionary, x: float, z: float, rot_deg: float, row: int, is_door: bool, seed_i: int) -> void:
	var piece_name: String
	if is_door:
		piece_name = String(names["door"])
	elif row == 1:
		piece_name = String(names["win_small"]) if seed_i % 3 == 0 else String(names["plain"])
	else:
		match posmod(seed_i, 4):
			0:
				piece_name = String(names["win_shutters"])
			2:
				piece_name = String(names["win_small"])
			_:
				piece_name = String(names["plain"])
	_add(pieces, piece_name, Vector3(x, float(row), z), rot_deg)


static func _add(pieces: Array, piece_name: String, pos: Vector3, rot_deg: float) -> void:
	var mesh: Mesh = _mesh(piece_name)
	if mesh == null:
		return
	var basis := Basis(Vector3.UP, deg_to_rad(rot_deg))
	pieces.append({"mesh": mesh, "transform": Transform3D(basis, pos)})


static func _mesh(piece_name: String) -> Mesh:
	if _cache.has(piece_name):
		return _cache[piece_name]
	var mesh: Mesh = null
	var path: String = TOWN_DIR + piece_name + ".glb"
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			var inst := packed.instantiate()
			var found := _find_mesh(inst)
			if found != null:
				mesh = found.mesh
			inst.free()
	if mesh == null:
		push_warning("CottageKit: missing piece %s (run scripts/fetch_assets.sh)" % path)
	_cache[piece_name] = mesh
	return mesh


static func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh(child)
		if found != null:
			return found
	return null
