class_name Interactor
extends Area3D

signal focus_changed(interactbale: Interactable)

@onready var owned_body: Node3D = get_parent()

var _nearby: Array[Interactable] = []
var _current: Interactable = null

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _physics_process(delta: float) -> void:
	_update_closest()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _current:
		get_viewport().set_input_as_handled()
		_current.interact(owned_body)
	
func _on_area_entered(area: Area3D) -> void:
	if area is Interactable and not _nearby.has(area):
		_nearby.append(area)

func _on_area_exited(area: Area3D) -> void:
	if area is Interactable:
		_nearby.erase(area)

func _update_closest() -> void:
	var closest: Interactable = null
	var best_dist: float = INF
	
	for item in _nearby:
		if not is_instance_valid(item) or not item.enabled:
			continue
		var dist := global_position.distance_squared_to(item.global_position)
		if dist < best_dist:
			best_dist = dist
			closest = item
			
	if closest != _current:
		_current = closest
		focus_changed.emit(_current)
