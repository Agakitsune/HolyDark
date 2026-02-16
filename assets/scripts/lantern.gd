extends Node2D

@onready var sprite_2d_2: Sprite2D = $Sprite2D2
@onready var point_light_2d: PointLight2D = $PointLight2D

var _light := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if point_light_2d.visible:
		_light = move_toward(_light, 0.8, delta * 10)
	
		var tex := (point_light_2d.texture as GradientTexture2D)
		tex.gradient.set_offset(1, _light + sin(Time.get_ticks_msec() * delta * 0.1) * 0.01)


func _on_area_2d_body_entered(body: Node2D) -> void:
	var tex := sprite_2d_2.texture as AtlasTexture
	tex.region.position.y = 8
	point_light_2d.visible = true
