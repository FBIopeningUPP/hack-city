class_name RaceTrack
extends Node3D

@export var race_name: String = "Hack City GP"
@export var reward_money: int = 150
@export var time_limit: float = 60

@onready var start_area: Area3D = $StartArea
@onready var checkpoints_root: Node3D = $Checkpoints
@onready var status_label: Label3D = $StatusLabel

var _checkpoints: Array[Area3D] = []
var _current_index: int = 0
var _racing: bool = false
var _elapsed: float = 0

func _ready() -> void:
	start_area.body_entered.connect(_on_start_entered)
	
	for child in checkpoints_root.get_children():
		if child is Area3D:
			var cp := child as Area3D
			var idx = _checkpoints.size()
			_checkpoints.append(cp)
			cp.body_entered.connect(func(body: Node3D): _on_checkpoint_entered(body, idx))
			cp.visible = false
	_refresh_label()

func _process(delta: float) -> void:
	if not _racing:
		return
	
	_elapsed += delta
	if _elapsed >= time_limit:
		_end_race(false)
		return
	
	_refresh_label()

func _on_start_entered(body: Node3D) -> void:
	if _racing or not (body is Car):
		return
	if _checkpoints.is_empty():
		return
	
	_racing = true
	_elapsed = 0
	_current_index = 0
	_checkpoints[0].visible = true
	_refresh_label()

func _on_checkpoint_entered(body: Node3D, idx: int) -> void:
	if not _racing or not (body is Car) or idx != _current_index:
		return
	
	_checkpoints[_current_index].visible = false
	_current_index += 1
	
	if _current_index >= _checkpoints.size():
		_end_race(true)
	else:
		_checkpoints[_current_index].visible = true
		_refresh_label()

func _end_race(won: bool) -> void:
	_racing = false
	for cp in _checkpoints:
		cp.visible = false
	
	if won:
		GameState.add_money(reward_money)
		get_tree().call_group("hud", "show_toast", "FINISH! +$%d" % reward_money)
		status_label.text = "%s\nFINISH! +$%d (%.1fs)" % [race_name, reward_money, _elapsed]
	else:
		status_label.text = "%s\nTIME UP!" % race_name

func _refresh_label() -> void:
	if _racing:
		status_label.text = "%s\nCP %d/%d %.1fs" % [
			race_name,
			_current_index + 1,
			_checkpoints.size(),
			time_limit - _elapsed
		]
	else:
		status_label.text = "%s\nDrive here to race (+$%d)" % [race_name, reward_money]
