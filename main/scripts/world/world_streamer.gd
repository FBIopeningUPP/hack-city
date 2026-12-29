class_name WorldStreamer
extends Node3D

@export var target: Node3D
@export var view_distance: float = 140.0
@export var check_interval: float = 0.5

var _timer: float = 0.0

func _process(delta: float) -> void:
	if not target:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = check_interval
	var focus := target.global_position
	var max_dist_sq := view_distance * view_distance
	for child in get_children():
		var node := child as Node3D
		if node:
			var dist_sq: float = node.global_position.distance_squared_to(focus)
			node.visible = dist_sq <= max_dist_sq
