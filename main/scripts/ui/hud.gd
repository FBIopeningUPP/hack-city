class_name HUD
extends CanvasLayer

@onready var cash_label: Label = $CashPanel/MarginContainer/CashLabel

func _ready() -> void:
	GameState.money_changed.connect(_on_money_changed)
	_on_money_changed(GameState.money)

func _on_money_changed(new_amount: int) -> void:
	cash_label.text = "$%d" % new_amount
