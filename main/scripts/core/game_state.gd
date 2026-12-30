extends Node

signal money_changed(new_amonut: int)

@export var starting_money: int = 250

var money: int = 0
const SAVE_PATH := "user://save.json"
var owned_shops: Dictionary = {}

@export var cash_sfx: AudioStream = preload("res://assets/audio/interface-sounds/Audio/confirmation_001.ogg")

func _ready() -> void:
	money = starting_money
	load_game()
	money_changed.emit(money)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func add_money(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	money_changed.emit(money)
	AudioManager.play_sfx(cash_sfx)

func can_afford(amount: int) -> bool:
	return money >= amount

func spend_money(amount: int) -> bool:
	if amount <= 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true

func mark_shop_owned(shop_id: String) -> void:
	owned_shops[shop_id] = true
	save_game()

func is_shop_owned(shop_id: String) -> bool:
	return owned_shops.get(shop_id, false)

func save_game() -> void:
	var data := {
		"money": money,
		"owned_shops": owned_shops,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		money = int(parsed.get("money", starting_money))
		var shops: Variant = parsed.get("owned_shops", {})
		if shops is Dictionary:
			owned_shops = shops
