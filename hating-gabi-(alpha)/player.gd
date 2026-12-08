extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died

@export var speed := 200.0
@export var max_health := 3
@export var invuln_time := 1.0

var health: int
var invulnerable := false
var dead := false

@onready var hurtbox: Area2D = $Hitbox
@onready var sprite: Node2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")
	health = max_health

func _physics_process(_delta: float) -> void:
	if dead:
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * speed
	move_and_slide()

	# Poll overlaps so standing inside an enemy still hurts once i-frames end
	if not invulnerable:
		for body in hurtbox.get_overlapping_bodies():
			if body.is_in_group("enemies"):
				take_damage(body.damage if "damage" in body else 1)
				break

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
	var tween := create_tween().set_loops(int(invuln_time / 0.2))
	tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(invuln_time).timeout
	sprite.modulate.a = 1.0
	invulnerable = false

func die() -> void:
	dead = true
	velocity = Vector2.ZERO
	died.emit()
