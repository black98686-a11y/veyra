extends Node
## Central audio helper: buses, generated music/SFX/ambience, player pools.

const AUDIO_ROOT: String = "res://assets/audio/"

var _cache: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_player: AudioStreamPlayer
var _ambience_players: Dictionary = {}
var _ambience_active: Dictionary = {}
var _current_track: String = ""

const TRACKS: Dictionary = {
	"title": "music/title.wav",
	"world_day": "music/world_day.wav",
	"world_night": "music/world_night.wav",
	"village": "music/village.wav",
	"dungeon": "music/dungeon.wav",
	"boss": "music/boss.wav",
	"crown_spire": "music/crown_spire.wav",
	"ending": "music/ending.wav",
}

const SFX: Dictionary = {
	&"footstep_grass": "sfx/footstep_grass.wav",
	&"footstep_stone": "sfx/footstep_stone.wav",
	&"footstep_water": "sfx/footstep_water.wav",
	&"melee_swing": "sfx/melee_swing.wav",
	&"heavy_swing": "sfx/heavy_swing.wav",
	&"hit": "sfx/hit.wav",
	&"block": "sfx/block.wav",
	&"dodge": "sfx/dodge.wav",
	&"flameburst": "sfx/flameburst.wav",
	&"lantern_ignite": "sfx/lantern_ignite.wav",
	&"lantern_low_fuel": "sfx/lantern_low_fuel.wav",
	&"beacon_kindle": "sfx/beacon_kindle.wav",
	&"coin_pickup": "sfx/coin_pickup.wav",
	&"item_pickup": "sfx/item_pickup.wav",
	&"quest_accept": "sfx/quest_accept.wav",
	&"quest_done": "sfx/quest_done.wav",
	&"dialogue_open": "sfx/dialogue_open.wav",
	&"page_turn": "sfx/page_turn.wav",
	&"chest_open": "sfx/chest_open.wav",
	&"door": "sfx/door.wav",
	&"gate_lock": "sfx/gate_lock.wav",
	&"enemy_alert": "sfx/enemy_alert.wav",
	&"enemy_death_1": "sfx/enemy_death_1.wav",
	&"enemy_death_2": "sfx/enemy_death_2.wav",
	&"boss_roar": "sfx/boss_roar.wav",
	&"boss_phase_change": "sfx/boss_phase_change.wav",
	&"water_splash": "sfx/water_splash.wav",
	&"wind_gust": "sfx/wind_gust.wav",
	&"ui_click": "sfx/page_turn.wav",
	&"ui_hover": "sfx/dialogue_open.wav",
	&"ui_confirm": "sfx/quest_done.wav",
	&"ui_back": "sfx/door.wav",
	&"jump": "sfx/dodge.wav",
	&"land": "sfx/hit.wav",
	&"beacon_chime": "sfx/beacon_kindle.wav",
	&"beacon_hum": "sfx/lantern_low_fuel.wav",
	&"beacon_before": "sfx/gate_lock.wav",
}

const AMBIENCE: Dictionary = {
	"rain": "ambience/rain.wav",
	"wind": "ambience/wind.wav",
	"sea": "ambience/sea.wav",
	"village": "ambience/village.wav",
	"dungeon": "ambience/dungeon.wav",
}

const FOOTSTEPS: Array[String] = [
	"sfx/footstep_grass.wav",
	"sfx/footstep_stone.wav",
	"sfx/footstep_water.wav",
]

const POOL_SIZE: int = 12

func _enter_tree() -> void:
	_ensure_bus(&"Music", &"Master")
	_ensure_bus(&"SFX", &"Master")
	_ensure_bus(&"Ambient", &"Master")
	_ensure_bus(&"UI", &"Master")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameSettings.apply_audio()
	if DisplayServer.get_name() != "headless":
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

var _muted: bool = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed(&"mute"):
		_muted = not _muted
		var idx := AudioServer.get_bus_index(&"Master")
		if idx >= 0:
			AudioServer.set_bus_mute(idx, _muted)

func has_sound(sound: StringName) -> bool:
	return SFX.has(sound)

func play_ui(sound: StringName, volume_db: float = -4.0, pitch: float = 1.0) -> bool:
	var stream := _resolve_sfx(sound)
	if stream == null:
		return false
	if _pool.is_empty():
		return true
	var player := _pool[_next_player]
	_next_player = (_next_player + 1) % _pool.size()
	player.stream = stream
	player.bus = &"UI"
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()
	return true

