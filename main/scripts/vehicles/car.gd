class_name Car
extends CharacterBody3D

@export var max_speed: float = 16
@export var reverse_speed: float = 6
@export var acceleration: float = 12
@export var braking: float = 20
@export var friction: float = 8
@export var turn_speed: float = 2.6

@export_group("Refs")
@export var iso_camera: IsoCamera

@onready var door_interact: Interactable = $DoorInteract
@onready var exit_point: Marker3D = $ExitPoint
@onready var visuals: Node3D = $Visuals
@onready var headlights: Node3D = get_node_or_null("Headlights")

@export_group("Feel")
@export var body_roll_deg: float = 6.4
@export var body_pitch_deg: float = 4.0
@export var spring_stiffness: float = 65.0
@export var spring_damping: float = 6.5
@export var bounce_height: float = 0.036
@export var boost_multiplier: float = 1.35
@export var drift_turn_multiplier: float = 1.55
@export var drift_friction: float = 14

var driver: Player = null
var _speed: float = 0
var _prev_speed: float = 0
var _roll_vel: float = 0.0
var _pitch_vel: float = 0.0
var _bounce_vel: float = 0.0
var _was_drifting: bool = false
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	door_interact.interacted.connect(_on_door_interacted)
	var cycle := get_tree().get_first_node_in_group("day_night") as DayNightCycle
	if cycle and headlights:
		cycle.time_updated.connect(_on_time_updated)
		_on_time_updated(cycle.current_hour)

func _unhandled_input(event: InputEvent) -> void:
	if driver and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		exit_car()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * 1.8 * delta
	else: 
		velocity.y = 0
	
	var throttle := 0.0
	var steer := 0.0
	var drifting := false
	var boosting := false
	
	if driver:
		throttle = Input.get_axis("move_down", "move_up")
		steer = Input.get_axis("move_right", "move_left")
		drifting = Input.is_action_pressed("jump")
		boosting = Input.is_action_pressed("sprint") and not drifting
	
	var active_max := max_speed * (boost_multiplier if boosting else 1.0)
	var active_accel := acceleration * (1.3 if boosting else 1.0)
	
	if drifting:
		_speed = move_toward(_speed, 0, drift_friction * delta)
	elif throttle > 0:
		_speed = move_toward(_speed, throttle * active_max, active_accel * delta)
	elif throttle < 0:
		var rate := braking if _speed > 0 else acceleration
		_speed = move_toward(_speed, throttle * reverse_speed, rate * delta)
	else:
		_speed = move_toward(_speed, 0, friction * delta)
	
	if absf(_speed) > 0.4:
		var dir_sign := 1 if _speed >= 0 else -1
		var speed_factor := clampf(absf(_speed) / 5, 0.3, 1)
		var turn_mult := drift_turn_multiplier if drifting else 1.0
		rotation.y += steer * turn_speed * turn_mult * speed_factor * dir_sign * delta
	
	var forward := -global_transform.basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	
	move_and_slide()
	
	var accel_amount := (_speed - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = _speed
	
	# Little hop impulse when kicking into a drift
	if drifting and not _was_drifting and absf(_speed) > 3.0:
		_bounce_vel += 0.9
	_was_drifting = drifting
	
	var speed_ratio := clampf(absf(_speed) / max_speed, 0.0, 1.0)
	var roll_mult := 1.45 if drifting else 1.0
	var target_roll := deg_to_rad(-steer * body_roll_deg * speed_ratio * roll_mult)
	var target_pitch := deg_to_rad(clampf(accel_amount * 0.18, -1.0, 1.0) * body_pitch_deg)
	var target_y := 0.0
	if absf(steer) > 0.1 and speed_ratio > 0.2:
		target_y = bounce_height * 0.35 * speed_ratio
	
	# Soft, bouncy spring-damper suspension
	var roll_force := (target_roll - visuals.rotation.z) * spring_stiffness - _roll_vel * spring_damping
	_roll_vel += roll_force * delta
	visuals.rotation.z += _roll_vel * delta
	
	var pitch_force := (target_pitch - visuals.rotation.x) * spring_stiffness - _pitch_vel * spring_damping
	_pitch_vel += pitch_force * delta
	visuals.rotation.x += _pitch_vel * delta
	
	var bounce_force := (target_y - visuals.position.y) * (spring_stiffness * 1.4) - _bounce_vel * (spring_damping * 0.85)
	_bounce_vel += bounce_force * delta
	visuals.position.y = clampf(visuals.position.y + _bounce_vel * delta, -0.06, 0.12)

func _on_door_interacted(by: Node3D) -> void:
	if driver or not (by is Player):
		return
	enter_car(by as Player)

func enter_car(player: Player) -> void:
	driver = player
	driver.controls_enabled = false
	driver.visible = false
	driver.set_physics_process(false)
	driver.get_node("Interactor").set_physics_process(false)
	driver.get_node("Interactor").set_process_unhandled_input(false)
	door_interact.enabled = false
	
	if not iso_camera:
		iso_camera = get_tree().get_first_node_in_group("iso_camera") as IsoCamera
	if iso_camera:
		iso_camera.target = self

func exit_car() -> void:
	if not driver:
		return
	
	var spawn_pos := exit_point.global_position
	var space := get_world_3d().direct_space_state
	var check := PhysicsRayQueryParameters3D.create(
		global_position + Vector3(0, 0.6, 0),
		spawn_pos + Vector3(0, 0.6, 0)
	)
	check.exclude = [get_rid()]
	if not space.intersect_ray(check).is_empty():
		spawn_pos = global_position + global_transform.basis.x * 1.8 + Vector3(0, 0.2, 0)
	
	driver.global_position = spawn_pos
	driver.visible = true
	driver.controls_enabled = true
	driver.set_physics_process(true)
	driver.get_node("Interactor").set_physics_process(true)
	driver.get_node("Interactor").set_process_unhandled_input(true)
	
	if iso_camera:
		iso_camera.target = driver
	
	driver = null
	door_interact.enabled = true

func _on_time_updated(hour: float) -> void:
	if headlights:
		headlights.visible = hour >= 18 or hour < 6
