class_name IsoCamera
extends Node3D

@export var target: Node3D
@export var follow_speed: float = 8.0
@export var offset: Vector3 = Vector3(14.0, 14.0, 14.0)

@export_group("Zoom")
@export var zoom_step: float = 1.5
@export var min_size: float = 10.0
@export var max_size: float = 28.0

@export_group("Bounds")
@export var use_bounds: bool = false
@export var bounds_min: Vector2 = Vector2(-20.0, -20.0)
@export var bounds_max: Vector2 = Vector2(20.0, 20.0)

@onready var cam: Camera3D = $Camera3D

@export_group("Occlusion")
@export var enable_occlusion: bool = true
@export var faded_transparency: float = 0.65

var _hidden_meshes: Array[GeometryInstance3D] = []

func _ready() -> void:
	rotation_degrees = Vector3(-35.264, 45.0, 0.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL

	if target:
		global_position = _get_desired_position()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.size = clampf(cam.size - zoom_step, min_size, max_size)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.size = clampf(cam.size + zoom_step, min_size, max_size)


func _physics_process(delta: float) -> void:
	if not target:
		return

	var desired := _get_desired_position()
	var weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired, weight)
	
	if enable_occlusion:
		_update_occlusion()

func _get_desired_position() -> Vector3:
	var focus := target.global_position

	if use_bounds:
		focus.x = clampf(focus.x, bounds_min.x, bounds_max.x)
		focus.z = clampf(focus.z, bounds_min.y, bounds_max.y)

	return focus + offset

func _update_occlusion() -> void:
	for mesh in _hidden_meshes:
		if is_instance_valid(mesh):
			mesh.transparency = 0
	_hidden_meshes.clear()
	
	var space := get_world_3d().direct_space_state
	var origin := cam.global_position
	var dest := target.global_position + Vector3(0, 0.8, 0)
	
	var query := PhysicsRayQueryParameters3D.create(origin, dest)
	query.exclude = [target.get_rid()] if target is CollisionObject3D else []
	
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	
	var collider: Node = hit.collider
	if not collider.is_in_group("occluder"):
		return
	
	for child in collider.find_children("*", "GeometryInstance3D", true, false):
		if child is GeometryInstance3D:
			child.transparency = faded_transparency
			_hidden_meshes.append(child)
