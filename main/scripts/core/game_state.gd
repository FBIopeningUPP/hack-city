extends Node

signal money_changed(new_amonut: int)

@export var starting_money: int = 250

var money: int = 0

func _ready() -> void:
	money = starting_money
	money_changed.emit(money)

func add_money(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	money_changed.emit(money)

func can_afford(amount: int) -> bool:
	return money >= amount

func spend_money(amount: int) -> bool:
	if amount <= 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true
	
