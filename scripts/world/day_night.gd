class_name DayNightCycle
extends Node3D
## Drives the sun, the moon, the sky, ambient light, fog and the stars over a 24 hour day.

signal hour_changed(hour: float)

@export var sun_path: NodePath
@export var moon_path: NodePath
@export var environment_path: NodePath
@export var stars_path: NodePath

@export var day_length_seconds: float = 300.0
@export_range(0.0, 24.0, 0.01) var time_of_day: float = 16.4
@export var auto_advance: bool = true
@export var allow_skip: bool = true
@export var skip_multiplier: float = 16.0

const NIGHT_TOP := Color(0.022, 0.045, 0.13)
const DAY_TOP := Color(0.19, 0.43, 0.82)
const NIGHT_HORIZON := Color(0.06, 0.1, 0.22)
const DAY_HORIZON := Color(0.62, 0.78, 0.92)
const DUSK_HORIZON := Color(0.98, 0.46, 0.22)
const DUSK_TOP := Color(0.25, 0.22, 0.45)
const SUN_NOON := Color(1.0, 0.96, 0.88)
const SUN_DUSK := Color(1.0, 0.55, 0.3)
const MOON_COLOR := Color(0.55, 0.68, 0.98)
const NIGHT_AMBIENT := Color(0.24, 0.32, 0.58)
const DAY_AMBIENT := Color(0.56, 0.64, 0.8)

var sun: DirectionalLight3D
var moon: DirectionalLight3D
var world_env: WorldEnvironment
var env: Environment
var sky_mat: ProceduralSkyMaterial
var stars_material: ShaderMaterial

## 0 = full day, 1 = full night. Read by the HUD and world scripts.
var night_factor: float = 0.0
var _last_hour: int = -1


func _ready() -> void:
	sun = get_node_or_null(sun_path) as DirectionalLight3D
	moon = get_node_or_null(moon_path) as DirectionalLight3D
	world_env = get_node_or_null(environment_path) as WorldEnvironment
	var stars_node := get_node_or_null(stars_path) as GeometryInstance3D
	if world_env != null:
		env = world_env.environment
		if env != null and env.sky != null:
			sky_mat = env.sky.sky_material as ProceduralSkyMaterial
	if stars_node != null:
		stars_material = stars_node.material_override as ShaderMaterial
	if moon != null:
		moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_apply()


func _process(delta: float) -> void:
	if not auto_advance:
		return
	var speed: float = 24.0 / maxf(day_length_seconds, 1.0)
	if allow_skip and Input.is_action_pressed(&"skip_time"):
		speed *= skip_multiplier
	time_of_day = fposmod(time_of_day + delta * speed, 24.0)
	_apply()


## Jump forward by a number of hours (used by tests and later by campfires).
func advance_hours(hours: float) -> void:
	time_of_day = fposmod(time_of_day + hours, 24.0)
	_apply()


func is_night() -> bool:
	return night_factor > 0.55


func clock_text() -> String:
	var total_minutes: int = int(time_of_day * 60.0)
	var hh: int = (total_minutes / 60) % 24
	var mm: int = total_minutes % 60
	return "%02d:%02d" % [hh, mm]


func _apply() -> void:
	# Solar elevation: 0 at 06:00, PI/2 at noon, PI at 18:00, 3PI/2 at midnight.
	var el: float = (time_of_day - 6.0) / 24.0 * TAU
	var h: float = sin(el)
	var day: float = smoothstep(-0.1, 0.22, h)
	var dusk: float = (1.0 - smoothstep(0.0, 0.34, absf(h))) * smoothstep(-0.4, 0.05, h)
	night_factor = 1.0 - day

	if sun != null:
		sun.rotation = Vector3(-el, deg_to_rad(-32.0), 0.0)
		sun.light_energy = clampf(h * 1.8, 0.0, 1.5)
		sun.light_color = SUN_DUSK.lerp(SUN_NOON, smoothstep(0.03, 0.32, h))
		sun.visible = h > -0.07
	if moon != null:
		moon.rotation = Vector3(-(el + PI), deg_to_rad(140.0), 0.0)
		moon.light_energy = clampf(-h * 2.0, 0.0, 0.9)
		moon.light_color = MOON_COLOR
		moon.visible = h < 0.07

	var top: Color = NIGHT_TOP.lerp(DAY_TOP, day).lerp(DUSK_TOP, dusk * 0.42)
	var horizon: Color = NIGHT_HORIZON.lerp(DAY_HORIZON, day).lerp(DUSK_HORIZON, dusk * 0.72)

	if sky_mat != null:
		sky_mat.sky_top_color = top
		sky_mat.sky_horizon_color = horizon
		sky_mat.sky_curve = 0.11
		sky_mat.sky_energy_multiplier = lerpf(0.8, 1.0, day)
		sky_mat.ground_bottom_color = NIGHT_TOP.lerp(Color(0.09, 0.12, 0.15), day)
		sky_mat.ground_horizon_color = horizon.darkened(0.12)
		sky_mat.ground_curve = 0.06
		sky_mat.sun_angle_max = 14.0
		sky_mat.sun_curve = 0.08

	if env != null:
		env.ambient_light_color = NIGHT_AMBIENT.lerp(DAY_AMBIENT, day).lerp(DUSK_HORIZON, dusk * 0.1)
		env.ambient_light_energy = lerpf(0.6, 0.92, day)
		env.fog_light_color = horizon
		env.fog_density = lerpf(0.0026, 0.0009, day) + dusk * 0.0011
		env.fog_sky_affect = lerpf(0.45, 0.25, day)
		env.background_energy_multiplier = lerpf(0.75, 1.0, day)
		env.tonemap_exposure = lerpf(1.08, 1.0, day)

	if stars_material == null:
		var stars_node := get_node_or_null(stars_path) as GeometryInstance3D
		if stars_node != null:
			stars_material = stars_node.material_override as ShaderMaterial
	if stars_material != null:
		stars_material.set_shader_parameter("star_opacity", pow(night_factor, 1.6))

	var hour: int = int(time_of_day)
	if hour != _last_hour:
		_last_hour = hour
		hour_changed.emit(time_of_day)
