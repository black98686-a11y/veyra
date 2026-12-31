extends CanvasLayer
## Epilogue screen summarizing the ending.

var title_label: Label
var summary_label: Label

func _ready() -> void:
	layer = 20
	_build()
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_track("ending")

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	title_label = Label.new()
	title_label.text = "Crown Raised"
	title_label.position = Vector2(500, 200)
	root.add_child(title_label)
	summary_label = Label.new()
	summary_label.position = Vector2(500, 260)
	root.add_child(summary_label)

func show_summary(text: String) -> void:
	if summary_label != null:
		summary_label.text = text
