class_name Simulation
extends RefCounted
## One attempt. The same config, seed and inputs always give the same result.

enum Outcome { PLAYING, WON, CAUGHT }

var config: SimConfig
var duck: Duck
var dog: Dog
var outcome := Outcome.PLAYING


func _init(sim_config: SimConfig, run_seed: int) -> void:
	config = sim_config
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed
	duck = Duck.new(config)
	dog = Dog.new(config, rng)


## Advances one tick. Does nothing once the attempt is over.
func step(move: Vector2, run: bool) -> void:
	if outcome != Outcome.PLAYING:
		return
	duck.step(move, run)
	dog.step(duck)
	if dog.position.distance_to(duck.position) <= config.dog_catch_distance:
		outcome = Outcome.CAUGHT
	elif duck.position.distance_to(config.exit_center) <= config.exit_radius:
		outcome = Outcome.WON
