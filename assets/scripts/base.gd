extends Node2D

@onready var cursor: Sprite2D = %Cursor
@onready var tile_map_layer: TileMapLayer = %TileMapLayer
@onready var character_body_2d: CharacterBody2D = %CharacterBody2D
@onready var repair_interface: Control = $CanvasLayer3/RepairInterface
@onready var action_key: Control = $CanvasLayer4/ActionKey

var item_list = {
	"Coal" : {
		"sprite_path": "res://assets/textures/Invicon_Charcoal.png",
		"quantity": 12,
	}
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var mouse := get_global_mouse_position()
	var dist := character_body_2d.global_position.distance_squared_to(mouse)
	
	if dist > 144.0:
		cursor.hide()
		return
	
	var coord := Vector2i(mouse) / 8
	
	if tile_map_layer.get_cell_tile_data(coord):
		cursor.show()
		cursor.global_position = Vector2(coord * 8) + Vector2(4.0, 4.0)
	else:
		cursor.hide()
