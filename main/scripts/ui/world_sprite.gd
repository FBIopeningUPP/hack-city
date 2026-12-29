extends Sprite3D

@export var reference_ortho_size: float = 18.0

var _base_pixel_size: float = 0.001
var _last_ortho_size: float = -1.0


func _ready() -> void:
	_base_pixel_size = pixel_size


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		if not is_equal_approx(cam.size, _last_ortho_size):
			_last_ortho_size = cam.size
			pixel_size = _base_pixel_size * (cam.size / reference_ortho_size)
	else:
		_last_ortho_size = -1.0
		pixel_size = _base_pixel_size
