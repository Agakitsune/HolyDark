@tool
extends Node2D
class_name VShaftStop

const TOP := preload("res://assets/textures/vertical_shaft_stop_top.png")
const BOT := preload("res://assets/textures/vertical_shaft_stop_bot.png")

const SHAFT := preload("res://assets/scenes/shaft.tscn")

@export var destination: VShaftStop
@export var top := false:
	set(v):
		top = v
		if Engine.is_editor_hint():
			if top:
				sprite_2d.texture = TOP
				sprite_2d.offset.y = -20
			else:
				sprite_2d.texture = BOT
				sprite_2d.offset.y = -16
@export var opening: Shaft.OpenAt = Shaft.OpenAt.Both

@onready var marker: Marker2D = $Marker2D
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var line_2d: Line2D = $Marker2D/Line2D
@onready var line_2d_2: Line2D = $Marker2D/Line2D2

var path: Path2D
var instance: Shaft


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	if top:
		sprite_2d.texture = TOP
		sprite_2d.offset.y = -20
	else:
		sprite_2d.texture = BOT
		sprite_2d.offset.y = -16
	
	if not destination:
		return
	
	if (not top) and (not destination.top):
		return
	
	if not top:
		marker.hide()
	
	path = Path2D.new()
	path.curve = Curve2D.new()
	
	path.curve.add_point(global_position)
	path.curve.add_point(destination.global_position)
	
	line_2d.add_point(Vector2.ZERO)
	line_2d_2.add_point(Vector2.ZERO)
	
	if not destination.is_node_ready():
		await destination.ready
	
	instance = SHAFT.instantiate()
	instance.path = path
	
	instance.open_at_begin = opening
	instance.open_at_end = destination.opening
	
	get_parent().add_child.call_deferred(path)
	get_parent().add_child.call_deferred(instance)
	
	if not top:
		destination.instance = instance


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	if not top:
		return
	
	if not instance:
		return
	
	var cable := (marker.global_position - instance.marker.global_position).length()
	
	line_2d.set_point_position(1, Vector2(0.0, cable))
	line_2d_2.set_point_position(1, Vector2(0.0, cable))
