class_name Duck
extends RefCounted

var position: Vector2
var heading := 0.0
var is_running := false  ## True only while actually moving at a run, which is what makes noise.

var _config: SimConfig


func _init(config: SimConfig) -> void:
	_config = config
	position = config.duck_start


## `move` is a ground direction. Longer than 1 is treated as 1.
func step(move: Vector2, run: bool) -> void:
	var direction := move.limit_length()
	is_running = run and not direction.is_zero_approx()
	if direction.is_zero_approx():
		return
	heading = direction.angle()
	var speed := _config.duck_run_speed if run else _config.duck_waddle_speed
	var margin := Vector2.ONE * _config.field_margin
	position = (position + direction * speed * SimConfig.TICK).clamp(
		margin, _config.field_size - margin
	)
