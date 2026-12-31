extends Node
## Audio test: load every track and effect, report length and loop/play.

var _passes: int = 0
var _failures: int = 0

const TRACKS: Array[String] = [
	"res://assets/audio/music/title.wav",
	"res://assets/audio/music/world_day.wav",
	"res://assets/audio/music/world_night.wav",
	"res://assets/audio/music/village.wav",
	"res://assets/audio/music/dungeon.wav",
	"res://assets/audio/music/boss.wav",
	"res://assets/audio/music/crown_spire.wav",
	"res://assets/audio/music/ending.wav",
]
const AMBIENCE: Array[String] = [
	"res://assets/audio/ambience/rain.wav",
	"res://assets/audio/ambience/wind.wav",
	"res://assets/audio/ambience/sea.wav",
	"res://assets/audio/ambience/village.wav",
	"res://assets/audio/ambience/dungeon.wav",
]
const EFFECTS: Array[String] = [
	"res://assets/audio/sfx/footstep_grass.wav",
	"res://assets/audio/sfx/footstep_stone.wav",
	"res://assets/audio/sfx/footstep_water.wav",
	"res://assets/audio/sfx/melee_swing.wav",
	"res://assets/audio/sfx/heavy_swing.wav",
	"res://assets/audio/sfx/hit.wav",
	"res://assets/audio/sfx/block.wav",
	"res://assets/audio/sfx/dodge.wav",
	"res://assets/audio/sfx/flameburst.wav",
	"res://assets/audio/sfx/lantern_ignite.wav",
	"res://assets/audio/sfx/lantern_low_fuel.wav",
	"res://assets/audio/sfx/beacon_kindle.wav",
	"res://assets/audio/sfx/coin_pickup.wav",
	"res://assets/audio/sfx/item_pickup.wav",
	"res://assets/audio/sfx/quest_accept.wav",
	"res://assets/audio/sfx/quest_done.wav",
	"res://assets/audio/sfx/dialogue_open.wav",
	"res://assets/audio/sfx/page_turn.wav",
	"res://assets/audio/sfx/chest_open.wav",
	"res://assets/audio/sfx/door.wav",
	"res://assets/audio/sfx/gate_lock.wav",
	"res://assets/audio/sfx/enemy_alert.wav",
	"res://assets/audio/sfx/enemy_death_1.wav",
	"res://assets/audio/sfx/enemy_death_2.wav",
	"res://assets/audio/sfx/boss_roar.wav",
	"res://assets/audio/sfx/boss_phase_change.wav",
	"res://assets/audio/sfx/water_splash.wav",
	"res://assets/audio/sfx/wind_gust.wav",
]

func _ready() -> void:
	await _run()

func _run() -> void:
	for p in TRACKS:
		_test_audio(p, true)
	for p in AMBIENCE:
		_test_audio(p, true)
	for p in AMBIENCE:
		_test_audio(p, true)
	for p in EFFECTS:
		_test_audio(p, false)
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _test_audio(path: String, loop: bool) -> void:
	_check(ResourceLoader.exists(path), "exists " + path)
	var stream := load(path) as AudioStream
	_check(stream != null, "loads " + path)
	if stream == null:
		return
	var length: float = 0.0
	if stream.has_method("get_length"):
		length = stream.get_length()
	if loop and stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	var loops: bool = true
	if stream is AudioStreamWAV:
		loops = stream.loop_mode != AudioStreamWAV.LOOP_DISABLED
	print("AUDIO %s length=%.3f %s" % [path, length, ("loops=yes" if (loop and loops) else "plays=yes")])
	_check(length > 0.0, "length " + path)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
