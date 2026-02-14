extends Node
class_name RessourceManager

const ressource_item = preload("res://assets/scenes/ressource_item.tscn")

@onready var item_container: VBoxContainer = $ItemContainer

var ressources = {
	"coal" : {
		"sprite_path": "res://assets/textures/Invicon_Charcoal.png",
		"maximum": 10,
		"item": null,
		"quantity": 0
	},
	"gold" : {
		"sprite_path": "res://assets/textures/Invicon_Charcoal.png",
		"maximum": 10,
		"item": null,
		"quantity": 1
	},
	"diamond" : {
		"sprite_path": "res://assets/textures/Invicon_Charcoal.png",
		"maximum": 10,
		"item": null,
		"quantity": 0
	}
}

func _ready() -> void:
	set_ressource_panel()

func set_ressource_panel() -> void:
	for key in ressources:
		var item = ressource_item.instantiate()
		var ressource = ressources[key]

		item_container.add_child(item)
		ressource.item = item
		item.setup(load(ressource.sprite_path), ressource.quantity)

func add_ressources(key : String) -> bool:
	if ressources[key].quantity < ressources[key].maximum:
		ressources[key] += 1
		ressources[key].update_quantity(ressources[key].quantity, ressources[key].maximum)
		return true
	return false

func sub_ressources(key : String, quantity: int) -> bool:
	if ressources[key].quantity > quantity:
		ressources[key] -= quantity
		ressources[key].update_quantity(ressources[key].quantity, ressources[key].maximum)
		return true
	return false
