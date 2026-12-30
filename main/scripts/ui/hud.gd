class_name HUD
extends CanvasLayer

@onready var cash_label: Label = $CashPanel/MarginContainer/CashLabel

@export var interactor: Interactor
@onready var interact_panel: PanelContainer = $InteractPanel
@onready var interact_label: Label = $InteractPanel/MarginContainer/HBoxContainer/InteractLabel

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

func _process(_delta: float) -> void:
	_update_prompt_visibility()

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
