extends Node2D
 
class_name Itak
 
@export var stats: ItakStats
 
@onready var slash_visual: Sprite2D = $SlashVisual
@onready var enemy_detection: Area2D = $EnemyDetection
@onready var attack_timer: Timer = $AttackTimer

 
var damage_multiplier: float = 1.0
var cooldown_multiplier: float = 1.0
var range_multiplier: float = 1.0
 
var attack_in_progress: bool = false
 
 
# -------------------------
# STAT GETTERS
# -------------------------
 
func get_damage() -> float:
	return stats.damage * damage_multiplier
 
 
func get_attack_cooldown() -> float:
	return stats.attack_cooldown * cooldown_multiplier
 
 
func get_attack_range() -> float:
	return stats.attack_range * range_multiplier
 
 
func get_slash_angle() -> float:
	return stats.slash_angle
 
 
func get_knockback() -> float:
	return stats.knockback
 
 
func get_attack_duration() -> float:
	return stats.attack_duration
 
 
func get_max_level() -> int:
	return stats.max_level
 
 
# -------------------------
# INITIALIZATION
# -------------------------
 
func _ready() -> void:
	if stats == null:
		push_error("ItakStats resource is not assigned!")
		return
 
	slash_visual.visible = false
 
	# Configure the attack detection area.
	enemy_detection.monitoring = true
 
	# Start the automatic attack timer.
	attack_timer.wait_time = get_attack_cooldown()
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()
 
 
# -------------------------
# TARGETING
# -------------------------
 
func find_nearest_enemy() -> Node2D:
	var nearest_enemy: Node2D = null
	var nearest_distance: float = get_attack_range()
 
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
	attack()
 
 
func attack() -> void:
	if attack_in_progress:
		return
 
	var target = find_nearest_enemy()
 
	# Do not attack if there are no enemies nearby.
	if target == null:
		return
 
	attack_in_progress = true
 
	# Aim the slash at the nearest enemy.
	var direction = (
		target.global_position - global_position
	).normalized()
 
	slash_visual.global_rotation = direction.angle()
	enemy_detection.global_rotation = direction.angle()
 
	# Display the slash.
	slash_visual.visible = true
 
	# Wait for the next physics frame so overlaps are updated.
	await get_tree().physics_frame
 
	# Check which enemies are inside the slash.
	var enemies_hit = enemy_detection.get_overlapping_bodies()
 
	var forward = Vector2.RIGHT.rotated(
		slash_visual.global_rotation
	)
 
	var half_angle = deg_to_rad(get_slash_angle() / 2.0)
 
	for enemy in enemies_hit:
		if not enemy.is_in_group("enemies"):
			continue
 
		var distance = global_position.distance_to(
			enemy.global_position
		)
 
		if distance > get_attack_range():
			continue
 
		var direction_to_enemy = (
			enemy.global_position - global_position
		).normalized()
 
		var angle_difference = abs(
			forward.angle_to(direction_to_enemy)
		)
 
		# Only hit enemies inside the slash angle.
		if angle_difference > half_angle:
			continue
 
		if enemy.has_method("take_damage"):
			enemy.take_damage(get_damage())
 
	# Keep the slash visible for its configured duration.
	await get_tree().create_timer(
		get_attack_duration()
	).timeout
 
	slash_visual.visible = false
	attack_in_progress = false
