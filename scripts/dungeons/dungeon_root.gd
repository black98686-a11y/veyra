extends "res://scripts/dungeons/dungeon.gd"
## Shared dungeon scene root: spawns the player, HUD, boss and enemies.

class_name VeyraDungeonRoot

var _spawned_boss: bool = false
var _build_mode: bool = false

func _ready() -> void:
	if not _build_mode:
		_spawn_player()
		_spawn_hud()
		_spawn_boss()
		_spawn_enemies()
	super._ready()

func _spawn_player() -> void:
	if get_node_or_null("Player") != null:
		return
	var ps = load("res://scenes/player/player.tscn")
	if ps == null:
		return
	var p = ps.instantiate()
	p.name = "Player"
	p.position = entrance_pos
	add_child(p)

func _spawn_hud() -> void:
	if get_node_or_null("HUD") != null:
		return
	var hud = (load("res://scripts/ui/hud.gd") as Script).new()
	hud.name = "HUD"
	add_child(hud)
	if hud != null and hud.has_method("set_objective"):
		hud.set_objective(dungeon_name + "\n" + dungeon_objective)

func _spawn_boss() -> void:
	if _spawned_boss:
		return
	if boss_scene == "" or not ResourceLoader.exists(boss_scene):
		return
	if get_node_or_null("Boss") != null:
		return
	var bs = load(boss_scene)
	if bs == null:
		return
	var b = bs.instantiate() if bs is PackedScene else bs.new()
	if b == null:
		return
	b.name = "Boss"
	# place in boss room area (last room)
	var room_index := rooms.size() - 1
	var z := float(room_index) * 8.0
	b.position = Vector3(0, 0, z)
	add_child(b)
	_spawned_boss = true

func _spawn_enemies() -> void:
	if enemy_scenes.is_empty():
		return
	var room_index := rooms.size() - 2 if rooms.size() >= 2 else 0
	var z := float(room_index) * 8.0
	var count := 0
	for es in enemy_scenes:
		if count >= 2:
			break
		if not ResourceLoader.exists(es):
			continue
		var s = load(es)
		if s == null:
			continue
		for i in range(2 - count):
			if count >= 2:
				break
			var e = s.instantiate() if s is PackedScene else s.new()
			if e == null:
				continue
			e.name = "Enemy%d" % count
			e.position = Vector3(2.0 + float(count), 0, z)
			add_child(e)
			count += 1
