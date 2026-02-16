extends Control

@onready var redstone: TextureRect = %Redstone
@onready var gold: TextureRect = %Gold
@onready var emerald: TextureRect = %Emerald
@onready var obsidian: TextureRect = %Obsidian

#@onready var heart: TextureRect = $MarginContainer/VBoxContainer2/HBoxContainer/Heart
#@onready var heart_2: TextureRect = $MarginContainer/VBoxContainer2/HBoxContainer/Heart2
#@onready var heart_3: TextureRect = $MarginContainer/VBoxContainer2/HBoxContainer/Heart3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func pick_redstone(x: int):
	if x and not redstone.visible:
		redstone.visible = true
	redstone.get_child(0).set_value(x)


func pick_gold(x: int):
	if x and not gold.visible:
		gold.visible = true
	gold.get_child(0).set_value(x)


func pick_emerald(x: int):
	if x and not emerald.visible:
		emerald.visible = true
	emerald.get_child(0).set_value(x)


func pick_obsidian(x: int):
	if x and not obsidian.visible:
		obsidian.visible = true
	obsidian.get_child(0).set_value(x)
