class_name CarDealer
extends Interactable

@export var car_scene: PackedScene 
@export var car_name: String = "Sports Car"
@export var price: int = 300
@export var spawn_point: Marker3D

var _bought: bool = false

func _ready() -> void:
	prompt_text = "Buy %s ($%d)" % [car_name, price]
	interacted.connect(_on_interacted)

func _on_interacted(_by: Node3D) -> void:
	if _bought or not car_scene:
		return
	if not GameState.spend_money(price):
		get_tree().call_group("hud", "show_toast", "Need $%d!" % price)
		return
	
	var new_car := car_scene.instantiate() as Node3D
	get_tree().current_scene.add_child(new_car)
	new_car.global_position = spawn_point.global_position if spawn_point else global_position + Vector3(3, 0.2, 0)
	
	_bought = true
	enabled = false
	get_tree().call_group("hud", "show_toast", "Bought %s!" % car_name)
