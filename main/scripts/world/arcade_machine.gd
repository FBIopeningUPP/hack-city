class_name ArcadeMachine
extends Node3D

@export var machine_name: String = "Arcade"
@export var play_cost: int = 10
@export var small_win: int = 25
@export var jackpot_win: int = 50
@export var spin_duration: float = 1.4

@onready var interact_area: Interactable = $InteractArea
@onready var status_label: Label3D = $StatusLabel

var _playing: bool = false
var _spin_timer: float = 0
var _roll_tick: float = 0
var _symbols: Array[String] = ["7", "★", "♦", "♥"]

func _ready() -> void:
	interact_area.interacted.connect(_on_interacted)
	_set_idle_ui()

func _process(delta: float) -> void:
	if not _playing:
		return
	
	_spin_timer -= delta
	_roll_tick -= delta
	
	if _roll_tick <= 0:
		_roll_tick = 0.1
		var a := _symbols[randi() % _symbols.size()]
		var b := _symbols[randi() % _symbols.size()]
		var c := _symbols[randi() % _symbols.size()]
		status_label.text = "%s\n[ %s | %s | %s ]" % [machine_name, a, b, c]
	
	if _spin_timer <= 0:
		_finish_spin()

func _on_interacted(by: Node3D) -> void:
	if _playing:
		return
	if not GameState.spend_money(play_cost):
		status_label.text = "%s\nNeed $%d!" % [machine_name, play_cost]
		return
	
	_playing = true
	_spin_timer = spin_duration
	_roll_tick = 0
	interact_area.enabled = false
	
	if by is Player:
		(by as Player).play_one_shot(&"interact-right")

func _finish_spin() -> void:
	_playing = false
	var roll := randf()
	
	if roll > 0.85:
		GameState.add_money(jackpot_win)
		get_tree().call_group("hud", "show_toast", "JACKPOT! +$%d" % jackpot_win)
		status_label.text = "%s\nJACKPOT! +$%d" % [machine_name, jackpot_win]
	elif roll > 0.45:
		GameState.add_money(small_win)
		status_label.text = "%s\nWIN! +$%d" % [machine_name, jackpot_win]
	else:
		status_label.text = "%s\nTry Again!" % machine_name
	
	interact_area.prompt_text = "Play (-$%d)" % play_cost
	interact_area.enabled = true

func _set_idle_ui() -> void:
	status_label.text = "%s\n$%d / play" % [machine_name, play_cost]
	interact_area.prompt_text = "Play (-$%d)" % play_cost
