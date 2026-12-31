extends Node
## Player options: audio volumes, mouse / gamepad sensitivity, Y inversion and fullscreen.
## Stored in user://settings.cfg and applied immediately when changed.

signal changed

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_SENSITIVITY := 0.0022
const DEFAULT_GAMEPAD_SENSITIVITY := 2.6

var master_volume: float = 0.9
var music_volume: float = 0.7
var sfx_volume: float = 0.9
var ambience_volume: float = 0.8
var ui_volume: float = 0.9
var mouse_sensitivity: float = DEFAULT_SENSITIVITY
var gamepad_sensitivity: float = DEFAULT_GAMEPAD_SENSITIVITY
var invert_y: bool = false
var fullscreen: bool = false
var camera_shake: bool = true
var motion_blur: bool = true
var ui_scale: float = 1.0
var reduced_flashing: bool = false


func _ready() -> void:
	load_settings()
	apply_audio()
	apply_display()


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	master_volume = clampf(float(config.get_value("audio", "master", master_volume)), 0.0, 1.0)
	music_volume = clampf(float(config.get_value("audio", "music", music_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("audio", "sfx", sfx_volume)), 0.0, 1.0)
	ambience_volume = clampf(float(config.get_value("audio", "ambience", ambience_volume)), 0.0, 1.0)
	ui_volume = clampf(float(config.get_value("audio", "ui", ui_volume)), 0.0, 1.0)
	mouse_sensitivity = clampf(float(config.get_value("controls", "mouse_sensitivity", mouse_sensitivity)), 0.0004, 0.01)
	gamepad_sensitivity = clampf(float(config.get_value("controls", "gamepad_sensitivity", gamepad_sensitivity)), 0.5, 7.0)
	invert_y = bool(config.get_value("controls", "invert_y", invert_y))
	fullscreen = bool(config.get_value("video", "fullscreen", fullscreen))
	camera_shake = bool(config.get_value("accessibility", "camera_shake", camera_shake))
	motion_blur = bool(config.get_value("accessibility", "motion_blur", motion_blur))
	ui_scale = clampf(float(config.get_value("accessibility", "ui_scale", ui_scale)), 0.8, 1.5)
	reduced_flashing = bool(config.get_value("accessibility", "reduced_flashing", reduced_flashing))


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.set_value("audio", "ambience", ambience_volume)
	config.set_value("audio", "ui", ui_volume)
	config.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("controls", "gamepad_sensitivity", gamepad_sensitivity)
	config.set_value("controls", "invert_y", invert_y)
	config.set_value("video", "fullscreen", fullscreen)
	config.set_value("accessibility", "camera_shake", camera_shake)
	config.set_value("accessibility", "motion_blur", motion_blur)
	config.set_value("accessibility", "ui_scale", ui_scale)
	config.set_value("accessibility", "reduced_flashing", reduced_flashing)
	config.save(SETTINGS_PATH)


## Call after changing any value from the settings menu.
func commit() -> void:
	save_settings()
	apply_audio()
	apply_display()
	changed.emit()


func apply_audio() -> void:
	_set_bus_volume(&"Master", master_volume)
	_set_bus_volume(&"Music", music_volume)
	_set_bus_volume(&"SFX", sfx_volume)
	_set_bus_volume(&"Ambient", ambience_volume)
	_set_bus_volume(&"UI", ui_volume)


func apply_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var wanted := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != wanted:
		DisplayServer.window_set_mode(wanted)


func reset_to_defaults() -> void:
	master_volume = 0.9
	music_volume = 0.7
	sfx_volume = 0.9
	ambience_volume = 0.8
	ui_volume = 0.9
	mouse_sensitivity = DEFAULT_SENSITIVITY
	gamepad_sensitivity = DEFAULT_GAMEPAD_SENSITIVITY
	invert_y = false
	camera_shake = true
	motion_blur = true
	ui_scale = 1.0
	reduced_flashing = false
	commit()


func _set_bus_volume(bus_name: StringName, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	AudioServer.set_bus_mute(index, linear <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(clampf(linear, 0.001, 1.0)))
