class_name VeyraBeacon
extends Node3D
## A lost beacon of the drowned kingdom. Built from the Kenney Castle Kit at load time.
## Unlit, it is a dark tower. Kindled, it burns with a fire, a warm light and a sky beam.

signal kindled(beacon: VeyraBeacon)

const CASTLE_DIR: String = "res://assets/thirdparty/kenney_castle_kit/models/glb_format/"
const BEAM_SHADER: String = "res://assets/shaders/beacon_beam.gdshader"
const TOWER_SCALE: float = 3.2
const FLAME_HEIGHT: float = 4.38 * TOWER_SCALE
const INTERACT_RADIUS: float = 6.5

@export var beacon_name: String = "Aurel's Lantern"
@export var start_lit: bool = false

var lit: bool = false
var glow: float = 0.0

var _light: OmniLight3D
var _flame: GPUParticles3D
var _sparks: GPUParticles3D
var _ember: MeshInstance3D
var _ember_material: StandardMaterial3D
var _pillar: MeshInstance3D
var _pillar_material: ShaderMaterial
var _time: float = 0.0
var _piece_cache: Dictionary = {}


func _ready() -> void:
	_build_tower()
	_build_effects()
	if start_lit:
		lit = true
		glow = 1.0
		_apply_glow(0.0)


## True when the player is close enough to kindle this beacon.
func is_player_in_range(player_position: Vector3) -> bool:
	var dx: float = player_position.x - global_position.x
	var dz: float = player_position.z - global_position.z
	return Vector2(dx, dz).length() <= INTERACT_RADIUS and absf(player_position.y - global_position.y) < 8.0


## Lights the beacon without emitting `kindled` (used by the menu backdrop).
func force_lit() -> void:
	lit = true
	glow = 1.0
	_apply_glow(0.0)


## Lights the beacon. Emits `kindled` once; later calls do nothing.
func kindle() -> void:
	if lit:
		return
	lit = true
	kindled.emit(self)


## World position of the flame (for audio and camera hints).
func flame_position() -> Vector3:
	return global_position + Vector3(0.0, FLAME_HEIGHT + 0.6, 0.0)


func _process(delta: float) -> void:
	_time += delta
	if display_glow_needed():
		_apply_glow(delta)


func display_glow_needed() -> bool:
	if lit and glow < 1.0:
		return true
	if not lit and glow > 0.0:
		return true
	return lit


func _apply_glow(delta: float) -> void:
	var target: float = 1.0 if lit else 0.0
	if delta > 0.0:
		glow = move_toward(glow, target, delta * 0.75)
	else:
		glow = target

	var flicker: float = 0.86 + 0.09 * sin(_time * 11.3) + 0.05 * sin(_time * 23.7 + 1.3)
	_light.light_energy = glow * 5.2 * flicker
	_light.visible = glow > 0.01
	_ember_material.emission_energy_multiplier = 0.15 + glow * 9.0 * flicker
	_pillar_material.set_shader_parameter("intensity", glow * (0.9 + 0.1 * sin(_time * 2.1)))
	_pillar.visible = glow > 0.01
	var emitting: bool = glow > 0.05
	if _flame.emitting != emitting:
		_flame.emitting = emitting
	if _sparks.emitting != emitting:
		_sparks.emitting = emitting


func _build_tower() -> void:
	# (piece name, height in kit units, rotation in degrees around Y)
	var pieces: Array = [
		["tower-square-base", 0.0, 0.0],
		["tower-square-mid-door", 1.0, 0.0],
		["tower-square-mid-windows", 2.0, 0.0],
		["tower-square-mid", 3.0, 0.0],
		["tower-square-top", 4.0, 0.0],
	]
	for entry in pieces:
		var piece: Node3D = _instance_piece("castle", String(entry[0]))
		if piece == null:
			continue
		piece.position = Vector3(0.0, float(entry[1]) * TOWER_SCALE, 0.0)
		piece.rotation.y = deg_to_rad(float(entry[2]))
		piece.scale = Vector3.ONE * TOWER_SCALE
		add_child(piece)

	# Pennant flags on the four corners of the gallery.
	var corners: Array[Vector2] = [Vector2(-0.46, -0.46), Vector2(0.46, -0.46), Vector2(0.46, 0.46), Vector2(-0.46, 0.46)]
	for i in corners.size():
		var flag: Node3D = _instance_piece("castle", "flag-pennant" if i % 2 == 0 else "flag")
		if flag == null:
			continue
		flag.position = Vector3(corners[i].x, 4.25, corners[i].y) * TOWER_SCALE
		flag.rotation.y = deg_to_rad(45.0 + 90.0 * float(i))
		flag.scale = Vector3.ONE * TOWER_SCALE
		add_child(flag)

	# Broken ruin walls and boulders around the plateau edge.
	var ruins: Array = [
		["wall-half", Vector3(5.6, 0.0, 2.2), 20.0, 2.2],
		["wall-half", Vector3(6.4, 0.0, 4.2), -12.0, 2.2],
		["wall-pillar", Vector3(-5.8, 0.0, 3.4), 0.0, 2.0],
		["wall-half", Vector3(-6.6, 0.0, 5.2), -35.0, 2.0],
		["rocks-large", Vector3(3.6, 0.0, -5.6), 40.0, 2.6],
		["rocks-large", Vector3(-4.4, 0.0, -5.0), 130.0, 2.0],
		["rocks-large", Vector3(7.4, 0.0, -1.6), 210.0, 1.7],
	]
	for entry in ruins:
		var ruin: Node3D = _instance_piece("castle", String(entry[0]))
		if ruin == null:
			continue
		ruin.position = entry[1]
		ruin.rotation.y = deg_to_rad(float(entry[2]))
		ruin.scale = Vector3.ONE * float(entry[3])
		add_child(ruin)

	# Solid body so the player cannot walk through the tower.
	var body := StaticBody3D.new()
	body.name = "TowerBody"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.1, 14.0, 3.1)
	shape.shape = box
	shape.position = Vector3(0.0, 7.0, 0.0)
	body.add_child(shape)
	add_child(body)


