extends Control
@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $TextureRect/Label

func _ready() -> void:
	pass

func setup(texture: Texture2D, quantity : int):
	texture_rect.texture = texture
	label.text = str(quantity)
