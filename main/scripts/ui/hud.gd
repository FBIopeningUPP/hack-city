class_name HUD
extends CanvasLayer

@export var interactor: Interactor

@onready var prompt_panel: PanelContainer = $PromptPanel
@onready var prompt_label: Label = $PromptPanel/PromptLabel

func _ready() -> void:
	prompt_panel.visible = false
	if interactor:
		interactor.focus_changed.connect(_on_focus_changed)

func _on_focus_changed(interactable: Interactable)-> void:
	if interactable:
		prompt_label.text = "[E] %s" % interactable.prompt_text
		prompt_panel.visible = true
	else:
		prompt_panel.visible = false
