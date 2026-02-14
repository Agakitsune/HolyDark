@tool
extends Node2D

var ball = preload("res://assets/scenes/light_ball.tscn")

@onready var path_follow_2d: PathFollow2D = $Path2D/PathFollow2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_pressed():
			if event.keycode == Key.KEY_SPACE:
				var bn: RigidBody2D = ball.instantiate()
				
				var vel := (get_viewport().get_mouse_position()).normalized() * 200.0
				
				bn.apply_impulse(vel, Vector2.ZERO)
				bn.apply_torque_impulse(0.4)
				
				add_child(bn)
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	path_follow_2d.progress_ratio += delta / 40.0
	if path_follow_2d.progress_ratio >= 1.0:
		path_follow_2d.progress_ratio -= 1.0
