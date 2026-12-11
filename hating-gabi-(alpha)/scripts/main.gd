extends Node2D

@onready var player = $Player
@onready var hud = $HUD

func _ready() -> void:
	player.health_changed.connect(hud.update_hearts)
	player.died.connect(_on_player_died)
	# Draw the initial hearts (player's _ready ran before we connected)
	hud.update_hearts(player.health, player.max_health)

func _on_player_died() -> void:
	hud.show_game_over()
	get_tree().paused = true
