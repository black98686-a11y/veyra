extends Node3D
var beacon: VeyraBeacon
var player: LanternBearer
var beacons_lit: int = 0

func _ready() -> void:
	beacon = get_node_or_null("Beacon") as VeyraBeacon
	player = get_node_or_null("Player") as LanternBearer
	if beacon != null:
		beacon.kindled.connect(_on_beacon_kindled)

func _on_beacon_kindled(_b: VeyraBeacon) -> void:
	beacons_lit += 1

func fast_travel_to_beacon() -> void:
	if beacon != null and beacon.lit and player != null:
		player.global_position = beacon.flame_position() + Vector3(0.0, -2.0, 0.0)
		player.velocity = Vector3.ZERO

func _interact_text(beacon_label: String) -> String:
	if GameInput.is_using_gamepad():
		return "[X]  Kindle %s" % beacon_label
	return "[E]  Kindle %s" % beacon_label
