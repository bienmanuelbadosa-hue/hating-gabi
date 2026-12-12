extends StaticBody2D

@export var damage := 1
@export var max_health: float = 100.0

var current_health: float

func _ready() -> void:
	add_to_group("enemies")
	current_health = max_health

func take_damage(amount: float) -> void:
	current_health -= amount
	
	print ("Dummy received ", amount, " damage.")
	
	if current_health <= 0:
		die()

func die() -> void:
	print("Dummy Defeated!")
	queue_free()
