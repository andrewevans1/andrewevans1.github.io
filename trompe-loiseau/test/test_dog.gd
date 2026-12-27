extends GutTest
## The dog stands at (20, 11) facing +x in an empty field unless a test says otherwise.

var config: SimConfig
var dog: Dog
var duck: Duck


func before_each() -> void:
	config = SimConfig.new()
	config.reeds.clear()
	config.dog_patrol.assign([Vector2(20.0, 11.0), Vector2(38.0, 11.0)])
	dog = Dog.new(config, RandomNumberGenerator.new())
	duck = Duck.new(config)
	_hide_duck()


func _hide_duck() -> void:
	duck.position = Vector2(1.0, 1.0)
	duck.is_running = false


func _step(ticks := 1) -> void:
	for i in ticks:
		dog.step(duck)


func test_patrols_between_waypoints() -> void:
	config.dog_patrol.assign([Vector2(20.0, 11.0), Vector2(22.0, 11.0)])
	dog = Dog.new(config, RandomNumberGenerator.new())
	var lowest := INF
	var highest := -INF
	for i in 10 * SimConfig.TICKS_PER_SECOND:
		_step()
		lowest = minf(lowest, dog.position.x)
		highest = maxf(highest, dog.position.x)
	assert_eq(dog.state, Dog.State.PATROL)
	assert_almost_eq(lowest, 20.0, config.dog_arrive_distance)
	assert_almost_eq(highest, 22.0, config.dog_arrive_distance)


func test_patrol_to_chase_on_sight() -> void:
	duck.position = Vector2(28.0, 11.0)
	_step()
	assert_eq(dog.state, Dog.State.CHASE)
	assert_eq(dog.target, duck.position)


func test_reeds_hide_the_duck() -> void:
	config.reeds.append(ReedPatch.new(Vector2(25.0, 11.0), 1.5))
	for x: float in [25.0, 28.0]:
		duck.position = Vector2(x, 11.0)
		assert_false(dog.can_see(duck.position), "duck at x = %s" % x)
	duck.position = Vector2(23.0, 11.0)
	assert_true(dog.can_see(duck.position), "in front of the reeds")


func test_patrol_to_search_on_running() -> void:
	duck.position = Vector2(15.0, 11.0)
	duck.is_running = true
	_step()
	assert_eq(dog.state, Dog.State.SEARCH)
	assert_eq(dog.target, duck.position)


func test_hearing_range() -> void:
	duck.is_running = true
	duck.position = Vector2(20.0 - config.dog_hearing_range, 11.0)
	assert_true(dog.can_hear(duck), "on the edge")
	duck.position.x -= 0.1
	assert_false(dog.can_hear(duck), "past the edge")


func test_only_moving_at_a_run_makes_noise() -> void:
	duck.position = Vector2(15.0, 11.0)
	duck.step(Vector2.LEFT, false)
	assert_false(dog.can_hear(duck), "waddling")
	duck.step(Vector2.ZERO, true)
	assert_false(dog.can_hear(duck), "standing with run held")
	duck.step(Vector2.LEFT, true)
	assert_true(dog.can_hear(duck), "running")


func test_chase_to_search_goes_to_last_place_seen() -> void:
	var last_seen := Vector2(28.0, 11.0)
	duck.position = last_seen
	_step()
	_hide_duck()
	_step()
	assert_eq(dog.state, Dog.State.SEARCH)
	assert_eq(dog.target, last_seen)


func test_search_to_chase_on_sight() -> void:
	duck.position = Vector2(15.0, 11.0)
	duck.is_running = true
	_step()
	duck.position = dog.position + Vector2.from_angle(dog.heading) * 5.0
	duck.is_running = false
	_step()
	assert_eq(dog.state, Dog.State.CHASE)


func test_search_to_patrol_when_time_runs_out() -> void:
	duck.position = Vector2(18.0, 11.0)
	duck.is_running = true
	_step()
	_hide_duck()
	var search_ticks := roundi(config.dog_search_time * SimConfig.TICKS_PER_SECOND)
	_step(search_ticks - 2)
	assert_eq(dog.state, Dog.State.SEARCH)
	_step(4)
	assert_eq(dog.state, Dog.State.PATROL)


func test_new_noise_redirects_a_search() -> void:
	duck.position = Vector2(15.0, 11.0)
	duck.is_running = true
	_step(30)
	duck.position = Vector2(20.0, 15.0)
	duck.is_running = true
	dog.heading = PI  # Facing away, so he hears without seeing.
	_step()
	assert_eq(dog.state, Dog.State.SEARCH)
	assert_eq(dog.target, duck.position)
	assert_eq(dog.search_left, config.dog_search_time)
