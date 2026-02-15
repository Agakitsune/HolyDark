extends Control

const REPAIR_ITEM = preload("res://assets/scenes/repair_item.tscn")
@onready var item_container: HBoxContainer = $Panel/ItemContainer

func _ready() -> void:
	pass

func setup(item_list: Dictionary):
	for key in item_list:
		var item_card = REPAIR_ITEM.instantiate()
		var item = item_list[key]
		
		item_container.add_child(item_card)
		item_card.setup(load(item.sprite_path), item.quantity)

func _on_button_pressed() -> void:
	pass # Replace with substract items from inventory
