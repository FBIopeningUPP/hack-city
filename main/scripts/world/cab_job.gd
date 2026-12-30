class_name CabJob
extends Node3D

@export var min_fare: int = 40
@export var max_fare: int = 100
@export var bob_height: float = 0.16
@export var bob_speed: float = 3.2
@export var flash_speed: float = 5.5

@onready var pickup_zone: Area3D = $PickupZone
@onready var pickup_marker: Node3D = $PickupZone/Marker
@onready var dropoff_points: Node3D = $DropoffPoints
@onready var dropoff_marker: MeshInstance3D = $DropoffMarker
@onready var dropoff_area: Area3D = $DropoffMarker/Area3D
@onready var status_label: Label3D = $StatusLabel

var _active: bool = false
var _current_fare: int = 0
var _marker_base_y: float = 0.22
var _time: float = 0.0
var _pickup_mat: StandardMaterial3D

func _ready() -> void:
	pickup_zone.body_entered.connect(_on_pickup_entered)
	dropoff_area.body_entered.connect(_on_dropoff_entered)
	dropoff_marker.visible = false
	_marker_base_y = pickup_marker.position.y
	var bar := pickup_marker.get_node_or_null("LeftBar") as MeshInstance3D
	if bar and bar.mesh:
		_pickup_mat = bar.mesh.surface_get_material(0) as StandardMaterial3D
	_refresh_label()

func _process(delta: float) -> void:
	_time += delta
	pickup_marker.position.y = _marker_base_y + sin(_time * bob_speed) * bob_height
	if _pickup_mat:
		var pulse := 0.5 + 0.5 * sin(_time * flash_speed)
		var col := Color(1.0, 0.48, 0.05).lerp(Color(1.0, 0.96, 0.88), pulse * 0.75)
		_pickup_mat.albedo_color = col
		_pickup_mat.emission = col
		_pickup_mat.emission_energy_multiplier = 1.4 + pulse * 1.8

func _on_pickup_entered(body: Node3D) -> void:
	if _active or not (body is Car):
		return
	
	var points := dropoff_points.get_children()
	if points.is_empty():
		return
	
	var dest := points[randi() % points.size()] as Node3D
	_current_fare = randi_range(min_fare, max_fare)
	_active = true
	
	dropoff_marker.global_position = dest.global_position
	dropoff_marker.visible = true
	_refresh_label()

func _on_dropoff_entered(body: Node3D) -> void:
	if not _active or not (body is Car):
		return
	
	_active = false
	dropoff_marker.visible = false
	GameState.add_money(_current_fare)
	get_tree().call_group("hud", "show_toast", "+$%d Cab Fare!" % _current_fare)
	_refresh_label()

func _refresh_label() -> void:
	if _active:
		status_label.text = "CAB JOB ACTIVE\nDrop off for +$%d" % _current_fare
	else:
		status_label.text = "TAXI STAND\nDrive here for a fare"
