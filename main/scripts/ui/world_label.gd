extends Label3D

@export var screen_height_px: float = 28.0
@export var reference_height: float = 1080.0

var _last_ortho_size: float = -1.0
var _last_viewport_height: float = -1.0
var _base_fixed_size: bool = true


func _ready() -> void:
	_base_fixed_size = fixed_size
	_update_pixel_size()


func _process(_delta: float) -> void:
	_update_pixel_size()


func _update_pixel_size() -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return

	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		var viewport_height := get_viewport().get_visible_rect().size.y
		if is_equal_approx(cam.size, _last_ortho_size) and is_equal_approx(viewport_height, _last_viewport_height):
			return
		_last_ortho_size = cam.size
		_last_viewport_height = viewport_height
		fixed_size = false
		var target_px := screen_height_px * (viewport_height / reference_height)
		var world_height := target_px * cam.size / viewport_height
		pixel_size = world_height / maxf(float(font_size), 1.0)
	else:
		fixed_size = _base_fixed_size
		pixel_size = screen_height_px * (get_viewport().get_visible_rect().size.y / reference_height) / maxf(float(font_size), 1.0)
