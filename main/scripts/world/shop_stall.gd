class_name ShopStall
extends Node3D

@export var shop_name: String = "Coffee Stand"
@export var owned: bool = true
@export var purchase_price: int = 100
@export var max_stock: int = 5
@export var restock_cost: int = 20
@export var sell_price: int = 15

@export_group("Passive Income")
@export var auto_sell: bool = true
@export var sale_interval: float = 8

@onready var interact_area: Interactable = $InteractArea
@onready var status_label: Label3D = $StatusLabel

var stock: int = 3
var _sale_timer: float = 0.0

func _ready() -> void:
	interact_area.interacted.connect(_on_interacted)
	_sale_timer = sale_interval
	_refresh_ui()

func _process(delta: float) -> void:
	if not owned or not auto_sell or stock <= 0:
		return
	
	_sale_timer -= delta
	if _sale_timer <= 0:
		_sale_timer = sale_interval
		stock -= 1
		GameState.add_money(sell_price)
		_refresh_ui()

func _on_interacted(by: Node3D) -> void:
	if not owned:
		if GameState.spend_money(purchase_price):
			owned = true
			GameState.mark_shop_owned(shop_name)
			stock = max_stock
			_sale_timer = sale_interval
			if by is Player:
				(by as Player).play_one_shot(&"interact-right")
		_refresh_ui()
		return
	
	if stock > 0:
		stock -= 1
		GameState.add_money(sell_price)
		_sale_timer = sale_interval
		if by is Player:
			(by as Player).play_one_shot(&"interact-right")
	else:
		if GameState.spend_money(restock_cost):
			stock = max_stock
			_sale_timer = sale_interval
			if by is Player:
				(by as Player).play_one_shot(&"pick-up")
	
	if GameState.is_shop_owned(shop_name):
		owned = true
	
	_refresh_ui()

func _refresh_ui() -> void:
	if not owned:
		status_label.text = "%s\nFOR SALE: $%d" % [shop_name, purchase_price]
		interact_area.prompt_text = "Buy ($%d)" % purchase_price
		return
		
	if stock > 0:
		status_label.text = "%s\nStock: %d/%d" % [shop_name, stock, max_stock]
		interact_area.prompt_text = "sell (+$%d)" % sell_price
	else:
		status_label.text = "%s\nEMPTY" % shop_name
		interact_area.prompt_text = "Restock (-$%d)" % restock_cost
