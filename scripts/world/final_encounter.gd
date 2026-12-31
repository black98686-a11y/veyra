extends Node3D
## Scripted final encounter entrance and enemy mix.

@export var encounter_name: String = "Final Encounter"
var started: bool = false
var enemies: Array = []

func start() -> void:
	started = true
	for i in 3:
		enemies.append(load("res://scripts/enemies/shore_crawler.gd"))

func is_cleared() -> bool:
	return started and enemies.is_empty()
