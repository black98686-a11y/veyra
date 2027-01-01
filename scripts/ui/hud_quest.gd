class_name VeyraHudQuest
extends "res://scripts/ui/hud_objective.gd"
## Quest tracker and beacon/coin concerns of the HUD.


func _build_quest(root: Control) -> void:
	quest_tracker_label = VeyraTheme.label("", 12, VeyraTheme.COLOR_TEXT_DIM)
	quest_tracker_label.position = Vector2(900, 620)
	quest_tracker_label.custom_minimum_size = Vector2(360, 0)
	quest_tracker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(quest_tracker_label)


func set_beacons(lit_count: int, total: int = TOTAL_BEACONS) -> void:
	if beacons_label != null:
		beacons_label.text = "%d / %d" % [lit_count, total]
	if beacon_progress != null:
		beacon_progress.max_value = float(total)
		beacon_progress.value = float(lit_count)


func set_coins(count: int) -> void:
	if coin_label != null:
		coin_label.text = str(count)
