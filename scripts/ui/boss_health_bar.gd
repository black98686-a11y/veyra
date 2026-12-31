extends CanvasLayer
## Boss health bar at top of screen.

class_name BossHealthBar

var bar: ProgressBar
var label: Label

func _ready() -> void:
	layer = 15
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	label = Label.new()
	label.position = Vector2(540, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(label)
	bar = ProgressBar.new()
	bar.position = Vector2(340, 50)
	bar.custom_minimum_size = Vector2(600, 24)
	bar.max_value = 1.0
	bar.value = 1.0
	root.add_child(bar)

func set_boss(boss) -> void:
	if boss == null:
		return
	label.text = boss.boss_name
	boss.health_bar = self

func update_from(boss) -> void:
	if boss == null or bar == null:
		return
	bar.value = boss.get_health_ratio()
	label.text = "%s  %.0f%%" % [boss.boss_name, boss.get_health_ratio() * 100.0]
