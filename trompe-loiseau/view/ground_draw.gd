class_name GroundDraw
extends MeshInstance3D
## Draws the dog's vision cone, and the debug view, flat on the ground.
## Uses the simulation's own sight maths, so what you see is what he sees.

const STATE_COLORS: Dictionary[Dog.State, Color] = {
	Dog.State.PATROL: Color(0.95, 0.85, 0.3, 0.3),
	Dog.State.SEARCH: Color(1.0, 0.5, 0.1, 0.4),
	Dog.State.CHASE: Color(0.95, 0.1, 0.1, 0.45),
}
const HEARING_COLOR := Color(0.3, 0.7, 1.0, 0.8)
const CATCH_COLOR := Color(1.0, 0.1, 0.1, 0.9)
const TARGET_COLOR := Color(1.0, 0.2, 0.8, 0.9)
const PATROL_COLOR := Color(1.0, 1.0, 1.0, 0.35)
const RANGE_COLOR := Color(0.1, 0.1, 0.1, 0.6)

var _mesh := ImmediateMesh.new()
var _config: SimConfig


func _ready() -> void:
	mesh = _mesh


func draw(sim: Simulation, show_debug: bool) -> void:
	_config = sim.config
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_draw_cone(sim.dog)
	if show_debug:
		_draw_debug(sim.dog)
	_mesh.surface_end()


func _draw_cone(dog: Dog) -> void:
	var color := STATE_COLORS[dog.state]
	var previous := _cone_point(dog, 0)
	for ray in range(1, _config.cone_rays + 1):
		var next := _cone_point(dog, ray)
		_triangle(dog.position, previous, next, color)
		previous = next


func _cone_point(dog: Dog, ray: int) -> Vector2:
	var fraction := float(ray) / _config.cone_rays - 0.5
	var angle := dog.heading + deg_to_rad(_config.dog_vision_angle) * fraction
	var direction := Vector2.from_angle(angle)
	var reach := Vision.clear_distance(
		dog.position, direction, _config.dog_vision_range, _config.reeds
	)
	return dog.position + direction * reach


func _draw_debug(dog: Dog) -> void:
	for i in _config.dog_patrol.size():
		var next := _config.dog_patrol[(i + 1) % _config.dog_patrol.size()]
		_line(_config.dog_patrol[i], next, PATROL_COLOR)

	# The full cone, before reeds cut it off.
	var half := deg_to_rad(_config.dog_vision_angle) / 2.0
	for side: float in [-half, half]:
		var edge := Vector2.from_angle(dog.heading + side) * _config.dog_vision_range
		_line(dog.position, dog.position + edge, RANGE_COLOR)
	_arc(dog.position, _config.dog_vision_range, dog.heading - half, dog.heading + half, RANGE_COLOR)

	_arc(dog.position, _config.dog_hearing_range, 0.0, TAU, HEARING_COLOR)
	_arc(dog.position, _config.dog_catch_distance, 0.0, TAU, CATCH_COLOR)
	_line(dog.position, dog.target, TARGET_COLOR)
	_arc(dog.target, _config.debug_marker_radius, 0.0, TAU, TARGET_COLOR)


func _arc(center: Vector2, radius: float, from: float, to: float, color: Color) -> void:
	var previous := center + Vector2.from_angle(from) * radius
	for i in range(1, _config.ring_segments + 1):
		var angle := lerpf(from, to, float(i) / _config.ring_segments)
		var next := center + Vector2.from_angle(angle) * radius
		_line(previous, next, color)
		previous = next


func _line(from: Vector2, to: Vector2, color: Color) -> void:
	var side := (to - from).normalized().orthogonal() * _config.line_width / 2.0
	_triangle(from + side, from - side, to + side, color)
	_triangle(to + side, from - side, to - side, color)


func _triangle(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	for point: Vector2 in [a, b, c]:
		_mesh.surface_set_color(color)
		_mesh.surface_add_vertex(Vector3(point.x, 0.0, point.y))
