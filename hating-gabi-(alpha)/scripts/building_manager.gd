extends Node
## Autoload "BuildingManager". Hides and freezes the world (does not free it),
## puts the player in an interior far away, and brings them back on exit.

signal entered_building(building_id: String)
signal exited_building(building_id: String)
signal puzzle_completed(building_id: String)   # hook rewards here later

const INTERIOR_OFFSET := Vector2(100000, 100000)
const FADE_TIME := 0.25

var completed_buildings := {}   # building_id -> true

var _busy := false
var _interior: Interior
var _holder: Node2D
var _building_id := ""
var _return_position := Vector2.ZERO
var _fade_rect: ColorRect


func _ready() -> void:
	_ensure_interact_action()
	_build_fade_layer()


## Called from Main._ready() so each new run starts clean.
func reset_run() -> void:
	completed_buildings.clear()
	_busy = false
	_interior = null
	_holder = null
	_fade_rect.modulate.a = 0.0


func is_inside_interior() -> bool:
	return is_instance_valid(_interior)

func get_current_interior() -> Interior:
	return _interior if is_instance_valid(_interior) else null

func is_completed(building_id: String) -> bool:
	return completed_buildings.has(building_id)


func enter_building(building: Building) -> void:
	if _busy or is_inside_interior():
		return

	var interior_scene := building.resolve_interior()
	if interior_scene == null:
		push_warning("Building '%s' has no interior (interior_options is empty)." % building.name)
		return

	var world := get_tree().get_first_node_in_group("world") as Node2D
	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if world == null or player == null:
		push_error("Needs a Node2D in group 'world' and the player in group 'player'.")
		return

	var puzzle_scene: PackedScene = null
	if not is_completed(building.building_id):
		puzzle_scene = building.resolve_puzzle()

	_busy = true
	_building_id = building.building_id
	_return_position = building.get_exit_position()
	_freeze_player(player, true)
	await _fade_to(1.0)

	world.visible = false
	world.process_mode = Node.PROCESS_MODE_DISABLED

	_holder = Node2D.new()
	_holder.name = "InteriorHolder"
	get_tree().current_scene.add_child(_holder)
	_holder.global_position = INTERIOR_OFFSET

	_interior = interior_scene.instantiate() as Interior
	if _interior == null:
		push_error("The interior scene's root must use interior.gd.")
	else:
		_holder.add_child(_interior)
		_interior.setup(_building_id, puzzle_scene)
		_interior.puzzle_solved.connect(_on_puzzle_solved)
		player.global_position = _interior.get_spawn_position()

	_reset_camera()
	await _fade_to(0.0)
	_freeze_player(player, false)
	_busy = false
	entered_building.emit(_building_id)


func exit_building() -> void:
	if _busy or not is_inside_interior():
		return

	var world := get_tree().get_first_node_in_group("world") as Node2D
	var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
	if world == null or player == null:
		return

	_busy = true
	_freeze_player(player, true)
	await _fade_to(1.0)

	_holder.queue_free()
	_holder = null
	_interior = null

	world.visible = true
	world.process_mode = Node.PROCESS_MODE_INHERIT
	player.global_position = _return_position

	_reset_camera()
	await _fade_to(0.0)
	_freeze_player(player, false)
	_busy = false
	exited_building.emit(_building_id)


func _on_puzzle_solved(building_id: String) -> void:
	completed_buildings[building_id] = true
	puzzle_completed.emit(building_id)


func _freeze_player(player: CharacterBody2D, frozen: bool) -> void:
	player.velocity = Vector2.ZERO
	player.set_physics_process(not frozen)


func _reset_camera() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam:
		cam.reset_smoothing()


func _fade_to(alpha: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade_rect, "modulate:a", alpha, FADE_TIME)
	await tw.finished


func _build_fade_layer() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color.BLACK
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.modulate.a = 0.0
	layer.add_child(_fade_rect)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ensure_interact_action() -> void:
	if InputMap.has_action("interact"):
		return
	InputMap.add_action("interact")
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_E
	InputMap.action_add_event("interact", ev)
