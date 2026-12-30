class_name TrafficCar
extends PathFollow3D

@export var speed: float = 9
@export var start_progress_ratio: float = 0
@export var speed_jitter: float = 1.5

var _active_speed: float = 9

func _ready() -> void:
	loop = true
	rotation_mode = PathFollow3D.ROTATION_ORIENTED
	progress_ratio = clampf(start_progress_ratio, 0, 1)
	_active_speed = maxf(2, speed + randf_range(-speed_jitter, speed_jitter))

func _process(delta: float) -> void:
	progress += _active_speed * delta
