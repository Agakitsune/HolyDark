extends Control

const FONT := preload("res://assets/textures/font.png")

const POSITIONS := [
	0,
	5,
	10,
	16,
	21,
	26,
	31,
	36,
	41,
	46
]

var _cross := TextureRect.new()
var _first_digit := TextureRect.new()
var _second_digit := TextureRect.new()
var _third_digit := TextureRect.new()

var _cross_atlas := AtlasTexture.new()
var _first_atlas := AtlasTexture.new()
var _second_atlas := AtlasTexture.new()
var _third_atlas := AtlasTexture.new()

var _value := 0

func _ready() -> void:
	_cross_atlas.atlas = FONT
	_first_atlas.atlas = FONT
	_second_atlas.atlas = FONT
	_third_atlas.atlas = FONT
	
	_cross_atlas.region.size = Vector2(5, 5)
	_first_atlas.region.size = Vector2(5, 7)
	_second_atlas.region.size = Vector2(5, 7)
	_third_atlas.region.size = Vector2(5, 7)
	
	_cross_atlas.region.position = Vector2(0, 7)
	_first_atlas.region.position = Vector2(0, 0)
	_second_atlas.region.position = Vector2(0, 0)
	_third_atlas.region.position = Vector2(0, 0)
	
	_cross.texture = _cross_atlas
	_first_digit.texture = _first_atlas
	_second_digit.texture = _second_atlas
	_third_digit.texture = _third_atlas
	
	_cross.position.y = 2
	_first_digit.position.x = 4
	_second_digit.position.x = 8
	_third_digit.position.x = 12
	
	add_child(_cross)
	add_child(_first_digit)
	add_child(_second_digit)
	add_child(_third_digit)
	
	_second_digit.hide()
	_third_digit.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func set_value(x: int):
	_value = x
	
	if _value >= 100:
		_second_digit.show()
		_third_digit.show()
		var k := _value / 100
		_first_atlas.region.position.x = POSITIONS[k]
		_value -= k * 100
		
		if _value >= 10:
			k  = _value / 10
			_second_atlas.region.position.x = POSITIONS[k]
			_value -= k * 10
		else:
			_second_atlas.region.position.x = 0
		_third_atlas.region.position.x = POSITIONS[_value]
	elif _value >= 10:
		_second_digit.show()
		var k := _value / 10
		_first_atlas.region.position.x = POSITIONS[k]
		_value -= k * 10
		_second_atlas.region.position.x = POSITIONS[_value]
	else:
		_first_atlas.region.position.x = POSITIONS[_value]
	
	_value = x
