extends Node3D
## Feeds input to the simulation and shows the result. No game rules live here.

const OUTCOME_TEXT: Dictionary[Simulation.Outcome, String] = {
	Simulation.Outcome.PLAYING: "",
	Simulation.Outcome.WON: "You made it.  R to go again",
	Simulation.Outcome.CAUGHT: "Caught.  R to restart",
}

@export var reed_material: Material

var _config := SimConfig.new()
var _sim: Simulation
var _attempt := 0
var _show_debug := false

@onready var _field: MeshInstance3D = $Field
@onready var _exit: MeshInstance3D = $Exit
@onready var _reeds: Node3D = $Reeds
@onready var _duck: Node3D = $Duck
@onready var _dog: Node3D = $Dog
@onready var _camera: Camera3D = $Camera
@onready var _ground: GroundDraw = $GroundDraw
@onready var _dog_label: Label3D = $DogLabel
@onready var _message: Label = $Hud/Message


func _ready() -> void:
	_build_field()
	_restart()


func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle_debug"):
		_show_debug = not _show_debug
	if Input.is_action_just_pressed("restart"):
		_restart()
	var stick := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# Screen directions to ground directions: undo the camera's turn.
	var move := stick.rotated(-deg_to_rad(_camera_turn()))
	_sim.step(move, Input.is_action_pressed("run"))
	_show()


func _restart() -> void:
	_attempt += 1
	_sim = Simulation.new(_config, _config.base_seed + _attempt)
	_show()


func _show() -> void:
	_place(_duck, _sim.duck.position, _sim.duck.heading)
	_place(_dog, _sim.dog.position, _sim.dog.heading)
	_camera.position = (
		_to_world(_sim.duck.position) + _camera.basis.z * _config.camera_distance
	)
	_ground.draw(_sim, _show_debug)
	_message.text = OUTCOME_TEXT[_sim.outcome]

	_dog_label.visible = _show_debug
	_dog_label.text = Dog.State.keys()[_sim.dog.state]
	if _sim.dog.state == Dog.State.SEARCH:
		_dog_label.text += " %.1f" % _sim.dog.search_left
	var screen_down := Vector2.DOWN.rotated(-deg_to_rad(_camera_turn()))
	_dog_label.position = _to_world(
		_sim.dog.position + screen_down * _config.debug_label_offset, _config.ground_offset
	)


func _build_field() -> void:
	var size := _config.field_size
	(_field.mesh as PlaneMesh).size = size
	_field.position = _to_world(size / 2.0)
	var disk := _exit.mesh as CylinderMesh
	disk.top_radius = _config.exit_radius
	disk.bottom_radius = _config.exit_radius
	_exit.position = _to_world(_config.exit_center)
	_ground.position.y = _config.ground_offset

	for patch in _config.reeds:
		var reed := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = patch.radius
		cylinder.bottom_radius = patch.radius
		cylinder.height = _config.reed_height
		reed.mesh = cylinder
		reed.material_override = reed_material
		reed.position = _to_world(patch.center, _config.reed_height / 2.0)
		_reeds.add_child(reed)

	_camera.rotation_degrees = Vector3(-_config.camera_tilt, _camera_turn(), 0.0)
	_camera.size = _config.camera_height
	_camera.far = _config.camera_distance * 2.0
	_dog_label.rotation_degrees = Vector3(-90.0, _camera_turn(), 0.0)


## Godot's yaw runs opposite to the ground plane's angles. Negative, so the exit
## lies up and to the right of the start.
func _camera_turn() -> float:
	return -_config.camera_yaw


func _place(node: Node3D, at: Vector2, heading: float) -> void:
	node.position = _to_world(at)
	node.rotation.y = -heading


func _to_world(at: Vector2, height := 0.0) -> Vector3:
	return Vector3(at.x, height, at.y)
