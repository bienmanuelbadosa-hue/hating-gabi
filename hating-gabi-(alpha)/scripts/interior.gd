class_name Interior
extends Node2D
## Required children: SpawnPoint (Marker2D), ExitDoor (Area2D) with a Prompt (Label).
## Optional: PuzzleSlot (Marker2D). Leave it out for interiors with no puzzle.

signal puzzle_solved(building_id: String)

## Turn off for safe rooms (for example the sari-sari store).
@export var allow_enemy_spawns := true
## Where enemies may appear, in this scene's local coordinates (keep it inside the walls).
@export var enemy_spawn_area := Rect2(-140, -92, 280, 184)
## Cap for this room (the overworld cap is in enemy_spawning.gd).
@export var max_enemies := 8

@onready var _spawn_point: Marker2D = $SpawnPoint
@onready var _exit_door: Area2D = $ExitDoor
@onready var _prompt: Label = $ExitDoor/Prompt
@onready var _puzzle_slot: Marker2D = get_node_or_null("PuzzleSlot")

var building_id := ""
var _player_near := false
var enemy_container: Node2D

func _ready() -> void:
	_prompt.visible = false
	enemy_container = Node2D.new()
	enemy_container.name = "Enemies"
	add_child(enemy_container)


func setup(id: String, puzzle_scene: PackedScene) -> void:
	building_id = id
	if puzzle_scene == null or _puzzle_slot == null:
		return
	var puzzle := puzzle_scene.instantiate() as Puzzle
	if puzzle == null:
		push_error("A puzzle scene's root script must extend Puzzle.")
		return
	_puzzle_slot.add_child(puzzle)
	puzzle.solved.connect(func(): puzzle_solved.emit(building_id))


func get_spawn_position() -> Vector2:
	return _spawn_point.global_position


## A random point inside enemy_spawn_area, preferring spots away from the player.
func get_enemy_spawn_position(player_pos: Vector2, min_distance := 90.0) -> Vector2:
	var best := to_global(enemy_spawn_area.get_center())
	var best_dist := -1.0
	for i in 12:
		var local := Vector2(
			randf_range(enemy_spawn_area.position.x, enemy_spawn_area.end.x),
			randf_range(enemy_spawn_area.position.y, enemy_spawn_area.end.y))
		var pos := to_global(local)
		var d := pos.distance_to(player_pos)
		if d >= min_distance:
			return pos
		if d > best_dist:
			best = pos
			best_dist = d
	return best


func _physics_process(_delta: float) -> void:
	var near := false
	for body in _exit_door.get_overlapping_bodies():
		if body.is_in_group("player"):
			near = true
			break
	if near != _player_near:
		_player_near = near
		_prompt.visible = near


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		BuildingManager.exit_building()
