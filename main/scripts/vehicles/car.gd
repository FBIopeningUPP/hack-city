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

var driver: Player = null
var _speed: float = 0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	door_interact.interacted.connect(_on_door_interacted)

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
	
	if driver:
		throttle = Input.get_axis("move_down", "move_up")
		steer = Input.get_axis("move_right", "move_left")
	
	if throttle > 0:
		_speed = move_toward(_speed, throttle * max_speed, acceleration * delta)
	elif throttle < 0:
		var rate := braking if _speed > 0 else acceleration
		_speed = move_toward(_speed, throttle * reverse_speed, rate * delta)
	else:
		_speed = move_toward(_speed, 0, friction * delta)
	
	if absf(_speed) > 0.4:
		var dir_sign := 1 if _speed >= 0 else -1
		var speed_factor := clampf(absf(_speed) / 5, 0.3, 1)
		rotation.y += steer * turn_speed * speed_factor * dir_sign * delta
	
	var forward := -global_transform.basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	
	move_and_slide()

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
	door_interact.enabled = false
	
	if not iso_camera:
		iso_camera = get_tree().get_first_node_in_group("iso_camera") as IsoCamera
	if iso_camera:
		iso_camera.target = self

func exit_car() -> void:
	if not driver:
		return
	
	driver.global_position = exit_point.global_position
	driver.visible = true
	driver.controls_enabled = true
	driver.set_physics_process(true)
	driver.get_node("Interactor").set_physics_process(true)
	
	if iso_camera:
		iso_camera.target = driver
	
	driver = null
	door_interact.enabled = true
