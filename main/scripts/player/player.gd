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

@export var anim_player: AnimationPlayer
@export_group("Animations")
@export var anim_idle: StringName = &"idle"
@export var anim_walk: StringName = &"walk"
@export var anim_sprint: StringName = &"sprint"
@export var anim_jump: StringName = &"jump"
@export var anim_fall: StringName = &"fall"
@export var walk_clip_speed: float = 5
@export var sprint_clip_speed: float = 8.5

@onready var visuals: Node3D = $Visuals

var controls_enabled: bool = true
var _coyote_timer: float = 0.0
var _current_anim: StringName = &""
var _one_shot_active: bool = false
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	if anim_player:
		anim_player.animation_finished.connect(_on_anim_finished)
		for loop_name in [anim_idle, anim_walk, anim_sprint, anim_fall, &"static"]:
			if anim_player.has_animation(loop_name):
				anim_player.get_animation(loop_name).loop_mode = Animation.LOOP_LINEAR
		for once_name in [anim_jump, &"pick-up", &"interact-left", &"interact-right"]:
			if anim_player.has_animation(once_name):
				anim_player.get_animation(once_name).loop_mode = Animation.LOOP_NONE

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
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	_update_animation(flat_speed, is_sprinting)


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

func _update_animation(flat_speed: float, is_sprinting: bool) -> void:
	if not anim_player or _one_shot_active:
		return

	var next_anim := anim_idle
	var target_scale := 1.0

	if not is_on_floor():
		next_anim = anim_jump if velocity.y > 0.1 else anim_fall
	elif flat_speed > 0.15:
		if is_sprinting:
			next_anim = anim_sprint
			target_scale = clampf(flat_speed / sprint_clip_speed, 0.7, 1.5)
		else:
			next_anim = anim_walk
			target_scale = clampf(flat_speed / walk_clip_speed, 0.6, 1.5)

	anim_player.speed_scale = target_scale

	if next_anim == _current_anim:
		return

	if anim_player.has_animation(next_anim):
		anim_player.play(next_anim, 0.15)
		_current_anim = next_anim


func play_one_shot(anim_name: StringName) -> void:
	if not anim_player or not anim_player.has_animation(anim_name):
		return
	_one_shot_active = true
	_current_anim = anim_name
	anim_player.speed_scale = 1.0
	anim_player.play(anim_name, 0.1)


func _on_anim_finished(anim_name: StringName) -> void:
	if _one_shot_active and anim_name == _current_anim:
		_one_shot_active = false
		_current_anim = &""
