class_name MainWorld
extends Node3D

@export var starting_district: Node3D
@export var player: Player
@export var iso_camera: IsoCamera

func _ready() -> void:
	if player and starting_district:
		var spawn := starting_district.get_node_or_null("SpawnPoint") as Marker3D
		if spawn:
			player.global_position = spawn.global_position
	
	if iso_camera and player:
		iso_camera.target = player
		player.camera = iso_camera.get_node_or_null("Camera3D") as Camera3D
