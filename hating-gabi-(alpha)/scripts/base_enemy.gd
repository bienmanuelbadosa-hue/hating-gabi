class_name BaseEnemy
extends Node2D

@export var max_hp: int = 20
@export var speed: float = 65.0
@export var damage: int = 1
@export var stop_distance: float = 2.0

var hp: int

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")

func _ready() -> void:
	hp = max_hp
	add_to_group("enemies")

func _process(delta: float) -> void:
	_update_movement(delta)

func _update_movement(delta: float) -> void:
	var player := _find_player()
	if player == null:
		return

	var to_player := player.global_position - global_position
	if to_player.length() > stop_distance:
		global_position += to_player.normalized() * speed * delta
		if sprite != null and abs(to_player.x) > 0.01:
			sprite.flip_h = to_player.x < 0.0

func _find_player() -> Node2D:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(player):
		return null
	if "dead" in player and player.dead:
		return null
	return player

func take_damage(amount: int) -> void:
	print ("Dummy received ", amount, " damage.")
	hp -= amount
	if hp <= 0:
		queue_free()
