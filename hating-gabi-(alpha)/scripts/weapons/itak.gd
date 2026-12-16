extends Node2D

class_name Itak

@export var stats: ItakStats

@onready var attack_timer: Timer = $AttackTimer
@onready var slash: Node2D = $Slash
@onready var slash_visual: AnimatedSprite2D = $Slash/SlashVisual
@onready var slash_hitbox: Area2D = $Slash/SlashHitbox


var damage_multiplier: float = 1.0
var cooldown_multiplier: float = 1.0
var size_multiplier: float = 1.0

var attack_in_progress: bool = false
var enemies_hit: Array[Node2D] = []

# Temporary default facing direction.
# We'll connect this to the player's actual facing direction later.
var last_facing_direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	if stats == null:
		push_error("ItakStats resource is not assigned!")
		return

	slash.visible = false
	slash_hitbox.monitoring = false

	slash_hitbox.body_entered.connect(_on_body_entered)

	attack_timer.wait_time = get_attack_cooldown()
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()


# -------------------------
# STAT GETTERS
# -------------------------

func get_damage() -> float:
	return stats.damage * damage_multiplier


func get_attack_cooldown() -> float:
	return stats.attack_cooldown * cooldown_multiplier


func get_size() -> float:
	return stats.size * size_multiplier


func get_knockback() -> float:
	return stats.knockback


func get_max_level() -> int:
	return stats.max_level


# -------------------------
# TARGETING
# -------------------------

func find_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance: float = INF

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy is Node2D:
			continue

		var distance = global_position.distance_to(
			enemy.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy

	return nearest_enemy

# -------------------------
# ATTACKING
# -------------------------

func _on_attack_timer_timeout() -> void:
	if not attack_in_progress:
		attack()
		slash_visual.flip_v = not slash_visual.flip_v

func attack() -> void:
	var target = find_nearest_enemy()

	var direction = last_facing_direction

	if target != null:
		direction = (
			target.global_position - global_position
		).normalized()

	# Remember the direction of the latest attack.
	if direction != Vector2.ZERO:
		last_facing_direction = direction

	# Rotate the entire slash.
	slash.global_rotation = direction.angle()
	slash.position = direction * 10.0
	# Scale the visual and hitbox together.
	slash.scale = Vector2.ONE * (get_size() / 55.0)

	# Prepare the hitbox for this attack.
	enemies_hit.clear()
	slash.visible = true
	slash_hitbox.monitoring = true

	attack_in_progress = true

	# Start the animation.
	slash_visual.play("slash")

	# Wait until the animation finishes.
	await slash_visual.animation_finished

	# Disable the hitbox and hide the slash.
	slash_hitbox.monitoring = false
	slash.visible = false

	attack_in_progress = false


# -------------------------
# DAMAGE DETECTION
# -------------------------

func _on_body_entered(body: Node2D) -> void:
	if not attack_in_progress:
		return

	if not body.is_in_group("enemies"):
		return

	# Prevent multiple hits during one slash.
	if enemies_hit.has(body):
		return

	enemies_hit.append(body)

	if body.has_method("take_damage"):
		body.take_damage(get_damage())
		
		