func play_sfx(sound: StringName, volume_db: float = -6.0, pitch: float = 1.0) -> bool:
	var stream := _resolve_sfx(sound)
	if stream == null:
		return false
	if _pool.is_empty():
		return true
	var player := _pool[_next_player]
	_next_player = (_next_player + 1) % _pool.size()
	player.stream = stream
	player.bus = &"SFX"
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()
	return true

func play_at(sound: StringName, world_position: Vector3, volume_db: float = 0.0, pitch: float = 1.0, max_distance: float = 45.0) -> void:
	var stream := _resolve_sfx(sound)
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

func play_footstep(surface: String = "grass", volume_db: float = -14.0, pitch: float = 1.0) -> void:
	if _pool.is_empty():
		return
	var rel := "sfx/footstep_grass.wav"
	if surface == "stone":
		rel = "sfx/footstep_stone.wav"
	elif surface == "water":
		rel = "sfx/footstep_water.wav"
	var stream := _load_stream(rel)
	if stream == null:
		return
	var player := _pool[_next_player]
	_next_player = (_next_player + 1) % _pool.size()
	player.stream = stream
	player.bus = &"SFX"
	player.volume_db = volume_db
	player.pitch_scale = pitch * randf_range(0.92, 1.08)
	player.play()

func play_track(track_name: String, volume_db: float = -8.0) -> void:
	if not TRACKS.has(track_name):
		return
	if _music_player == null:
		return
	if _current_track == track_name and _music_player.playing:
		return
	_current_track = track_name
	var stream := _load_stream(TRACKS[track_name])
	if stream == null:
		return
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()

func play_music(rel_path: String, volume_db: float = -8.0) -> void:
	if rel_path.is_empty():
		stop_music()
		return
	if TRACKS.has(rel_path):
		play_track(rel_path, volume_db)
		return
	if _music_player == null:
		return
	var stream := _load_stream(rel_path)
	if stream == null:
		return
	_music_player.stream = stream
	_music_player.volume_db = volume_db
	_music_player.play()

func stop_music() -> void:
	if _music_player != null:
		_music_player.stop()
	_current_track = ""

func play_ambience(name: String, volume_db: float = -12.0) -> void:
	if not AMBIENCE.has(name):
		return
	if DisplayServer.get_name() == "headless":
		return
	if _ambience_active.get(name, false):
		var existing := _ambience_players.get(name, null) as AudioStreamPlayer
		if existing != null:
			existing.volume_db = volume_db
		return
	var stream := _load_stream(AMBIENCE[name])
	if stream == null:
		return
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	var player := AudioStreamPlayer.new()
	player.name = "Ambience_%s" % name
	player.bus = &"Ambient"
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	player.play()
	_ambience_players[name] = player
	_ambience_active[name] = true

func stop_ambience(name: String = "") -> void:
	if name.is_empty():
		for key in _ambience_players.keys():
			var p := _ambience_players[key] as AudioStreamPlayer
			if p != null:
				p.stop()
		_ambience_players.clear()
		_ambience_active.clear()
		return
	var player := _ambience_players.get(name, null) as AudioStreamPlayer
	if player != null:
		player.stop()
	_ambience_players.erase(name)
	_ambience_active.erase(name)

func set_ambience_for_weather(weather: String, area: String) -> void:
	var desired: Array[String] = []
	if weather == "rain":
		desired.append("rain")
	elif weather == "wind":
		desired.append("wind")
	else:
		desired.append("sea")
	if area == "village":
		desired.append("village")
	elif area == "dungeon":
		desired.append("dungeon")
	for key in AMBIENCE.keys():
		if desired.has(key):
			var vol := -12.0
			if key == "village":
				vol = -14.0
			elif key == "dungeon":
				vol = -16.0
			play_ambience(key, vol)
		else:
			stop_ambience(key)

func _resolve_sfx(sound: StringName) -> AudioStream:
	if not SFX.has(sound):
		return null
	return _load_stream(String(SFX[sound]))

func _load_stream(rel_path: String) -> AudioStream:
	if _cache.has(rel_path):
		return _cache[rel_path]
	var full_path := AUDIO_ROOT + rel_path
	if not ResourceLoader.exists(full_path):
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
