class_name Player
extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.5
@export var accel: float = 18.0
@export var friction: float = 14.0
@export var turn_speed: float = 12.0

@export_group("Jump")
@export var jump_velocity: float = 6.5
@export var gravity_scale: float = 1.6
@export var coyote_time: float = 0.12

@export_group("Refs")
@export var camera: Camera3D

@onready var visuals: Node3D = $Visuals

var controls_enabled: bool = true
var _coyote_timer: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _physics_process(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer -= delta
		velocity.y -= _gravity * gravity_scale * delta

	var input_dir := Vector2.ZERO
	if controls_enabled:
		input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")

		if Input.is_action_just_pressed("jump") and _coyote_timer > 0.0:
			velocity.y = jump_velocity
			_coyote_timer = 0.0

	var move_dir := _get_camera_relative_dir(input_dir)
	var is_sprinting := controls_enabled and Input.is_action_pressed("sprint")
	var target_speed := sprint_speed if is_sprinting else walk_speed
	var target_vel := move_dir * target_speed

	var rate := accel if move_dir.length() > 0.01 else friction
	velocity.x = move_toward(velocity.x, target_vel.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_vel.z, rate * delta)

	if move_dir.length() > 0.01:
		var target_angle := atan2(-move_dir.x, -move_dir.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, turn_speed * delta)

	move_and_slide()


func _get_camera_relative_dir(input_dir: Vector2) -> Vector3:
	if input_dir == Vector2.ZERO:
		return Vector3.ZERO

	var cam := camera if camera else get_viewport().get_camera_3d()
	if not cam:
		return Vector3(input_dir.x, 0.0, input_dir.y).normalized()

	var forward := -cam.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right := cam.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()

	return (right * input_dir.x - forward * input_dir.y).normalized()
