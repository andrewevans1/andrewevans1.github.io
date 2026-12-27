extends GutTest

const ANGLE := 90.0
const REACH := 12.0


func _sees(point: Vector2) -> bool:
	return Vision.in_cone(Vector2.ZERO, 0.0, ANGLE, REACH, point)


func _at(degrees: float, distance: float) -> Vector2:
	return Vector2.from_angle(deg_to_rad(degrees)) * distance


func test_inside_cone() -> void:
	assert_true(_sees(_at(0.0, 6.0)))
	assert_true(_sees(_at(44.0, 6.0)))
	assert_true(_sees(_at(-44.0, 6.0)))


func test_outside_cone() -> void:
	assert_false(_sees(_at(46.0, 6.0)))
	assert_false(_sees(_at(-46.0, 6.0)))
	assert_false(_sees(_at(180.0, 1.0)), "behind")
	assert_false(_sees(_at(0.0, 12.1)), "too far")


func test_edge_of_cone_counts_as_inside() -> void:
	assert_true(_sees(_at(45.0, 6.0)))
	assert_true(_sees(_at(-45.0, 6.0)))
	assert_true(_sees(_at(0.0, REACH)))
	assert_true(_sees(_at(45.0, REACH)), "corner")


func test_cone_works_across_the_angle_wrap() -> void:
	assert_true(Vision.in_cone(Vector2.ZERO, PI, ANGLE, REACH, _at(-170.0, 6.0)))
	assert_true(Vision.in_cone(Vector2.ZERO, PI, ANGLE, REACH, _at(170.0, 6.0)))
	assert_false(Vision.in_cone(Vector2.ZERO, PI, ANGLE, REACH, _at(0.0, 6.0)))


func test_reeds_block_the_line() -> void:
	var reeds: Array[ReedPatch] = [ReedPatch.new(Vector2(5.0, 0.0), 1.0)]
	assert_false(Vision.has_clear_line(Vector2.ZERO, Vector2(10.0, 0.0), reeds), "behind")
	assert_false(Vision.has_clear_line(Vector2.ZERO, Vector2(5.0, 0.0), reeds), "inside")
	assert_true(Vision.has_clear_line(Vector2.ZERO, Vector2(3.0, 0.0), reeds), "in front")
	assert_true(Vision.has_clear_line(Vector2.ZERO, Vector2(10.0, 5.0), reeds), "to one side")


## The drawn cone uses clear_distance; detection uses has_clear_line. They must agree.
func test_drawn_sight_matches_real_sight() -> void:
	var config := SimConfig.new()
	var origin := Vector2(24.0, 11.0)
	var blocked := 0
	for degrees in 360:
		var direction := Vector2.from_angle(deg_to_rad(degrees))
		var reach := Vision.clear_distance(origin, direction, REACH, config.reeds)
		assert_true(
			Vision.has_clear_line(origin, origin + direction * (reach - 0.01), config.reeds)
		)
		if reach < REACH:
			blocked += 1
			assert_false(
				Vision.has_clear_line(origin, origin + direction * REACH, config.reeds)
			)
	assert_gt(blocked, 0, "some rays should have hit reeds")
