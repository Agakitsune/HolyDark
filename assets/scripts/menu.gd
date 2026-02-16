extends Node2D

const SPEED = 100.0
const SCREEN_WIDTH = 160
const SCREEN_HEIGHT = 90
const MAP_WIDTH = 384

@onready var tile_map_layer: TileMapLayer = %TileMapLayer
@onready var music: AudioStreamPlayer = $Music
@onready var beep: AudioStreamPlayer = $Beep
@onready var tilemaps: Node2D = $SubViewportContainer/SubViewport/Tilemaps
@onready var viewport_camera_2d: Camera2D = $SubViewportContainer/SubViewport/ViewportCamera2D
@onready var tutorial_screens: AnimatedSprite2D = $UI/TutorialScreens
@onready var ui: Node2D = $UI
@onready var check_box: CheckBox = $UI/Control/CheckBox
@onready var volume_slider: HSlider = $UI/Control/VolumeSlider
@onready var hero: AnimatedSprite2D = $SubViewportContainer/SubViewport/Hero
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	tutorial_screens.play("default")
	volume_slider.value = Globals.volume
	check_box.button_pressed = (DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN)
	hero.play("default")

func _process(delta: float) -> void:
	if not music.playing:
		music.play()

	var i: int = 0
	for m in tilemaps.get_children():
		if i == 0:
			m.position.x -= SPEED * delta
		else:
			m.position.x = tilemaps.get_children()[i - 1].position.x + MAP_WIDTH
		i += 1
	
	if tile_map_layer.position.x <= -MAP_WIDTH:
		tile_map_layer.position.x = 0

# Buttons & UI
func _on_volume_slider_value_changed(value: float) -> void:
	Globals.volume = value
	var bus_index = AudioServer.get_bus_index("Master")

	if value <= 0:
		AudioServer.set_bus_volume_db(bus_index, -80)
	else:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))


func _on_check_box_toggled(toggled_on: bool) -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_controls_button_pressed() -> void:
	var tween = create_tween()
	tween.tween_property(viewport_camera_2d, "position:y", -SCREEN_HEIGHT, 1.0)
	
	var second_tween = create_tween()
	second_tween.tween_property(ui, "position:y", SCREEN_HEIGHT * 1.5, 1.0)


func _on_controls_back_button_pressed() -> void:
	var tween = create_tween()
	tween.tween_property(viewport_camera_2d, "position:y", 0, 1.0)
	
	var second_tween = create_tween()
	second_tween.tween_property(ui, "position:y", 0, 1.0)


func _on_settings_back_button_pressed() -> void:
	var tween = create_tween()
	tween.tween_property(viewport_camera_2d, "position:y", 0, 1.0)
	
	var second_tween = create_tween()
	second_tween.tween_property(ui, "position:y", 0, 1.0)


func _on_settings_button_pressed() -> void:
	var tween = create_tween()
	tween.tween_property(viewport_camera_2d, "position:y", SCREEN_HEIGHT, 1.0)
	
	var second_tween = create_tween()
	second_tween.tween_property(ui, "position:y", -SCREEN_HEIGHT * 1.5, 1.0)

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://assets/scenes/world.tscn")

func _on_controls_button_button_down() -> void:
	beep.play()


func _on_controls_back_button_button_down() -> void:
	beep.play()


func _on_settings_back_button_button_down() -> void:
	beep.play()


func _on_start_button_button_down() -> void:
	beep.play()


func _on_settings_button_button_down() -> void:
	beep.play()


func _on_exit_button_button_down() -> void:
	beep.play()


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "TITLE":
		animation_player.play("LIGHT")
