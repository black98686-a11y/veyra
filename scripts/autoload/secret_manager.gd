extends Node
## Five hidden collectibles, one per beacon.

var collected: Array[String] = []
var fragments: Dictionary = {
	"secret_1": "The first light remembers the shore.",
	"secret_2": "The crown sank, but its will did not.",
	"secret_3": "Five lights make one dawn.",
	"secret_4": "The bearer carries more than a lantern.",
	"secret_5": "The kingdom wakes when the crown rises."
}

signal secret_collected(secret_id: String)

func _ready() -> void:
	pass

func collect(secret_id: String) -> bool:
	if not fragments.has(secret_id):
		return false
	if collected.has(secret_id):
		return false
	collected.append(secret_id)
	secret_collected.emit(secret_id)
	return true

func get_fragment(secret_id: String) -> String:
	return String(fragments.get(secret_id, ""))

func all_collected() -> bool:
	return collected.size() >= fragments.size()

func epilogue_bonus() -> bool:
	return all_collected()

func to_dict() -> Dictionary:
	return {"collected": collected.duplicate()}

func from_dict(data: Dictionary) -> void:
	collected.clear()
	if data.has("collected") and data["collected"] is Array:
		for s in data["collected"]:
			collected.append(String(s))
