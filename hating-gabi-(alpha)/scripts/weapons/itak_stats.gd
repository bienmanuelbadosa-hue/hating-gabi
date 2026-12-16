extends Resource

class_name ItakStats

@export_group("Basic Statistics")

@export var damage: float = 20.0
@export var attack_cooldown: float = 1.0
@export var size: float = 100.0

@export_group("Attack Properties")

@export var knockback: float = 100.0
@export var attack_duration: float = 0.25

@export_group("Weapon Progression")

@export var max_level: int = 8
