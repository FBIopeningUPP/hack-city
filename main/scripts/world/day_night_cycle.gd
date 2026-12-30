class_name DayNightCycle
extends Node

signal time_updated(hour: float)

@export var sun: DirectionalLight3D
@export var world_env: WorldEnvironment

@export_group("Clock")
@export var start_hour: float = 9
@export var day_length_seconds: float = 180
@export var paused: bool = false

@export_group("Lighting")
@export var day_color: Color = Color(1, 0.96, 0.87)
@export var sunset_color: Color = Color(1, 0.62, 0.36)
@export var night_color: Color = Color(0.45, 0.55, 0.85)

var current_hour: float = 9

func _ready() -> void:
	current_hour = clampf(start_hour, 0, 24)
	_apply_lighting()

func _process(delta: float) -> void:
	if paused or day_length_seconds <= 0:
		return
	
	current_hour = fmod(current_hour + (24 / day_length_seconds) * delta, 24)
	_apply_lighting()
	time_updated.emit(current_hour)

func _apply_lighting() -> void:
	if sun:
		var angle := ((current_hour - 6) / 24) * 360
		sun.rotation_degrees = Vector3(-angle, 38, 0)
		
		var daylight := clampf(sin(((current_hour - 6) / 24) * TAU), -1, 1)
		var sun_up := clampf(daylight, 0, 1)
		
		sun.light_energy = lerpf(0.2, 1.45, sun_up)
		
		if daylight > 0.25:
			sun.light_color = day_color
		elif daylight > -0.1:
			var t := inverse_lerp(-1, 0.25, daylight)
			sun.light_color = sunset_color.lerp(day_color, t)
		else:
			var t := inverse_lerp(-0.5, -0.1, daylight)
			sun.light_color = night_color.lerp(sunset_color, clampf(t, 0, 1))
	
	if world_env and world_env.environment:
		var daylight := clampf(sin(((current_hour - 6) / 24) * TAU), 0, 1)
		world_env.environment.ambient_light_energy = lerpf(0.32, 0.85, daylight)
