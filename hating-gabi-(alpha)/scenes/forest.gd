
extends Sprite2D

func _ready():
	centered = true
	region_enabled = true

	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

	region_rect = Rect2(
		-50000,
		-50000,
		100000,
		100000
	)
