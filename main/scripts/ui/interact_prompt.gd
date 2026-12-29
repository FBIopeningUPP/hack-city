class_name InteractPrompt
extends Node3D

@export var interactor: Interactor
@export var bob_height: float = 0.08
@export var bob_speed: float = 4

@onready var key_icon: Sprite3D = $KeyIcon
@onready var action_label: Label3D = $ActionLabel

var _base_y: float = 0
var _time: float = 0

func _ready() -> void:
	_base_y = position.y
	visible = false
	
	if not interactor:
		interactor = get_parent().get_node_or_null("Interactor") as Interactor
	if interactor:
		interactor.focus_changed.connect(_on_focused_changed)
	
func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	position.y = _base_y + sin(_time * bob_speed) * bob_height

func _on_focused_changed(interactable: Interactable) -> void:
	if interactable:
		action_label.text = interactable.prompt_text
		visible = true
	else:
		visible = false
