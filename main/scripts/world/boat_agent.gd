class_name BoatAgent
extends PathFollow3D

@export var speed: float = 5
@export var start_progress_ratio: float = 0
@export var bob_height: float = 0.06
@export var bob_speed: float = 2.2
@export var roll_deg: float = 2

var _time: float = 0
var _base_y: float = 0

func _ready() -> void:
	loop = true
	rotation_mode = PathFollow3D.ROTATION_ORIENTED
	progress_ratio = clampf(start_progress_ratio, 0, 1)
	_base_y = v_offset
	_time = randf_range(0, TAU)

func _process(delta: float) -> void:
	progress += speed * delta
	_time += delta
	
	v_offset = _base_y + sin(_time * bob_speed) * bob_height
	rotation.z = deg_to_rad(sin(_time * bob_speed * 0.8) * roll_deg)
