extends GutTest


## Plays random but seeded inputs and records everything that matters each tick.
func _play(run_seed: int, seconds := 20) -> Array:
	var config := SimConfig.new()
	config.dog_catch_distance = 0.0  # Keep the attempt going so he searches a lot.
	config.exit_radius = 0.0
	config.duck_start = Vector2(20.0, 11.5)
	var sim := Simulation.new(config, run_seed)
	var inputs := RandomNumberGenerator.new()
	inputs.seed = 7
	var trace := []
	var move := Vector2.ZERO
	for tick in seconds * SimConfig.TICKS_PER_SECOND:
		if tick % 30 == 0:
			move = Vector2.from_angle(inputs.randf_range(-PI, PI))
		sim.step(move, tick % 120 < 40)
		trace.append([sim.duck.position, sim.dog.position, sim.dog.heading, sim.dog.state])
	return trace


func test_same_seed_and_inputs_give_the_same_result() -> void:
	assert_eq(_play(1), _play(1))


func test_a_different_seed_changes_the_search() -> void:
	assert_ne(_play(1), _play(2))


func test_caught_at_catch_distance() -> void:
	var config := SimConfig.new()
	config.reeds.clear()
	config.duck_start = config.dog_patrol[0] + Vector2(0.0, 3.0)
	var sim := Simulation.new(config, 1)
	for i in 2 * SimConfig.TICKS_PER_SECOND:
		sim.step(Vector2.ZERO, false)
	assert_eq(sim.outcome, Simulation.Outcome.CAUGHT)
	assert_almost_eq(
		sim.dog.position.distance_to(sim.duck.position), config.dog_catch_distance, 0.1
	)


func test_reaching_the_exit_wins_and_ends_the_attempt() -> void:
	var config := SimConfig.new()
	config.duck_start = config.exit_center - Vector2(config.exit_radius + 0.5, 0.0)
	var sim := Simulation.new(config, 1)
	for i in SimConfig.TICKS_PER_SECOND:
		sim.step(Vector2.RIGHT, false)
	assert_eq(sim.outcome, Simulation.Outcome.WON)
	var stopped_at := sim.duck.position
	sim.step(Vector2.LEFT, false)
	assert_eq(sim.duck.position, stopped_at)


func test_duck_speeds_and_field_edge() -> void:
	var config := SimConfig.new()
	var duck := Duck.new(config)
	var start := duck.position
	for i in SimConfig.TICKS_PER_SECOND:
		duck.step(Vector2.RIGHT, false)
	assert_almost_eq(duck.position.x - start.x, config.duck_waddle_speed, 0.01)
	for i in SimConfig.TICKS_PER_SECOND:
		duck.step(Vector2.RIGHT, true)
	assert_almost_eq(
		duck.position.x - start.x, config.duck_waddle_speed + config.duck_run_speed, 0.01
	)
	for i in 20 * SimConfig.TICKS_PER_SECOND:
		duck.step(Vector2.UP, true)
	assert_almost_eq(duck.position.y, config.field_margin, 0.001)
