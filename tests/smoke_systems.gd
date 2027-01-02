extends RefCounted
class_name SmokeSystems

static func run(t: Node) -> void:

		# --- Test level ---
		var test_level_packed := load("res://scenes/world/test_level.tscn") as PackedScene
		t._check(test_level_packed != null, "test level scene loads")
		if test_level_packed != null:
			var tl := test_level_packed.instantiate()
			t._check(tl != null, "test level instantiates")
			if tl != null:
				t.add_child(tl)
				await t.get_tree().process_frame
				await t.get_tree().process_frame
				var tl_player := tl.get_node_or_null("Player") as LanternBearer
				t._check(tl_player != null, "test level has player instance")
				tl.queue_free()
				await t.get_tree().process_frame

		# --- Anim check ---
		var anim_check_packed := load("res://tests/anim_check.tscn") as PackedScene
		t._check(anim_check_packed != null, "anim check scene loads")

		# --- Enemy data split ---
		var _eidx_file = FileAccess.open("res://data/enemies/index.json", FileAccess.READ)
		var _eidx_txt = _eidx_file.get_as_text() if _eidx_file != null else ""
		if _eidx_file != null:
			_eidx_file.close()
		var _eidx_parsed = JSON.parse_string(_eidx_txt)
		var _enemy_files: Array = _eidx_parsed if _eidx_parsed is Array else []
		var _enemy_count := 0
		for _ef in _enemy_files:
			var _efile = FileAccess.open("res://data/enemies/" + str(_ef), FileAccess.READ)
			var _etxt = _efile.get_as_text() if _efile != null else ""
			if _efile != null:
				_efile.close()
			var _eparsed = JSON.parse_string(_etxt)
			if _eparsed is Array:
				_enemy_count += _eparsed.size()
		t._check(_enemy_count == 125, "enemy count after split is 125 (got %d)" % _enemy_count)

		# --- Item data split ---
		var _iidx_file = FileAccess.open("res://data/items/index.json", FileAccess.READ)
		var _iidx_txt = _iidx_file.get_as_text() if _iidx_file != null else ""
		if _iidx_file != null:
			_iidx_file.close()
		var _iidx_parsed = JSON.parse_string(_iidx_txt)
		var _item_files: Array = _iidx_parsed if _iidx_parsed is Array else []
		var _item_count := 0
		for _ifn in _item_files:
			var _ifile = FileAccess.open("res://data/items/" + str(_ifn), FileAccess.READ)
			var _itxt = _ifile.get_as_text() if _ifile != null else ""
			if _ifile != null:
				_ifile.close()
			var _iparsed = JSON.parse_string(_itxt)
			if _iparsed is Dictionary and _iparsed.has("items"):
				_item_count += (_iparsed["items"] as Dictionary).size()
		t._check(_item_count == 110, "item count after split is 110 (got %d)" % _item_count)
