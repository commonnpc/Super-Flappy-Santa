extends Node

@onready var player = $Node2D/Player
@onready var borders = $Borders


func _process(_delta: float) -> void:
	borders.position.x = player.position.x
