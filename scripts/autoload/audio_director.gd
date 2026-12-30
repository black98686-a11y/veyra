extends Node
## Central sound helper: creates the audio buses, maps short sound names to the
## fetched CC0 packs and plays UI / world sounds through a small player pool.

const KENNEY_DIR: String = "res://assets/thirdparty/"

## Sound name -> file path (relative to assets/thirdparty/).
const SOUNDS: Dictionary = {
	&"ui_hover": "kenney_ui_audio/Audio/rollover2.ogg",
	&"ui_click": "kenney_ui_audio/Audio/click1.ogg",
	&"ui_toggle": "kenney_ui_audio/Audio/switch2.ogg",
	&"ui_confirm": "kenney_interface_sounds/Audio/confirmation_002.ogg",
	&"ui_back": "kenney_interface_sounds/Audio/back_002.ogg",
	&"jump": "kenney_rpg_audio/Audio/cloth1.ogg",
	&"land": "kenney_rpg_audio/Audio/cloth3.ogg",
	&"beacon_chime": "kenney_interface_sounds/Audio/confirmation_004.ogg",
	&"beacon_hum": "kenney_interface_sounds/Audio/bong_001.ogg",
	&"beacon_before": "kenney_rpg_audio/Audio/metalLatch.ogg",
}

## Footstep variants from Kenney RPG Audio (CC0).
const FOOTSTEPS: Array[String] = [
	"kenney_rpg_audio/Audio/footstep00.ogg",
	"kenney_rpg_audio/Audio/footstep01.ogg",
	"kenney_rpg_audio/Audio/footstep02.ogg",
	"kenney_rpg_audio/Audio/footstep03.ogg",
	"kenney_rpg_audio/Audio/footstep04.ogg",
	"kenney_rpg_audio/Audio/footstep05.ogg",
	"kenney_rpg_audio/Audio/footstep06.ogg",
	"kenney_rpg_audio/Audio/footstep07.ogg",
	"kenney_rpg_audio/Audio/footstep08.ogg",
	"kenney_rpg_audio/Audio/footstep09.ogg",
]

const POOL_SIZE: int = 10

var _cache: Dictionary = {}
var _warned: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_player: AudioStreamPlayer


func _enter_tree() -> void:
	_ensure_bus(&"Music", &"Master")
	_ensure_bus(&"SFX", &"Master")
	_ensure_bus(&"Ambient", &"SFX")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameSettings.apply_audio()
	if not DisplayServer.get_name() == "headless" or get_tree() != null:
		for i in POOL_SIZE:
			var player := AudioStreamPlayer.new()
			player.name = "Sfx%d" % i
			player.bus = &"SFX"
			add_child(player)
			_pool.append(player)
		_music_player = AudioStreamPlayer.new()
		_music_player.name = "Music"
		_music_player.bus = &"Music"
		add_child(_music_player)


func has_sound(sound: StringName) -> bool:
	return _resolve(sound) != null


## Plays a named UI / world sound in 2D. Returns true when the sound existed.
func play_ui(sound: StringName, volume_db: float = -4.0, pitch: float = 1.0) -> bool:
	var stream := _resolve(sound)
	if stream == null:
		return false
	if _pool.is_empty():
		return true
	var player := _pool[_next_player]
	_next_player = (_next_player + 1) % _pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()
	return true


## Plays a random footstep sound in 2D.
func play_footstep(volume_db: float = -14.0, pitch: float = 1.0) -> void:
	if _pool.is_empty():
		return
	var rel_path: String = FOOTSTEPS[randi() % FOOTSTEPS.size()]
	var stream := _load_stream(rel_path)
	if stream == null:
		return
	var player := _pool[_next_player]
	_next_player = (_next_player + 1) % _pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch * randf_range(0.92, 1.08)
	player.play()


## Plays a named sound at a world position (3D falloff). The player frees itself.
func play_at(sound: StringName, world_position: Vector3, volume_db: float = 0.0, pitch: float = 1.0, max_distance: float = 45.0) -> void:
	var stream := _resolve(sound)
	if stream == null:
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.bus = &"SFX"
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.max_distance = max_distance
	player.unit_size = 8.0
	scene.add_child(player)
	player.global_position = world_position
	player.finished.connect(player.queue_free)
	player.play()


## Starts looping music from a path relative to assets/thirdparty/. Empty string stops it.
func play_music(rel_path: String, volume_db: float = -8.0) -> void:
	if _music_player == null:
		return
	if rel_path.is_empty():
		_music_player.stop()
		return
	var stream := _load_stream(rel_path)
	if stream == null:
		return
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()


func _resolve(sound: StringName) -> AudioStream:
	if not SOUNDS.has(sound):
		push_warning("AudioDirector: unknown sound '%s'" % sound)
		return null
	return _load_stream(String(SOUNDS[sound]))


func _load_stream(rel_path: String) -> AudioStream:
	if _cache.has(rel_path):
		return _cache[rel_path]
	var full_path := KENNEY_DIR + rel_path
	if not ResourceLoader.exists(full_path):
		if not _warned.has(rel_path):
			_warned[rel_path] = true
			push_warning("AudioDirector: missing audio '%s' (run scripts/fetch_assets.sh)" % full_path)
		_cache[rel_path] = null
		return null
	var stream := load(full_path) as AudioStream
	_cache[rel_path] = stream
	return stream


func _ensure_bus(bus_name: StringName, send_to: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	var index := AudioServer.bus_count
	AudioServer.add_bus(index)
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, send_to)
