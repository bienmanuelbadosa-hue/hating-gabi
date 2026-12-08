extends CanvasLayer

@export var heart_full: Texture2D
@export var heart_empty: Texture2D

@onready var hearts: HBoxContainer = $Hearts
@onready var game_over: Label = $GameOver

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps working while paused

func update_hearts(current: int, maximum: int) -> void:
	while hearts.get_child_count() < maximum:
		var rect := TextureRect.new()
		rect.custom_minimum_size = Vector2(32, 32)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hearts.add_child(rect)

	for i in hearts.get_child_count():
		hearts.get_child(i).texture = heart_full if i < current else heart_empty

func show_game_over() -> void:
	game_over.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if game_over.visible and event.is_action_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
