class_name ShopUpgrade
extends Interactable

@export var shop: ShopStall
@export var upgrade_cost: int = 80
@export var sell_bonus: int = 10
@export var stock_bonus: int = 3

var level: int = 1
var _interact: Interactable


func _ready() -> void:
	_interact = self
	interacted.connect(_on_interacted)
	_refresh()


func _on_interacted(by: Node3D) -> void:
	if not shop or not shop.owned:
		get_tree().call_group("hud", "show_toast", "Buy the shop first!")
		return
	if not GameState.spend_money(upgrade_cost):
		get_tree().call_group("hud", "show_toast", "Need $%d!" % upgrade_cost)
		return

	level += 1
	shop.sell_price += sell_bonus
	shop.max_stock += stock_bonus
	shop.stock = shop.max_stock
	upgrade_cost = int(upgrade_cost * 1.5)
	get_tree().call_group("hud", "show_toast", "%s Lv.%d!" % [shop.shop_name, level])
	_refresh()


func _refresh() -> void:
	if _interact:
		_interact.prompt_text = "Upgrade (-$%d)" % upgrade_cost
