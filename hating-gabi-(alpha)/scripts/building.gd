class_name Building
extends Node2D
## Required children: Door (Area2D), ExitPoint (Marker2D), Prompt (Label).
## Which interior/puzzle is used is decided ONLY in resolve_interior()/resolve_puzzle().

@export var building_id := ""
@export var interior_options: Array[PackedScene] = []
@export var puzzle_options: Array[PackedScene] = []

## 0 = derive from building_id. The future chunk generator sets this.
var layout_seed := 0

@onready var _door: Area2D = $Door
@onready var _exit_point: Marker2D = $ExitPoint
@onready var _prompt: Label = $Prompt

var _player_near := false


func _ready() -> void:
	_prompt.visible = false


func resolve_interior() -> PackedScene:
	return _pick(interior_options, "interior")


func resolve_puzzle() -> PackedScene:
	return _pick(puzzle_options, "puzzle")


func get_exit_position() -> Vector2:
	return _exit_point.global_position


func _effective_seed() -> int:
	return layout_seed if layout_seed != 0 else hash(building_id)


func _pick(options: Array[PackedScene], salt: String) -> PackedScene:
	if options.is_empty():
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([_effective_seed(), salt])
	return options[rng.randi_range(0, options.size() - 1)]


func _physics_process(_delta: float) -> void:
	var near := false
	for body in _door.get_overlapping_bodies():
		if body.is_in_group("player"):
			near = true
			break
	if near != _player_near:
		_player_near = near
		_prompt.visible = near


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		BuildingManager.enter_building(self)
