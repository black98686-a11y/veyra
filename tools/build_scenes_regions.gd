extends RefCounted
class_name BuildScenesRegions

const BuildRegionsList := preload("res://tools/build/regions_list.gd")
const BuildDoors := preload("res://tools/build/doors.gd")


static func build_regions(root: Node3D) -> void:
	BuildRegionsList.build(root)
	BuildDoors.build(root)
