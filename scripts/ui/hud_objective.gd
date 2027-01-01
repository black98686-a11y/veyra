class_name VeyraHudObjective
extends "res://scripts/ui/hud_root.gd"
## Objective line and compass concerns of the HUD.


func _build_objective(root: Control) -> void:
	var quest_card := PanelContainer.new()
	quest_card.name = "QuestCard"
	quest_card.custom_minimum_size = Vector2(300, 0)
	quest_card.position = Vector2(20, 20)
	var quest_vbox := VBoxContainer.new()
	quest_vbox.add_theme_constant_override("separation", 4)
	quest_card.add_child(quest_vbox)
	var title := VeyraTheme.label("QUEST", 14, VeyraTheme.COLOR_GOLD_BRIGHT)
	quest_vbox.add_child(title)
	objective_label = VeyraTheme.label("", 16, VeyraTheme.COLOR_TEXT, true)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size = Vector2(280, 0)
	quest_vbox.add_child(objective_label)
	root.add_child(quest_card)


func set_objective(text: String) -> void:
	if objective_label != null:
		objective_label.text = text


func set_compass(yaw_rad: float) -> void:
	if compass_label == null:
		return
	var deg: float = rad_to_deg(yaw_rad)
	var dirs: Array[String] = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var idx: int = int(round(deg / 45.0)) % 8
	if idx < 0:
		idx += 8
	var text: String = dirs[idx]
	if compass_label.text != text:
		compass_label.text = text
