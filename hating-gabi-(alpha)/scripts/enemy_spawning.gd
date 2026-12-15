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
	var interior := BuildingManager.get_current_interior()
	var container: Node
	var cap := max_enemies
	var spawn_pos: Vector2

	if interior != null:
		# Inside a building: spawn into the interior's own Enemies node.
		if not interior.allow_enemy_spawns:
			return
		container = interior.enemy_container
		cap = interior.max_enemies
		spawn_pos = interior.get_enemy_spawn_position(player.global_position)
	else:
		container = get_tree().get_first_node_in_group("enemy_container")
		if container == null:
			container = get_tree().current_scene
		var angle := randf_range(0.0, TAU)
		var dist := randf_range(min_spawn_radius, max_spawn_radius)
		spawn_pos = player.global_position + Vector2.RIGHT.rotated(angle) * dist

	if container == null or _count_enemies_in(container) >= cap:
		return

	var enemy := duwende_scene.instantiate() as Node2D
	if enemy == null:
		return
	container.add_child(enemy)
	enemy.global_position = spawn_pos

# Counts only the enemies of the current area, so frozen overworld enemies
# don't use up the interior's cap (and the other way around).
func _count_enemies_in(container: Node) -> int:
	var n := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if container.is_ancestor_of(e):
			n += 1
	return n
