extends Node

var duwende_scene: PackedScene

var spawning_enabled: bool = true
var spawn_interval: float = 2.0
var min_spawn_radius: float = 280.0
var max_spawn_radius: float = 520.0
var max_enemies: int = 20

var _timer: float = 0.0

func _process(delta: float) -> void:
	if not spawning_enabled or duwende_scene == null:
		return

	var player := _get_player()
	if player == null:
		return

	_timer += delta
	if _timer >= spawn_interval:
		_timer = 0.0
		_spawn_duwende(player)

func _get_player() -> Node2D:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(player):
		return null
	if "dead" in player and player.dead:
		return null
	return player

func _spawn_duwende(player: Node2D) -> void:
	if get_tree().get_nodes_in_group("enemies").size() >= max_enemies:
		return

	var scene_root := get_tree().current_scene
	if scene_root == null:
		return

	var enemy := duwende_scene.instantiate() as Node2D
	if enemy == null:
		return

	var angle := randf_range(0.0, TAU)
	var dist := randf_range(min_spawn_radius, max_spawn_radius)
	var spawn_pos := player.global_position + Vector2.RIGHT.rotated(angle) * dist

	var container := scene_root.get_node_or_null("Enemies")
	if container != null:
		container.add_child(enemy)
	else:
		scene_root.add_child(enemy)

	enemy.global_position = spawn_pos
