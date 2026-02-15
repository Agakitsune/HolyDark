extends Control

class_name ResourceItem

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $Label
 
func setup(texture: Texture2D, quantity: int) -> void:
	if quantity == 0:
		visible = false
	texture_rect.texture = texture
	label.text = str(quantity)

func update_quantity(quantity: int, maximum: int) -> void:
	visible = true
	label.text = str(quantity)
	if quantity >= maximum:
		label.set("theme_override_colors/font_color", Color.RED)
