extends CanvasLayer

## Emitted every time the hour changes (e.g., 22, "10 PM").
signal hour_changed(hour_24: int, formatted_time: String)

## Emitted once all hours have finished (e.g., after 35 minutes).
signal shift_finished

@export_group("Clock Settings")
## Duration of each in-game hour in real-world seconds (300.0 = 5 minutes).
@export var seconds_per_hour: float = 300.0

## Starting hour in 24-hour format (22 = 10 PM).
@export var start_hour: int = 22

## Total number of hour blocks before the shift ends.
## 7 blocks (10 PM, 11 PM, 12 AM, 1 AM, 2 AM, 3 AM, 4 AM) * 5 min = 30 min.
@export var total_hours: int = 6

## If true, appends ":00" (e.g., "10:00 PM" instead of "10 PM").
@export var show_minutes_suffix: bool = false

@export_group("Optional Visuals")
## Optional: assign a Sprite2D or Node2D to rotate 30 degrees per hour.
@export var hour_hand: Node2D

@onready var time_label: Label = $MarginContainer/TimeLabel

var elapsed_seconds: float = 0.0
var _current_step: int = -1
var _is_running: bool = true


func _ready() -> void:
	_update_clock_step(0)


func _process(delta: float) -> void:
	if not _is_running or seconds_per_hour <= 0.0:
		return

	elapsed_seconds += delta
	var step := int(elapsed_seconds / seconds_per_hour)

	if step >= total_hours:
		_is_running = false
		shift_finished.emit()
		return

	if step != _current_step:
		_update_clock_step(step)


func _update_clock_step(step: int) -> void:
	_current_step = step
	var hour_24 := posmod(start_hour + step, 24)
	var formatted := _format_hour_12(hour_24)

	if time_label:
		time_label.text = formatted

	if hour_hand:
		# 360 degrees / 12 hours = 30 degrees per hour
		hour_hand.rotation_degrees = (hour_24 % 12) * 30.0

	hour_changed.emit(hour_24, formatted)


func _format_hour_12(hour_24: int) -> String:
	var period := "AM" if hour_24 < 12 else "PM"
	var hour_12 := hour_24 % 12
	if hour_12 == 0:
		hour_12 = 12

	if show_minutes_suffix:
		return "%d:00 %s" % [hour_12, period]
	return "%d %s" % [hour_12, period]


## Optional helper if your game needs to pause, resume, or reset the clock.
func set_paused(paused: bool) -> void:
	_is_running = not paused


func reset_clock() -> void:
	elapsed_seconds = 0.0
	_current_step = -1
	_is_running = true
	_update_clock_step(0)
