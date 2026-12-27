class_name SimConfig
extends RefCounted
## Every tunable number. Metres, seconds, degrees. Ground positions are (x, z).

# --- Clock and seed ---
const TICKS_PER_SECOND := 60
const TICK := 1.0 / TICKS_PER_SECOND
var base_seed := 1  ## Attempt n uses base_seed + n.

# --- Field ---
var field_size := Vector2(40.0, 22.0)
var field_margin := 0.4  ## Closest anyone gets to the field's edge.
var duck_start := Vector2(2.0, 11.0)
var exit_center := Vector2(38.0, 11.0)
var exit_radius := 1.5
var reeds: Array[ReedPatch] = [
	ReedPatch.new(Vector2(9.0, 6.0), 1.8),
	ReedPatch.new(Vector2(10.0, 16.0), 1.8),
	ReedPatch.new(Vector2(20.0, 8.0), 1.8),
	ReedPatch.new(Vector2(20.5, 15.0), 1.8),
	ReedPatch.new(Vector2(31.0, 6.0), 1.8),
	ReedPatch.new(Vector2(31.0, 16.0), 1.8),
]

# --- Duck ---
var duck_waddle_speed := 2.0
var duck_run_speed := 3.8

# --- Dog ---
var dog_patrol_speed := 1.8
var dog_search_speed := 3.5
var dog_chase_speed := 5.0
var dog_turn_speed := 270.0  ## Degrees per second.
var dog_walk_angle := 60.0  ## He turns on the spot until he faces within this of his target.
var dog_vision_angle := 90.0  ## Full width of the cone.
var dog_vision_range := 12.0
var dog_hearing_range := 6.0
var dog_search_time := 6.0  ## Counted from the moment he starts searching.
var dog_search_radius := 4.0  ## How far he pokes around the place he is searching.
var dog_arrive_distance := 0.2
var dog_catch_distance := 0.8
## He walks this loop, starting at the first point.
var dog_patrol: Array[Vector2] = [
	Vector2(24.0, 4.0),
	Vector2(24.0, 18.0),
]

# --- Camera ---
var camera_yaw := 45.0
var camera_tilt := 40.0
var camera_height := 28.0  ## Metres of world the screen's height covers.
var camera_distance := 50.0  ## Orthographic, so this only affects clipping.

# --- Drawing ---
var reed_height := 1.4
var cone_rays := 90
var ring_segments := 64
var line_width := 0.08
var ground_offset := 0.03  ## Lifts flat drawings off the ground so they don't flicker.
var debug_marker_radius := 0.3
var debug_label_offset := 1.6
