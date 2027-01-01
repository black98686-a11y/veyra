extends RefCounted
class_name BuildRegionsList

const BuildRegionsPart1 := preload("res://tools/build/regions_part1.gd")
const BuildRegionsPart2 := preload("res://tools/build/regions_part2.gd")


static func build(root: Node3D) -> void:
	BuildRegionsPart1.build(root)
	BuildRegionsPart2.build(root)
