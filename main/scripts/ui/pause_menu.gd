class_name PauseMenu
extends CanvasLayer

@onready var resume_btn: Button = $Dim/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResumeBtn
@onready var save_btn: Button = $Dim/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SaveBtn
@onready var reset_btn: Button = $Dim/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ResetBtn
@onready var quit_btn: Button = $Dim/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/QuitBtn

var _prev_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_VISIBLE

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	resume_btn.pressed.connect(toggle_pause)
	save_btn.pressed.connect(_on_save_pressed)
	reset_btn.pressed.connect(_on_reset_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_P or event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			toggle_pause()

func toggle_pause() -> void:
	var pausing := not get_tree().paused
	get_tree().paused = pausing
	visible = pausing
	
	if pausing:
		_prev_mouse_mode = Input.mouse_mode
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		save_btn.text = "Save Game"
	else:
		Input.mouse_mode = _prev_mouse_mode

func _on_save_pressed() -> void:
	GameState.save_game()
	save_btn.text = "Saved!"
	
func _on_reset_pressed() -> void:
	if FileAccess.file_exists(GameState.SAVE_PATH):
		DirAccess.remove_absolute(GameState.SAVE_PATH)
	GameState.money = GameState.starting_money
	GameState.owned_shops.clear()
	GameState.money_changed.emit(GameState.money)
	toggle_pause()

func _on_quit_pressed() -> void:
	GameState.save_game()
	get_tree().quit()
