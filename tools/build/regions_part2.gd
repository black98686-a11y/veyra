extends RefCounted
class_name BuildRegionsPart2


static func build(root: Node3D) -> void:
		var blackglass_coast := Node3D.new()
		blackglass_coast.name = "BlackglassCoast"
		blackglass_coast.position = Vector3(WorldLayout.BLACKGLASS_COAST_CENTER.x, WorldLayout.height_at(WorldLayout.BLACKGLASS_COAST_CENTER.x, WorldLayout.BLACKGLASS_COAST_CENTER.y), WorldLayout.BLACKGLASS_COAST_CENTER.y)
		blackglass_coast.set_script(load("res://scripts/world/blackglass_coast.gd"))
		root.add_child(blackglass_coast)

		var blackglass_cove := Node3D.new()
		blackglass_cove.name = "BlackglassCove"
		blackglass_cove.position = Vector3(WorldLayout.BLACKGLASS_COVE_CENTER.x, WorldLayout.height_at(WorldLayout.BLACKGLASS_COVE_CENTER.x, WorldLayout.BLACKGLASS_COVE_CENTER.y), WorldLayout.BLACKGLASS_COVE_CENTER.y)
		blackglass_cove.set_script(load("res://scripts/world/blackglass_cove.gd"))
		root.add_child(blackglass_cove)

		var mirrorhold := Node3D.new()
		mirrorhold.name = "Mirrorhold"
		mirrorhold.position = Vector3(WorldLayout.MIRRORHOLD_CENTER.x, WorldLayout.height_at(WorldLayout.MIRRORHOLD_CENTER.x, WorldLayout.MIRRORHOLD_CENTER.y), WorldLayout.MIRRORHOLD_CENTER.y)
		mirrorhold.set_script(load("res://scripts/world/mirrorhold.gd"))
		root.add_child(mirrorhold)

		var amber_reach := Node3D.new()
		amber_reach.name = "AmberReach"
		amber_reach.position = Vector3(WorldLayout.AMBER_CENTER.x, WorldLayout.height_at(WorldLayout.AMBER_CENTER.x, WorldLayout.AMBER_CENTER.y), WorldLayout.AMBER_CENTER.y)
		amber_reach.set_script(load("res://scripts/world/amber_reach.gd"))
		root.add_child(amber_reach)

		var amberhollow := Node3D.new()
		amberhollow.name = "Amberhollow"
		amberhollow.position = Vector3(WorldLayout.AMBER_CENTER.x, WorldLayout.height_at(WorldLayout.AMBER_CENTER.x, WorldLayout.AMBER_CENTER.y), WorldLayout.AMBER_CENTER.y)
		amberhollow.set_script(load("res://scripts/world/amberhollow.gd"))
		root.add_child(amberhollow)

		var sable_moor := Node3D.new()
		sable_moor.name = "SableMoor"
		sable_moor.position = Vector3(WorldLayout.SABLE_CENTER.x, WorldLayout.height_at(WorldLayout.SABLE_CENTER.x, WorldLayout.SABLE_CENTER.y), WorldLayout.SABLE_CENTER.y)
		sable_moor.set_script(load("res://scripts/world/sable_moor.gd"))
		root.add_child(sable_moor)

		var lowfen := Node3D.new()
		lowfen.name = "Lowfen"
		lowfen.position = Vector3(WorldLayout.SABLE_CENTER.x, WorldLayout.height_at(WorldLayout.SABLE_CENTER.x, WorldLayout.SABLE_CENTER.y), WorldLayout.SABLE_CENTER.y)
		lowfen.set_script(load("res://scripts/world/lowfen.gd"))
		root.add_child(lowfen)

		var hollow_choir := Node3D.new()
		hollow_choir.name = "HollowChoir"
		hollow_choir.position = Vector3(WorldLayout.HOLLOW_CHOIR_CENTER.x, WorldLayout.height_at(WorldLayout.HOLLOW_CHOIR_CENTER.x, WorldLayout.HOLLOW_CHOIR_CENTER.y), WorldLayout.HOLLOW_CHOIR_CENTER.y)
		hollow_choir.set_script(load("res://scripts/world/hollow_choir.gd"))
		root.add_child(hollow_choir)

		var choirhold := Node3D.new()
		choirhold.name = "Choirhold"
		choirhold.position = Vector3(WorldLayout.HOLLOW_CHOIR_CENTER.x, WorldLayout.height_at(WorldLayout.HOLLOW_CHOIR_CENTER.x, WorldLayout.HOLLOW_CHOIR_CENTER.y), WorldLayout.HOLLOW_CHOIR_CENTER.y)
		choirhold.set_script(load("res://scripts/world/choirhold.gd"))
		root.add_child(choirhold)

		var cinder_dunes := Node3D.new()
		cinder_dunes.name = "CinderDunes"
		cinder_dunes.position = Vector3(WorldLayout.CINDER_DUNES_CENTER.x, WorldLayout.height_at(WorldLayout.CINDER_DUNES_CENTER.x, WorldLayout.CINDER_DUNES_CENTER.y), WorldLayout.CINDER_DUNES_CENTER.y)
		cinder_dunes.set_script(load("res://scripts/world/cinder_dunes.gd"))
		root.add_child(cinder_dunes)

		var sandwatch := Node3D.new()
		sandwatch.name = "Sandwatch"
		sandwatch.position = Vector3(WorldLayout.CINDER_DUNES_CENTER.x, WorldLayout.height_at(WorldLayout.CINDER_DUNES_CENTER.x, WorldLayout.CINDER_DUNES_CENTER.y), WorldLayout.CINDER_DUNES_CENTER.y)
		sandwatch.set_script(load("res://scripts/world/sandwatch.gd"))
		root.add_child(sandwatch)
