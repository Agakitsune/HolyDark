@tool
extends Node2D
class_name HShaftStop

const SHAFT := preload("res://assets/scenes/shaft.tscn")
const RESOURCES := preload("res://assets/textures/resources.png")

@export var destination: HShaftStop
@export var flip := false:
	set(v):
		flip = v
		scale.x = -1.0 if v else 1.0
@export var opening: Shaft.OpenAt = Shaft.OpenAt.Both

@export_enum("Redstone", "Gold", "Emerald", "Obsidian") var resource: int = 0
@export var amount: int = 0

@onready var marker: Marker2D = $Marker2D
@onready var line_2d: Line2D = $Marker2D/Line2D
@onready var texture_rect: TextureRect = %TextureRect
@onready var control: Control = %Control

var path: Path2D
var instance: Shaft

var _repaired := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	if flip:
		line_2d.position.y = 4
	
	var atlas := AtlasTexture.new()
	atlas.atlas = RESOURCES
	
	atlas.region.size = Vector2(16, 16)
	atlas.region.position = Vector2(0, resource * 16)
	
	texture_rect.texture = atlas
	texture_rect.get_child(0).set_value(amount)


func _repair():
	if not destination:
		return
	
	path = Path2D.new()
	path.curve = Curve2D.new()
	
	path.curve.add_point(global_position + Vector2(32.0, 0.0))
	path.curve.add_point(destination.global_position - Vector2(32.0, 0.0))
	
	if not destination.is_node_ready():
		await destination.ready
	
	_repaired = true
	destination._repaired = true
	
	marker.look_at(destination.marker.global_position)
	destination.marker.look_at(marker.global_position)
	
	var cable := (destination.marker.global_position - marker.global_position).length()
	
	line_2d.add_point(Vector2(cable, 0.0))
	destination.line_2d.add_point(Vector2(cable, 0.0))
	#destination.line_2d.add_point(Vector2(0.0, 0.0))
	
	instance = SHAFT.instantiate()
	instance.path = path
	
	instance.open_at_begin = opening
	instance.open_at_end = destination.opening
	
	get_parent().add_child.call_deferred(path)
	get_parent().add_child.call_deferred(instance)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	#if not destination:
		#return
	#
	#destination.marker.look_at(instance.marker.global_position)
	#
	#var cable := (destination.marker.global_position - instance.marker.global_position).length()
	#
	#destination.line_2d.set_point_position(1, Vector2(cable, 0.0))
	#destination.line_2d.set_point_position(2, Vector2(cable, 0.0))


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
