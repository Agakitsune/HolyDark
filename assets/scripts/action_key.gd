extends Control

@onready var key_container: VBoxContainer = $KeyContainer

var key_list = {}

func _ready() -> void:
	pass

func add_key(key_path: String, key_name: String) -> void:
	var key = TextureRect.new()
	
	key.texture = load(key_path)
	key_container.add_child(key)
	key_list[key_name] = key

func del_key(key_name: String) -> void:
	if key_name in key_list:
		key_list[key_name].queue_free()
		key_list.erase(key_name)

func hide_keys() -> void:
	key_container.visible = false

func show_keys() -> void:
	key_container.visible = true
