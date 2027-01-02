extends Node
## Secret fragments loaded from data/secrets.json.

var collected: Array[String] = []
var fragments: Dictionary = {}

signal secret_collected(secret_id: String)

func _ready() -> void:
	for path in ["res://data/secrets.json", "res://data/secrets_russet.json", "res://data/secrets_scarp.json", "res://data/secrets_brine.json", "res://data/secrets_jadethicket.json", "res://data/secrets_fallencity.json", "res://data/secrets_glassfen.json", "res://data/secrets_coppersteps.json", "res://data/secrets_steambasin.json", "res://data/secrets_sporewood.json", "res://data/secrets_sunkensteps.json", "res://data/secrets_saffronsteppe.json", "res://data/secrets_frostquarry.json", "res://data/secrets_glassdesert2.json", "res://data/secrets_copperrain.json", "res://data/secrets_boneplateau.json", "res://data/secrets_ambermarsh.json", "res://data/secrets_weepingcliffs.json", "res://data/secrets_lanternfens.json", "res://data/secrets_ironorchard.json"]:
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null:
			continue
		var txt := f.get_as_text()
		f.close()
		var parsed = JSON.parse_string(txt)
		if parsed is Dictionary and parsed.has("fragments"):
			for k in parsed["fragments"].keys():
				fragments[k] = parsed["fragments"][k]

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
