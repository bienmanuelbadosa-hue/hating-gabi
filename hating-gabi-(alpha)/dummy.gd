extends StaticBody2D

@export var damage := 1

func _ready() -> void:
	add_to_group("enemies")
