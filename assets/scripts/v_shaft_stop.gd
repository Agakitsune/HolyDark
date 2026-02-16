@tool
extends Node2D
class_name VShaftStop

const TOP := preload("res://assets/textures/vertical_shaft_stop_top.png")
const BOT := preload("res://assets/textures/vertical_shaft_stop_bot.png")
const RESOURCES := preload("res://assets/textures/resources.png")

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

@export_enum("Redstone", "Gold", "Emerald", "Obsidian") var resource: int = 0
@export var amount: int = 0

@onready var marker: Marker2D = $Marker2D
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var line_2d: Line2D = $Marker2D/Line2D
@onready var line_2d_2: Line2D = $Marker2D/Line2D2
@onready var texture_rect: TextureRect = %TextureRect
@onready var control: Control = %Control

var path: Path2D
var instance: Shaft

var _repaired := false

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
	
	var atlas := AtlasTexture.new()
	atlas.atlas = RESOURCES
	
	atlas.region.size = Vector2(16, 16)
	atlas.region.position = Vector2(0, resource * 16)
	
	texture_rect.texture = atlas
	texture_rect.get_child(0).set_value(amount)


func _repair():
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
	
	_repaired = true
	destination._repaired = true
	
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


func _on_area_2d_body_entered(body: Node2D) -> void:
	if _repaired:
		return
	control.show()
	body.interact.connect(_spend)


func _on_area_2d_body_exited(body: Node2D) -> void:
	control.hide()
	body.interact.disconnect(_spend)


func _spend(body: Player):
	match resource:
		0:
			if body.redstone >= amount:
				body.redstone -= amount
				_repair()
				control.hide()
		1:
			if body.gold >= amount:
				body.gold -= amount
				_repair()
				control.hide()
		2:
			if body.emerald >= amount:
				body.emerald -= amount
				_repair()
				control.hide()
		3:
			if body.obsidian >= amount:
				body.obsidian -= amount
				_repair()
				control.hide()
	
	body.updated.emit()
