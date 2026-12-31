extends Node
## Dawn ritual ending sequence.

var completed: bool = false
var lost: bool = false
var summary: Dictionary = {}

signal ended

func start(victory: bool) -> void:
	if victory:
		completed = true
		summary = {
			"quests_done": 0,
			"secrets_found": 0,
			"faction_standing": {},
			"game_finished": true
		}
		if has_node("/root/QuestManager"):
			var qm = get_node("/root/QuestManager")
			summary["quests_done"] = qm.completed_quests.size()
			summary["faction_standing"] = qm.faction_standing.duplicate()
		if has_node("/root/SecretManager"):
			summary["secrets_found"] = get_node("/root/SecretManager").collected.size()
		if has_node("/root/SaveManager"):
			get_node("/root/SaveManager").save_slot(0, get_node("/root/SaveManager").collect_state())
		ended.emit()
	else:
		lost = true
		ended.emit()

func epilogue_text() -> String:
	if not completed:
		return "The crown did not rise."
	var bonus := ""
	if has_node("/root/SecretManager") and get_node("/root/SecretManager").epilogue_bonus():
		bonus = " Secret bonus unlocked."
	return "Quests: %d  Secrets: %d%s" % [summary.get("quests_done", 0), summary.get("secrets_found", 0), bonus]
