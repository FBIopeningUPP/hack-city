class_name DistrictZone
extends Area3D

@export var district_name: String = "Downtown"

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body is Player or body is Car:
		get_tree().call_group("hud", "show_toast", district_name)
