extends Node2D

@onready var front: TileMapLayer = $Front
@onready var overlay: TileMapLayer = $Overlay
@onready var character: CharacterBody2D = $Character
@onready var cursor: Sprite2D = $Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var mouse := get_global_mouse_position()
	var dist := character.global_position.distance_to(mouse)
	
	if dist > 50.0:
		cursor.hide()
		return
	
	var coord := Vector2i(floor(mouse / 8))
	var tile := front.get_cell_tile_data(coord)
	
	if tile and tile.get_custom_data("dig"):
		cursor.show()
		cursor.global_position = Vector2(coord * 8) + Vector2(4.0, 4.0)
	else:
		cursor.hide()


func _on_character_mined(coord: Vector2i) -> void:
	var tile := front.get_cell_tile_data(coord)
	
	if tile and tile.get_custom_data("dig"):
		var typ := overlay.get_cell_tile_data(coord).get_custom_data("type") as int
		overlay.set_cell(coord)
		front.set_cells_terrain_connect([coord], 0, -1);
