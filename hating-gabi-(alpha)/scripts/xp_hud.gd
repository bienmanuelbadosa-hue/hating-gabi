extends CanvasLayer

@onready var level_label: Label = $MarginContainer/VBoxContainer/LevelLabel
@onready var xp_bar: ProgressBar = $MarginContainer/VBoxContainer/XPBar

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	player.xp_changed.connect(_on_xp_changed)
	player.leveled_up.connect(_on_leveled_up)
	_on_leveled_up(player.level)
	_on_xp_changed(player.xp, player.xp_to_next)

func _on_xp_changed(xp: int, xp_to_next: int) -> void:
	xp_bar.max_value = xp_to_next
	xp_bar.value = xp

func _on_leveled_up(new_level: int) -> void:
	level_label.text = "Lv. %d" % new_level
