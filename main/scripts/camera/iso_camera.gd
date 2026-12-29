class_name IsoCamera
extends Node3D

@export var target: Node3D
@export var follow_speed: float = 8.0
@export var offset: Vector3 = Vector3(14.0, 14.0, 14.0)

@export_group("Zoom")
@export var zoom_step: float = 1.5
@export var min_size: float = 10.0
@export var max_size: float = 28.0

@export_group("Bounds")
@export var use_bounds: bool = false
@export var bounds_min: Vector2 = Vector2(-20.0, -20.0)
@export var bounds_max: Vector2 = Vector2(20.0, 20.0)

@onready var cam: Camera3D = $Camera3D


func _ready() -> void:
	rotation_degrees = Vector3(-35.264, 45.0, 0.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL

	if target:
		global_position = _get_desired_position()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.size = clampf(cam.size - zoom_step, min_size, max_size)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.size = clampf(cam.size + zoom_step, min_size, max_size)


func _physics_process(delta: float) -> void:
	if not target:
		return

	var desired := _get_desired_position()
	var weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired, weight)


func _get_desired_position() -> Vector3:
	var focus := target.global_position

	if use_bounds:
		focus.x = clampf(focus.x, bounds_min.x, bounds_max.x)
		focus.z = clampf(focus.z, bounds_min.y, bounds_max.y)

	return focus + offset
