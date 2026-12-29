class_name IsoCamera
extends Node3D

@export var target: Node3D
@export var follow_speed: float = 8.0
@export var cam_distance: float = 24.0

@export_group("Orbit (Iso View)")
@export var orbit_sensitivity: float = 0.25
@export var min_pitch: float = -75.0
@export var max_pitch: float = -15.0

@export_group("Eye View (First Person)")
@export var eye_height: float = 0.58
@export var eye_fov: float = 70.0
@export var look_sensitivity: float = 0.18
@export var eye_min_pitch: float = -70.0
@export var eye_max_pitch: float = 75.0

@export_group("Zoom")
@export var zoom_step: float = 1.5
@export var min_size: float = 10.0
@export var max_size: float = 28.0

@export_group("Bounds")
@export var use_bounds: bool = false
@export var bounds_min: Vector2 = Vector2(-300.0, -200.0)
@export var bounds_max: Vector2 = Vector2(300.0, 200.0)

@export_group("Occlusion")
@export var enable_occlusion: bool = true
@export var faded_transparency: float = 0.65

@onready var cam: Camera3D = $Camera3D

var is_eye_view: bool = false
var _orbiting: bool = false
var _hidden_meshes: Array[GeometryInstance3D] = []
var _saved_iso_rot: Vector3 = Vector3(-35.264, 45.0, 0.0)


func _ready() -> void:
	rotation_degrees = _saved_iso_rot
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.position = Vector3(0.0, 0.0, cam_distance)

	if target:
		global_position = _get_desired_position()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_V:
			toggle_view_mode()
			return
		if event.keycode == KEY_ESCAPE and is_eye_view:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			return

	if is_eye_view:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotation_degrees.y -= event.relative.x * look_sensitivity
			rotation_degrees.x = clampf(
				rotation_degrees.x - event.relative.y * look_sensitivity,
				eye_min_pitch,
				eye_max_pitch
			)
		return

	# Isometric view controls
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			_orbiting = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.size = clampf(cam.size - zoom_step, min_size, max_size)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.size = clampf(cam.size + zoom_step, min_size, max_size)

	elif event is InputEventMouseMotion and _orbiting:
		rotation_degrees.y -= event.relative.x * orbit_sensitivity
		rotation_degrees.x = clampf(
			rotation_degrees.x - event.relative.y * orbit_sensitivity,
			min_pitch,
			max_pitch
		)


func _physics_process(delta: float) -> void:
	if not target:
		return

	if is_eye_view:
		global_position = target.global_position + Vector3(0.0, eye_height, 0.0)
		return

	var desired := _get_desired_position()
	var weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired, weight)

	if enable_occlusion:
		_update_occlusion()


func toggle_view_mode() -> void:
	is_eye_view = not is_eye_view
	_clear_hidden_meshes()

	if is_eye_view:
		_saved_iso_rot = rotation_degrees
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = eye_fov
		cam.position = Vector3.ZERO
		rotation_degrees = Vector3(0.0, rotation_degrees.y, 0.0)
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_set_target_visuals_visible(false)
	else:
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.position = Vector3(0.0, 0.0, cam_distance)
		rotation_degrees = _saved_iso_rot
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_set_target_visuals_visible(true)


func _set_target_visuals_visible(is_visible: bool) -> void:
	if not target:
		return
	var visuals := target.get_node_or_null("Visuals") as Node3D
	if visuals:
		visuals.visible = is_visible


func _get_desired_position() -> Vector3:
	var focus := target.global_position

	if use_bounds:
		focus.x = clampf(focus.x, bounds_min.x, bounds_max.x)
		focus.z = clampf(focus.z, bounds_min.y, bounds_max.y)

	return focus


func _clear_hidden_meshes() -> void:
	for mesh in _hidden_meshes:
		if is_instance_valid(mesh):
			mesh.transparency = 0.0
	_hidden_meshes.clear()


func _update_occlusion() -> void:
	_clear_hidden_meshes()

	var space := get_world_3d().direct_space_state
	var origin := cam.global_position
	var dest := target.global_position + Vector3(0.0, 0.8, 0.0)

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
