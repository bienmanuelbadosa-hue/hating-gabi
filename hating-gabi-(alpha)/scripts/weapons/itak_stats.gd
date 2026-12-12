extends Resource

class_name ItakStats

@export_group("Basic Stats")

@export var damage: float = 20.0
@export var attack_cooldown: float = 1.0
@export var attack_range: float = 55.0 # px (pixels)

@export_group("Internal Attack Properties")

@export var slash_angle: float = 100.0 # degrees
@export var knockback: float = 100.0
@export var attack_duration: float = 0.25 # seconds

@export_group("Weapon Progression")

@export var max_level: int = 8
