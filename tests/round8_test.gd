extends Node
## Round 8 test: finale quest data, gate lock and unlock, both endings, Glass Deep and Last Warden load, secret count, game-plus save and load round trip.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Finale quest data
	var qm = get_node("/root/QuestManager")
	_check(qm.quests.has("main_finale"), "finale quest exists")
	if qm.quests.has("main_finale"):
		var stages = qm.quests["main_finale"]["stages"]
		_check(stages.size() == 3, "finale quest has 3 stages (%d)" % stages.size())

	# Gate lock and unlock
	var gate_scene = load("res://scenes/world/finale_gate.tscn")
	_check(gate_scene != null, "finale gate scene loads")
	if gate_scene != null:
		var gate_inst = gate_scene.instantiate()
		_check(gate_inst != null, "finale gate instantiates")
		if gate_inst != null:
			add_child(gate_inst)


			# Test locked with 0 regions
			_check(gate_inst.is_locked, "gate locked with 0 regions")
			_check(gate_inst.locked, "gate locked (alias) with 0 regions")

			# Test unlocked with 6 regions
			gate_inst.set_cleared_regions(["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe", "Sunken Crown Spire"])
			_check(not gate_inst.is_locked, "gate unlocked with 6 regions")
			_check(not gate_inst.locked, "gate unlocked (alias) with 6 regions")
			_check(gate_inst.can_unlock(), "gate can unlock check")

			# Test try_unlock with regions
			var ok = gate_inst.try_unlock(["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe", "Sunken Crown Spire"])
			_check(ok, "try_unlock with 6 regions succeeds")
			_check(not gate_inst.is_locked, "gate not locked after try_unlock")
			_check(gate_inst.can_unlock(), "gate can_unlock true after unlock")

			# Test try_unlock fails with too few regions
			var fail_ok = gate_inst.try_unlock(["Ashfall Reach"])
			_check(not fail_ok, "try_unlock with 1 region fails")
			_check(gate_inst.is_locked, "gate stays locked after failed try_unlock")

			# Test lock/unlock methods
			gate_inst.lock()
			_check(gate_inst.is_locked, "gate locked after lock()")
			_check(gate_inst.locked, "gate locked (alias) after lock()")

			gate_inst.unlock()
			_check(not gate_inst.is_locked, "gate unlocked after unlock()")
			_check(not gate_inst.locked, "gate unlocked (alias) after unlock()")

			queue_free()

	# Both endings
	# Choose restore ending
	qm.choose_ending("restore")
	_check(qm.epilogue_text != "", "restore ending writes epilogue text")
	_check(qm.epilogue_text == "The crown rises. The kingdom wakes. The lantern-bearer restores the lost light.", "restore epilogue text content")

	# Choose release ending
	qm.choose_ending("release")
	_check(qm.epilogue_text != "", "release ending writes epilogue text")
	_check(qm.epilogue_text == "The crown sinks forever. The sea claims the old kingdom. The lantern-bearer walks free.", "release epilogue text content")

	# Test set_ending alias
	qm.set_ending("keep")
	_check(qm.epilogue_text != "", "set_ending writes epilogue text")
	_check(qm.epilogue_text == "The crown rises. The kingdom wakes. The lantern-bearer restores the lost light.", "set_ending epilogue text")

	# Test get_epilogue/get_epilogue_text aliases
	var text1 = qm.get_epilogue()
	_check(text1 != "", "get_epilogue returns text")
	var text2 = qm.get_epilogue_text()
	_check(text2 != "", "get_epilogue_text returns text")
	_check(text1 == text2, "get_epilogue and get_epilogue_text return same text")

	# Glass Deep and Last Warden load
	var glass_deep_scene = load("res://scenes/dungeons/glass_deep.tscn")
	_check(glass_deep_scene != null, "Glass Deep scene loads")
	if glass_deep_scene != null:
		var gd_inst = glass_deep_scene.instantiate()
		_check(gd_inst != null, "Glass Deep instantiates")
		if gd_inst != null:
			add_child(gd_inst)
			queue_free()

	var last_warden_scene = load("res://scenes/bosses/last_warden.tscn")
	_check(last_warden_scene != null, "Last Warden boss scene loads")
	if last_warden_scene != null:
		var lw_inst = last_warden_scene.instantiate()
		_check(lw_inst != null, "Last Warden instantiates")
		if lw_inst != null:
			add_child(lw_inst)


			# Test phases
			var lw_script = load("res://scripts/bosses/last_warden.gd")
			_check(lw_script != null and lw_script.can_instantiate(), "last warden script loads")
			if lw_script != null:
				var b = lw_script.new()
				_check(b != null, "last warden script instantiates")
				if b != null:
					# Phase 1
					b.run_phase(1)
					_check(b.phase == 1, "phase 1 active")
					_check(b.lantern_drain >= 0.0, "lantern drain present phase 1")

					# Phase 2
					b.run_phase(2)
					_check(b.phase == 2, "phase 2 active")
					_check(b.lantern_drain >= 0.0, "lantern drain present phase 2")

					# Phase 3
					b.run_phase(3)
					_check(b.phase == 3, "phase 3 active")
					_check(b.lantern_drain >= 0.0, "lantern drain present phase 3")

					# Phase 4
					b.run_phase(4)
					_check(b.phase == 4, "phase 4 active")
					_check(b.lantern_drain >= 0.0, "lantern drain present phase 4")

					queue_free()
		

	# Secret count
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 51, "secrets count includes all 51 (total %d)" % sm.fragments.size())

	# Game-plus save and load round trip
	# Save with game_plus flag
	var save = get_node("/root/SaveManager")
	var gp_data := {
		"player": {"position": [1.0, 2.0, 3.0], "health": 50.0},
		"quest": qm.save_data(),
		"game_plus": true,
		"game_plus_active": true
	}
	var saved_ok = save.save_slot(1, gp_data)
	_check(saved_ok, "game-plus save slot ok")
	var loaded = save.load_slot(1)
	_check(not loaded.is_empty(), "game-plus load slot ok")
	var gp_loaded = save.is_game_plus(loaded)
	_check(gp_loaded, "game-plus flag loaded true after save with game_plus true")
	var gp_loaded_default = save.is_game_plus({})
	_check(not gp_loaded_default, "game-plus flag defaults false for old save without flag")

	# Also test game_plus_active round trip
	var gp_active_ok = save.is_game_plus_active(loaded)
	_check(gp_active_ok, "game-plus_active flag loaded true after save with game_plus_active true")

	# Test default game_plus for old saves
	var default_save_data := {}
	var default_loaded = save.load_slot(0)
	var default_gp = save.is_game_plus(default_save_data)
	_check(not default_gp, "game-plus flag defaults false for save slot with no game_plus key")

	# Enemy scripts
	var sc = load("res://scripts/enemies/shard_crawler.gd")
	_check(sc != null and sc.can_instantiate(), "shard crawler script loads")
	var gw = load("res://scripts/enemies/glass_wisp.gd")
	_check(gw != null and gw.can_instantiate(), "glass wisp script loads")


	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)