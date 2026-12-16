extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died
signal xp_changed(xp: int, xp_to_next: int)
signal leveled_up(new_level: int)

@export var speed := 100.0
@export var max_health := 3
@export var invuln_time := 1.0

var health: int
var invulnerable := false
var dead := false

var xp := 0
var level := 1
var xp_to_next := 5

@onready var hurtbox: Area2D = get_node_or_null("Hitbox")
@onready var sprite: Sprite2D = get_node_or_null("FarmerOka")

func _ready() -> void:
	add_to_group("player")
	health = max_health

func _physics_process(_delta: float) -> void:
	if dead:
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	if Input.is_action_pressed("move_right"):
		sprite.flip_h = false
	if Input.is_action_pressed("move_left"):
		sprite.flip_h = true
	
	move_and_slide()

	if not invulnerable and hurtbox != null:
		_check_enemy_overlap()

func _check_enemy_overlap() -> void:
	for area in hurtbox.get_overlapping_areas():
		var enemy := _resolve_enemy_from_node(area)
		if enemy != null:
			take_damage(enemy.damage if "damage" in enemy else 1)
			return

	for body in hurtbox.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			take_damage(body.damage if "damage" in body else 1)
			return

func _resolve_enemy_from_node(node: Node) -> Node:
	var current: Node = node
	while current != null:
		if current.is_in_group("enemies"):
			return current
		if current == self:
			break
		current = current.get_parent()
	return null

func take_damage(amount: int) -> void:
	if invulnerable or dead:
		return
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)

	if health == 0:
		die()
	else:
		_start_invulnerability()

func _start_invulnerability() -> void:
	invulnerable = true
	if sprite != null:
		var tween := create_tween().set_loops(max(1, int(invuln_time / 0.2)))
		tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
		tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

	var timer := get_tree().create_timer(invuln_time)
	await timer.timeout
	if is_inside_tree():
		invulnerable = false

func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = int(xp_to_next * 1.5)
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_to_next)

func die() -> void:
	dead = true
	velocity = Vector2.ZERO
	died.emit()
