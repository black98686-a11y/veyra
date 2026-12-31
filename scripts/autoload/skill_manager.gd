extends Node
## Small skill tree: six skills, two branches.

var skill_points: int = 0
var unlocked: Array[String] = []

var skills: Array = [
	{"id": "dash_trail", "name": "Dash Trail", "branch": "light", "cost": 1, "description": "Dash leaves a trail of light."},
	{"id": "lantern_burst", "name": "Lantern Burst", "branch": "light", "cost": 1, "description": "Lantern burst stuns nearby enemies.", "requires": "dash_trail"},
	{"id": "lantern_efficiency", "name": "Lantern Efficiency", "branch": "light", "cost": 1, "description": "Lantern fuel lasts longer.", "requires": "lantern_burst"},
	{"id": "counter", "name": "Counter", "branch": "combat", "cost": 1, "description": "Reflects damage on a well-timed block."},
	{"id": "heavy_strike", "name": "Heavy Strike", "branch": "combat", "cost": 1, "description": "Heavy attacks deal more damage.", "requires": "counter"},
	{"id": "iron_will", "name": "Iron Will", "branch": "combat", "cost": 1, "description": "Reduces damage taken.", "requires": "heavy_strike"}
]

signal skill_unlocked(skill_id: String)
signal skill_used(skill_id: String)

func _ready() -> void:
	pass

func get_skill(skill_id: String) -> Dictionary:
	for s in skills:
		if String(s.get("id", "")) == skill_id:
			return s
	return {}

func can_unlock(skill_id: String) -> bool:
	var skill := get_skill(skill_id)
	if skill.is_empty():
		return false
	if unlocked.has(skill_id):
		return false
	if skill_points < int(skill.get("cost", 1)):
		return false
	var req := String(skill.get("requires", ""))
	if req != "" and not unlocked.has(req):
		return false
	return true

func unlock(skill_id: String) -> bool:
	if not can_unlock(skill_id):
		return false
	skill_points -= int(get_skill(skill_id).get("cost", 1))
	unlocked.append(skill_id)
	_apply_passive(skill_id)
	skill_unlocked.emit(skill_id)
	return true

func use(skill_id: String) -> bool:
	if not unlocked.has(skill_id):
		return false
	match skill_id:
		"dash_trail":
			_emit_effect("dash_trail")
		"lantern_burst":
			_emit_effect("lantern_burst")
		"counter":
			_emit_effect("counter")
		_:
			pass
	skill_used.emit(skill_id)
	return true

func _emit_effect(effect: String) -> void:
	if has_node("/root/Player"):
		var p = get_node("/root/Player")
		if p != null and p.has_method("apply_skill_effect"):
			p.apply_skill_effect(effect)

func _apply_passive(skill_id: String) -> void:
	if has_node("/root/Player"):
		var p = get_node("/root/Player")
		if p != null:
			if skill_id == "lantern_efficiency" and "lantern_burn_multiplier" in p:
				p.lantern_burn_multiplier = 0.7
			if skill_id == "iron_will" and "damage_taken_multiplier" in p:
				p.damage_taken_multiplier = 0.8
			if skill_id == "heavy_strike" and "heavy_damage_multiplier" in p:
				p.heavy_damage_multiplier = 1.35

func grant_points(amount: int) -> void:
	skill_points += amount

func to_dict() -> Dictionary:
	return {"skill_points": skill_points, "unlocked": unlocked.duplicate()}

func from_dict(data: Dictionary) -> void:
	if data.has("skill_points"):
		skill_points = int(data["skill_points"])
	if data.has("unlocked") and data["unlocked"] is Array:
		unlocked.clear()
		for s in data["unlocked"]:
			unlocked.append(String(s))
	for s in unlocked:
		_apply_passive(s)
