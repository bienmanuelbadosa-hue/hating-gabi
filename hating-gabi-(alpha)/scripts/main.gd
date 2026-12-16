extends Node2D

const DUWENDE_SCENE: PackedScene = preload("res://scenes/enemies/duwende.tscn")

@onready var player = $Player
@onready var hud = $HUD

func _ready() -> void:
	player.health_changed.connect(hud.update_hearts)
	player.died.connect(_on_player_died)
	# Draw the initial hearts (player's _ready ran before we connected)
	hud.update_hearts(player.health, player.max_health)

	# Wire Duwende into the global spawner for this scene
	EnemySpawner.duwende_scene = DUWENDE_SCENE
	EnemySpawner.spawning_enabled = true
	
	BuildingManager.reset_run()

func _on_player_died() -> void:
	EnemySpawner.spawning_enabled = false
	hud.show_game_over()
	get_tree().paused = true
