@tool
class_name RoadBuilder
extends Node3D
@export var road_scene: PackedScene
@export var count: int = 10
@export var spacing: float = 4.0
@export var direction: Vector3 = Vector3(0.0, 0.0, 1.0)
@export var rebuild: bool = false:
	set(value):
		if value:
			_build()
		rebuild = false
		
func _build() -> void:
	for child in get_children():
		child.queue_free()
	
	if not road_scene:
		return
	
	var dir := direction.normalized()
	for i in count:
		var piece := road_scene.instantiate() as Node3D
		piece.position = dir * (i * spacing)
		add_child(piece)
		piece.owner = get_tree().edited_scene_root
