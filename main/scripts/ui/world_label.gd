extends Label3D

@export var screen_height_px: float = 28.0
@export var reference_height: float = 1080.0
@export var max_fp_distance: float = 20.0

var _last_ortho_size: float = -1.0
var _last_viewport_height: float = -1.0
var _base_fixed_size: bool = true
var _base_no_depth_test: bool = true


func _ready() -> void:
	_base_fixed_size = fixed_size
	_base_no_depth_test = no_depth_test
	_update_pixel_size()


func _process(_delta: float) -> void:
	_update_pixel_size()


func _update_pixel_size() -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return

	var viewport_height := get_viewport().get_visible_rect().size.y
	if viewport_height <= 0.0:
		return

	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		no_depth_test = _base_no_depth_test
		modulate.a = 1.0
		if is_equal_approx(cam.size, _last_ortho_size) and is_equal_approx(viewport_height, _last_viewport_height):
			return
		_last_ortho_size = cam.size
		_last_viewport_height = viewport_height
		fixed_size = false
		var target_px := screen_height_px * (viewport_height / reference_height)
		var world_height := target_px * cam.size / viewport_height
		pixel_size = world_height / maxf(float(font_size), 1.0)
	else:
		# Perspective (First-person) view:
		# 1. Force depth test so labels don't draw on top of walls/buildings
		# 2. Scale pixel_size correctly for fixed_size (fraction of viewport height)
		#    OR use clean world-space size so text doesn't explode across the screen
		_last_ortho_size = -1.0
		no_depth_test = false
		fixed_size = false
		var dist := global_position.distance_to(cam.global_position)
		if dist > max_fp_distance:
			modulate.a = 0.0
		else:
			modulate.a = clampf(1.0 - (dist - max_fp_distance * 0.6) / (max_fp_distance * 0.4), 0.0, 1.0)
		var desired_world_height := 0.28
		pixel_size = desired_world_height / maxf(float(font_size), 1.0)
