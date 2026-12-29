class_name ShopStall
extends Node3D

@export var shop_name: String = "Coffee Stand"
@export var max_stock: int = 5
@export var restock_cost: int = 20
@export var sell_price: int = 15

@onready var interact_area: Interactable = $InteractArea
@onready var status_label: Label3D = $StatusLabel

var stock: int = 3

func _ready() -> void:
	interact_area.interacted.connect(_on_interacted)
	_refresh_ui()

func _on_interacted(by: Node3D) -> void:
	if stock > 0:
		stock -= 1
		GameState.add_money(sell_price)
		if by is Player:
			(by as Player).play_one_shot(&"interact-right")
	else:
		if GameState.spend_money(restock_cost):
			stock = max_stock
			if by is Player:
				(by as Player).play_one_shot(&"pick-up")
	_refresh_ui()

func _refresh_ui() -> void:
	if stock > 0:
		status_label.text = "%s\nStock: %d/%d" % [shop_name, stock, max_stock]
		interact_area.prompt_text = "sell (+$%d)" % sell_price
	else:
		status_label.text = "%s\nEMPTY" % shop_name
		interact_area.prompt_text = "Restock (-$%d)" % restock_cost
