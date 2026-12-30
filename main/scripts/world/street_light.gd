class_name StreetLight
extends Node3D

@export var dusk_hour: float = 18
@export var dawn_hour: float = 6

@onready var bulb_light: Light3D = $BulbLight

func _ready() -> void:
	var cycle := get_tree().get_first_node_in_group("day_night") as DayNightCycle
	if cycle:
		cycle.time_updated.connect(_on_time_updated)
		_on_time_updated(cycle.current_hour)
	else:
		bulb_light.visible = false

func _on_time_updated(hour: float) -> void:
	var is_night := hour >= dusk_hour or hour < dawn_hour
	bulb_light.visible = is_night
