class_name TrainAgent
extends PathFollow3D

@export var speed: float = 12
@export var start_progress_ratio: float = 0

@export_group("Stations")
@export var stop_ratios: Array[float] = [0.15, 0.5, 0.85]
@export var stop_duration: float = 5

@export_group("Refs")
@export var iso_camera: IsoCamera

@onready var board_interact: Interactable = $BoardInteract
@onready var exit_point: Marker3D = $ExitPoint

var passenger: Player = null
var _wait_timer: float = 0
var _last_ratio: float = 0

func _ready() -> void:
	loop = true
	rotation_mode = PathFollow3D.ROTATION_ORIENTED
	progress_ratio = clampf(start_progress_ratio, 0, 1)
	_last_ratio = progress_ratio
	board_interact.interacted.connect(_on_board_interacted)

func _unhandled_input(event: InputEvent) -> void:
	if passenger and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		exit_train()

func _process(delta: float) -> void:
	if _wait_timer > 0:
		_wait_timer -= delta
		return
	_last_ratio = progress_ratio
	progress += speed * delta
	
	for stop in stop_ratios:
		if _last_ratio < stop and progress_ratio >= stop:
			progress_ratio = stop
			_wait_timer = stop_duration
			break

func _on_board_interacted(by: Node3D) -> void:
	if passenger or not (by is Player):
		return
	board_train(by as Player)

func board_train(player: Player) -> void:
	passenger = player
	passenger.controls_enabled = false
	passenger.visible = false
	passenger.set_physics_process(false)
	board_interact.enabled = false
	
	if not iso_camera:
		iso_camera = get_tree().get_first_node_in_group("iso_camera") as IsoCamera
	if iso_camera:
		iso_camera.target = self

func exit_train() -> void:
	if not passenger:
		return
	
	passenger.global_position = exit_point.global_position
	passenger.visible = true
	passenger.controls_enabled = true
	passenger.set_physics_process(true)
	
	if iso_camera:
		iso_camera.target = passenger
	
	passenger = null
	board_interact.enabled = true
