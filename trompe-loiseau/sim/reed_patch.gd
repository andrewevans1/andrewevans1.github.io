class_name ReedPatch
extends RefCounted
## A round clump of reeds. Anything can walk through it; sight cannot.

var center: Vector2
var radius: float


func _init(at: Vector2, patch_radius: float) -> void:
	center = at
	radius = patch_radius
