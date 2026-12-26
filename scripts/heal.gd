extends Node2D

signal healed

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		healed.emit()
