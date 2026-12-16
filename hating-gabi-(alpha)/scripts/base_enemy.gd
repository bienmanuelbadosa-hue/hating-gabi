class_name BaseEnemy
extends Node2D

@export var max_hp: int = 20
@export var speed: float = 65.0
@export var damage: int = 1
@export var stop_distance: float = 12.0

# Enemy-to-enemy spacing
@export var separation_radius: float = 24.0
@export var separation_strength: float = 1.5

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

	var move_dir := Vector2.ZERO
	var to_player := player.global_position - global_position
	if to_player.length() > stop_distance:
		move_dir += to_player.normalized()

	move_dir += _compute_separation() * separation_strength

	if move_dir.length_squared() > 0.0001:
		move_dir = move_dir.normalized()
		global_position += move_dir * speed * delta
		if sprite != null and abs(move_dir.x) > 0.01:
			sprite.flip_h = move_dir.x < 0.0

func _compute_separation() -> Vector2:
	var push := Vector2.ZERO
	var count := 0

	for node in get_tree().get_nodes_in_group("enemies"):
		if node == self or not (node is Node2D):
			continue
		var other := node as Node2D
		var offset := global_position - other.global_position
		var dist := offset.length()
		if dist > 0.001 and dist < separation_radius:
			push += (offset / dist) * ((separation_radius - dist) / separation_radius)
			count += 1

	return push / float(count) if count > 0 else Vector2.ZERO

func _find_player() -> Node2D:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(player):
		return null
	if "dead" in player and player.dead:
		return null
	return player

func take_damage(amount: int) -> void:
	print("Dummy received ", amount, " damage.")
	hp -= amount
	if hp <= 0:
		queue_free()
