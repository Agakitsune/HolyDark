extends Node2D

@onready var front: TileMapLayer = $Front
@onready var overlay: TileMapLayer = $Overlay
@onready var character: CharacterBody2D = $Character
@onready var cursor: Sprite2D = $Sprite2D
@onready var ui: Control = %UI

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
		
		match typ:
			0:
				character.redstone += 1
				ui.pick_redstone(character.redstone)
			1:
				character.gold += 1
				ui.pick_gold(character.gold)
			2:
				character.emerald += 1
				ui.pick_emerald(character.emerald)
			3:
				character.obsidian += 1
				ui.pick_obsidian(character.obsidian)


func _on_character_updated() -> void:
	ui.pick_redstone(character.redstone)
	ui.pick_gold(character.gold)
	ui.pick_emerald(character.emerald)
	ui.pick_obsidian(character.obsidian)


func _on_area_2d_body_entered(body: Node2D) -> void:
	get_tree().quit()
