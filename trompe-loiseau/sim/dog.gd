class_name Dog
extends RefCounted
## See "Dog behavior" in PROTOTYPE.md for the state diagram.

enum State { PATROL, SEARCH, CHASE }

var position: Vector2
var heading: float  ## Radians, on the ground plane.
var state := State.PATROL
var target: Vector2  ## Where he is walking right now.
var search_left := 0.0

var _config: SimConfig
var _rng: RandomNumberGenerator
var _patrol_index := 0
var _search_center: Vector2


func _init(config: SimConfig, rng: RandomNumberGenerator) -> void:
	_config = config
	_rng = rng
	position = config.dog_patrol[0]
	_patrol_index = 1 % config.dog_patrol.size()
	target = config.dog_patrol[_patrol_index]
	heading = (target - position).angle()


func step(duck: Duck) -> void:
	_think(duck)
	_walk()


func can_see(point: Vector2) -> bool:
	return (
		Vision.in_cone(
			position, heading, _config.dog_vision_angle, _config.dog_vision_range, point
		)
		and Vision.has_clear_line(position, point, _config.reeds)
	)


func can_hear(duck: Duck) -> bool:
	return duck.is_running and position.distance_to(duck.position) <= _config.dog_hearing_range


func _think(duck: Duck) -> void:
	if can_see(duck.position):
		state = State.CHASE
		target = duck.position
	elif state == State.CHASE:
		# `target` still holds the last place he saw the duck.
		_start_search(target)
	elif can_hear(duck):
		# While already searching, a new noise redirects him and restarts the clock.
		_start_search(duck.position)
	elif state == State.SEARCH:
		_keep_searching()
	elif _has_arrived():
		_patrol_index = (_patrol_index + 1) % _config.dog_patrol.size()
		target = _config.dog_patrol[_patrol_index]


func _start_search(place: Vector2) -> void:
	state = State.SEARCH
	search_left = _config.dog_search_time
	_search_center = place
	target = place


func _keep_searching() -> void:
	search_left -= SimConfig.TICK
	if search_left <= 0.0:
		state = State.PATROL
		target = _config.dog_patrol[_patrol_index]
	elif _has_arrived():
		var margin := Vector2.ONE * _config.field_margin
		var offset := Vector2.from_angle(_rng.randf_range(-PI, PI))
		offset *= _rng.randf_range(0.0, _config.dog_search_radius)
		target = (_search_center + offset).clamp(margin, _config.field_size - margin)


func _has_arrived() -> bool:
	return position.distance_to(target) <= _config.dog_arrive_distance


func _walk() -> void:
	var offset := target - position
	if offset.is_zero_approx():
		return
	var wanted := offset.angle()
	heading = rotate_toward(heading, wanted, deg_to_rad(_config.dog_turn_speed) * SimConfig.TICK)
	if absf(angle_difference(heading, wanted)) <= deg_to_rad(_config.dog_walk_angle):
		position = position.move_toward(target, _speed() * SimConfig.TICK)


func _speed() -> float:
	match state:
		State.SEARCH:
			return _config.dog_search_speed
		State.CHASE:
			return _config.dog_chase_speed
	return _config.dog_patrol_speed
