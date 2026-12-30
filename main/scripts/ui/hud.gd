class_name HUD
extends CanvasLayer

@onready var cash_label: Label = $CashPanel/MarginContainer/CashLabel

@export var interactor: Interactor
@onready var interact_panel: PanelContainer = $InteractPanel
@onready var interact_label: Label = $InteractPanel/MarginContainer/HBoxContainer/InteractLabel

@export var day_night: DayNightCycle
@onready var clock_label: Label = $ClockPanel/MarginContainer/ClockLabel

@onready var speed_panel: PanelContainer = $SpeedPanel
@onready var speed_label: Label = $SpeedPanel/MarginContainer/SpeedLabel

@onready var toast_panel: PanelContainer = $ToastPanel
@onready var toast_label: Label = $ToastPanel/MarginContainer/ToastLabel
var _toast_timer: float = 0

var _current_interactable: Interactable = null

func _ready() -> void:
	GameState.money_changed.connect(_on_money_changed)
	_on_money_changed(GameState.money)
	
	interact_panel.visible = false
	if not interactor:
		var player := get_tree().get_first_node_in_group("player")
		if not player:
			player = get_parent().get_node_or_null("Player")
		if player:
			interactor = player.get_node_or_null("Interactor") as Interactor
	if interactor:
		interactor.focus_changed.connect(_on_focused_changed)
	
	if not day_night:
		day_night = get_parent().get_node_or_null("DayNightCycle") as DayNightCycle
	if day_night:
		day_night.time_updated.connect(_on_time_updated)
		_on_time_updated(day_night.current_hour)
	
	speed_panel.visible = false
	toast_panel.visible = false

func _on_money_changed(new_amount: int) -> void:
	cash_label.text = "$%d" % new_amount

func _on_focused_changed(interactable: Interactable) -> void:
	_current_interactable = interactable
	_update_prompt_visibility()

func _update_prompt_visibility() -> void:
	var cam := get_tree().get_first_node_in_group("iso_camera") as IsoCamera
	var in_eye_view := cam != null and cam.is_eye_view

	if _current_interactable and in_eye_view:
		interact_label.text = _current_interactable.prompt_text
		interact_panel.visible = true
	else:
		interact_panel.visible = false

func _on_time_updated(hour: float) -> void:
	var h := int(hour) % 24
	var m := int((hour - floor(hour)) * 60)
	var suffix := "AM" if h < 12 else "PM"
	var h12 := h % 12
	if h12 == 0:
		h12 = 12
	clock_label.text = "%02d:%02d %s" % [h12, m, suffix]

func _process(delta: float) -> void:
	var cam := get_tree().get_first_node_in_group("iso_camera") as IsoCamera
	if cam and cam.target is Car:
		var car := cam.target as Car
		var kmh := int(Vector2(car.velocity.x, car.velocity.z).length() * 3.6)
		speed_label.text = "%d km/h" % kmh
		speed_panel.visible = true
	else:
		speed_panel.visible = false
	if _toast_timer > 0:
		_toast_timer -= delta
		if _toast_timer <= 0:
			toast_panel.visible = false

func show_toast(message: String, duration: float = 2.2) -> void:
	toast_label.text = message
	toast_panel.visible = true
	_toast_timer = duration
