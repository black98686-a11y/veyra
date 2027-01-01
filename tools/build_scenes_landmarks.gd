extends RefCounted
## Landmark / player scene building helpers split out of build_scenes.gd.

const PLAYER_PATH := "res://scenes/player/player.tscn"
const KAYKIT_ROGUE := "res://assets/thirdparty/kaykit_adventurers/Characters/gltf/Rogue_Hooded.glb"


static func build_player() -> Array[String]:
	var failures: Array[String] = []
	var root := CharacterBody3D.new()
	root.name = "Player"
	root.set_script(load("res://scripts/player/player.gd"))
	root.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	root.floor_max_angle = deg_to_rad(48.0)
	root.floor_snap_length = 0.35
	root.collision_layer = 2
	root.collision_mask = 1
	root.set("camera_rig_path", NodePath("CameraRig"))
	root.set("visual_path", NodePath("Visual"))
	root.set("model_path", NodePath("Visual/Model"))
	root.set("lantern_light_path", NodePath("Visual/LanternPivot/LanternRoot/LanternLight"))

	# Collision capsule.
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.15
	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	collision.shape = capsule
	collision.position = Vector3(0.0, 0.58, 0.0)
	root.add_child(collision)

	# Visual root (rotates towards the movement direction).
	var visual := Node3D.new()
	visual.name = "Visual"
	root.add_child(visual)

	# KayKit hooded rogue, scaled to about 1.2 m tall. Rotated so it faces -Z.
	var model: Node3D = null
	if ResourceLoader.exists(KAYKIT_ROGUE):
		model = (load(KAYKIT_ROGUE) as PackedScene).instantiate() as Node3D
	else:
		failures.append("missing character model " + KAYKIT_ROGUE)
	if model != null:
		model.name = "Model"
		model.scale = Vector3.ONE * 0.52
		model.rotation.y = PI
		visual.add_child(model)

	# Hand lantern: small metal frame, ember core and a warm light.
	var pivot := Node3D.new()
	pivot.name = "LanternPivot"
	pivot.position = Vector3(0.4, 0.58, -0.12)
	visual.add_child(pivot)

	var lantern_root := Node3D.new()
	lantern_root.name = "LanternRoot"
	pivot.add_child(lantern_root)

	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.17, 0.15, 0.13)
	metal.metallic = 0.65
	metal.roughness = 0.42

	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(1.0, 0.72, 0.36)
	ember.emission_enabled = true
	ember.emission = Color(1.0, 0.62, 0.26)
	ember.emission_energy_multiplier = 5.0

	var base_cyl := CylinderMesh.new()
	base_cyl.top_radius = 0.075
	base_cyl.bottom_radius = 0.085
	base_cyl.height = 0.035
	base_cyl.radial_segments = 12
	_add_mesh(lantern_root, "LanternBase", base_cyl, metal, Transform3D(Basis(), Vector3(0.0, -0.085, 0.0)))

	var cage := CylinderMesh.new()
	cage.top_radius = 0.072
	cage.bottom_radius = 0.072
	cage.height = 0.15
	cage.radial_segments = 10
	cage.cap_top = false
	cage.cap_bottom = false
	var cage_mat := StandardMaterial3D.new()
	cage_mat.albedo_color = Color(0.2, 0.18, 0.15, 0.35)
	cage_mat.metallic = 0.5
	cage_mat.roughness = 0.35
	cage_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_mesh(lantern_root, "LanternGlass", cage, cage_mat, Transform3D(Basis(), Vector3(0.0, 0.0, 0.0)))

	var flame := SphereMesh.new()
	flame.radius = 0.045
	flame.height = 0.11
	flame.radial_segments = 12
	flame.rings = 6
	_add_mesh(lantern_root, "LanternFlame", flame, ember, Transform3D(Basis(), Vector3(0.0, -0.005, 0.0)))

	var cap := CylinderMesh.new()
	cap.top_radius = 0.03
	cap.bottom_radius = 0.085
	cap.height = 0.06
	cap.radial_segments = 12
	_add_mesh(lantern_root, "LanternCap", cap, metal, Transform3D(Basis(), Vector3(0.0, 0.108, 0.0)))

	var handle := TorusMesh.new()
	handle.inner_radius = 0.05
	handle.outer_radius = 0.068
	handle.rings = 16
	handle.ring_segments = 8
	_add_mesh(lantern_root, "LanternHandle", handle, metal, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.19, 0.0)))

	var light := OmniLight3D.new()
	light.name = "LanternLight"
	light.light_color = Color(1.0, 0.68, 0.38)
	light.light_energy = 1.7
	light.omni_range = 9.5
	light.omni_attenuation = 1.35
	light.shadow_enabled = false
	light.position = Vector3(0.0, 0.0, 0.0)
	lantern_root.add_child(light)

	# Camera rig.
	var rig := Node3D.new()
	rig.name = "CameraRig"
	rig.position = Vector3(0.0, 1.3, 0.0)
	rig.set_script(load("res://scripts/player/camera_rig.gd"))
	rig.set("target_path", NodePath(".."))
	rig.set("follow_height", 1.35)
	rig.set("start_yaw_deg", 0.0)
	rig.set("start_pitch_deg", -13.0)
	rig.set("field_of_view", 68.0)
	root.add_child(rig)

	_save_scene(root, PLAYER_PATH, failures)
	return failures




static func _add_mesh(parent: Node, node_name: String, mesh: Mesh, material: Material, xform: Transform3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = material
	mi.transform = xform
	parent.add_child(mi)
	return mi

static func _set_owner_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		if child.scene_file_path.is_empty():
			_set_owner_recursive(child, owner_root)

static func _save_scene(root: Node, path: String, failures: Array[String]) -> void:
	_set_owner_recursive(root, root)
	var packed := PackedScene.new()
	var pack_error := packed.pack(root)
	if pack_error != OK:
		failures.append("pack(%s) failed: %d" % [path, pack_error])
		root.free()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var save_error := ResourceSaver.save(packed, path)
	if save_error != OK:
		failures.append("save(%s) failed: %d" % [path, save_error])
	else:
		print("[build_scenes] wrote %s (%d bytes)" % [path, FileAccess.open(path, FileAccess.READ).get_length()])
	root.free()
