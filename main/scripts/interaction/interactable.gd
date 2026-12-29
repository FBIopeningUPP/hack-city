class_name Interactable
extends Area3D

signal interacted(by: Node3D)

@export var prompt_text: String = "Interact"
@export var enabled: bool = true

func interact(by: Node3D) -> void:
	if not enabled:
		return
	interacted.emit(by)
	_on_interacted(by)

func _on_interacted(_by: Node3D) -> void:
	print("Interacted with: ", name)
