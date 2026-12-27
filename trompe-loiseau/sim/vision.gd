class_name Vision
extends RefCounted
## Flat line-of-sight maths. Boundaries count as inside.

## Slack for float rounding, so a point exactly on an edge counts as inside.
const EPSILON := 0.0001


static func in_cone(
	origin: Vector2, heading: float, angle_degrees: float, reach: float, point: Vector2
) -> bool:
	var offset := point - origin
	if offset.length() > reach + EPSILON:
		return false
	if offset.is_zero_approx():
		return true
	var off_center := absf(angle_difference(heading, offset.angle()))
	return off_center <= deg_to_rad(angle_degrees) / 2.0 + EPSILON


## False if any patch lies between the two points, or contains either one.
static func has_clear_line(from: Vector2, to: Vector2, reeds: Array[ReedPatch]) -> bool:
	for patch in reeds:
		var nearest := Geometry2D.get_closest_point_to_segment(patch.center, from, to)
		if nearest.distance_to(patch.center) < patch.radius:
			return false
	return true


## How far sight reaches along `direction` (unit length) before reeds stop it.
static func clear_distance(
	origin: Vector2, direction: Vector2, reach: float, reeds: Array[ReedPatch]
) -> float:
	var result := reach
	for patch in reeds:
		var to_center := patch.center - origin
		if to_center.length() < patch.radius:
			return 0.0
		var along := to_center.dot(direction)
		var miss_squared := to_center.length_squared() - along * along
		var radius_squared := patch.radius * patch.radius
		if along > 0.0 and miss_squared < radius_squared:
			result = minf(result, along - sqrt(radius_squared - miss_squared))
	return result