func _build_effects() -> void:
	# Glowing ember bowl on top of the tower.
	_ember = MeshInstance3D.new()
	_ember.name = "Ember"
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 0.75
	_ember.mesh = sphere
	_ember_material = StandardMaterial3D.new()
	_ember_material.albedo_color = Color(0.16, 0.08, 0.05)
	_ember_material.emission_enabled = true
	_ember_material.emission = Color(1.0, 0.55, 0.2)
	_ember_material.emission_energy_multiplier = 0.15
	_ember.material_override = _ember_material
	_ember.position = Vector3(0.0, FLAME_HEIGHT + 0.1, 0.0)
	add_child(_ember)

	# Warm light.
	_light = OmniLight3D.new()
	_light.name = "BeaconLight"
	_light.light_color = Color(1.0, 0.62, 0.3)
	_light.light_energy = 0.0
	_light.omni_range = 46.0
	_light.omni_attenuation = 1.35
	_light.shadow_enabled = true
	_light.shadow_bias = 0.08
	_light.position = Vector3(0.0, FLAME_HEIGHT + 1.4, 0.0)
	_light.visible = false
	add_child(_light)

	# Leap of flame.
	_flame = _make_particles(64, 1.15, 0.55, 9.0, 0.58, 0.95)
	_flame.name = "Flame"
	_flame.position = Vector3(0.0, FLAME_HEIGHT + 0.35, 0.0)
	add_child(_flame)

	# Sparks that rise much higher.
	_sparks = _make_particles(22, 2.4, 3.0, 22.0, 0.06, 0.13)
	_sparks.name = "Sparks"
	_sparks.position = Vector3(0.0, FLAME_HEIGHT + 0.5, 0.0)
	var spark_process := _sparks.process_material as ParticleProcessMaterial
	if spark_process != null:
		spark_process.gravity = Vector3(0.0, 0.6, 0.0)
		spark_process.spread = 22.0
	add_child(_sparks)

	# Sky beam: a tall additive column that marks the beacon from across the island.
	_pillar = MeshInstance3D.new()
	_pillar.name = "SkyBeam"
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 1.5
	cylinder.bottom_radius = 0.7
	cylinder.height = 120.0
	cylinder.radial_segments = 14
	cylinder.rings = 6
	cylinder.cap_top = false
	cylinder.cap_bottom = false
	_pillar.mesh = cylinder
	_pillar_material = ShaderMaterial.new()
	_pillar_material.shader = load(BEAM_SHADER) as Shader
	_pillar_material.set_shader_parameter("intensity", 0.0)
	_pillar.material_override = _pillar_material
	_pillar.position = Vector3(0.0, FLAME_HEIGHT + 60.0, 0.0)
	_pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pillar.visible = false
	add_child(_pillar)


func _make_particles(amount: int, lifetime: float, start_speed: float, end_speed: float, size_min: float, size_max: float) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime * 0.5
	particles.randomness = 0.35
	particles.local_coords = false
	particles.emitting = false
	particles.visibility_aabb = AABB(Vector3(-4.0, -2.0, -4.0), Vector3(8.0, 24.0, 8.0))

	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.42
	process.direction = Vector3(0.0, 1.0, 0.0)
	process.spread = 12.0
	process.initial_velocity_min = start_speed
	process.initial_velocity_max = end_speed
	process.gravity = Vector3(0.0, 1.4, 0.0)
	process.scale_min = size_min
	process.scale_max = size_max
	process.damping_min = 0.2
	process.damping_max = 0.7

	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.12, 0.45, 0.8, 1.0])
	ramp.colors = PackedColorArray([
		Color(1.0, 0.95, 0.7, 0.0),
		Color(1.0, 0.92, 0.6, 1.0),
		Color(1.0, 0.6, 0.2, 0.9),
		Color(0.8, 0.24, 0.06, 0.45),
		Color(0.4, 0.1, 0.04, 0.0),
	])
	var ramp_texture := GradientTexture1D.new()
	ramp_texture.gradient = ramp
	process.color_ramp = ramp_texture
	particles.process_material = process

	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	var flame_material := StandardMaterial3D.new()
	flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	flame_material.billboard_keep_scale = true
	flame_material.vertex_color_use_as_albedo = true
	flame_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flame_material.albedo_texture = _soft_glow_texture()
	flame_material.disable_receive_shadows = true
	flame_material.no_depth_test = false
	quad.material = flame_material
	particles.draw_pass_1 = quad
	return particles


func _soft_glow_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 64
	texture.height = 64
	return texture


func _instance_piece(kit: String, piece_name: String) -> Node3D:
	var key: String = kit + "/" + piece_name
	if not _piece_cache.has(key):
		var path: String = ""
		if kit == "castle":
			path = CASTLE_DIR + piece_name + ".glb"
		var packed: PackedScene = null
		if not path.is_empty() and ResourceLoader.exists(path):
			packed = load(path) as PackedScene
		if packed == null:
			push_warning("VeyraBeacon: missing piece %s (run scripts/fetch_assets.sh)" % path)
			_piece_cache[key] = null
		else:
			_piece_cache[key] = packed
	if _piece_cache[key] == null:
		return null
	var node := (_piece_cache[key] as PackedScene).instantiate() as Node3D
	return node
