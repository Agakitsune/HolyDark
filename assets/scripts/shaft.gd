extends AnimatableBody2D
class_name  Shaft

enum OpenAt {
	Left,
	Right,
	Both
}

@onready var l_door: CollisionShape2D = %LDoor
@onready var r_door: CollisionShape2D = %RDoor
@onready var marker: Marker2D = $Marker2D

@export var path: Path2D

@export var open_at_begin: OpenAt = OpenAt.Left
@export var open_at_end: OpenAt = OpenAt.Right

var _door_speed := 0.0
var _elevator_speed := 0.0
var _open := true
var _open_doors: Array[Node2D]

var _start := false
var _reverse := true

var _shaft_exited := true

var _max := 0.0

var _follow: PathFollow2D

func _ready() -> void:
	_follow = PathFollow2D.new()
	
	if path:
		path.add_child(_follow)
	
	_follow.progress_ratio = 1.0
	_max = _follow.progress
	_follow.progress_ratio = 0.0
	
	print(global_position)
	print(_follow.global_position)
	
	#global_position = _follow.global_position
	
	match open_at_begin:
		OpenAt.Left:
			open_left()
		OpenAt.Right:
			open_right()
		OpenAt.Both:
			open_left()
			open_right()


func _process(delta: float) -> void:
	if not _start:
		_animate(delta)
	else:
		_move(delta)


func _animate(delta: float):
	_door_speed = move_toward(_door_speed, 20.0, delta * 4)
	var dest := -28 if _open else -12
	
	var _all := true
	
	for _n in _open_doors:
		if _open:
			_n.position.y = max(dest, _n.position.y - _door_speed)
		else:
			_n.position.y = min(dest, _n.position.y + _door_speed)
	
		_all = _all and (_n.position.y == dest)
	
	if _all:
		_start = true
		_elevator_speed = 0.0


func _move(delta: float):
	_elevator_speed = move_toward(_elevator_speed, 20.0, delta * 5)
	
	if _reverse:
		if _follow.progress > 0.0:
			_follow.progress = max(0.0, _follow.progress - _elevator_speed)
			if _follow.progress == 0.0:
				match open_at_begin:
					OpenAt.Left:
						open_left()
					OpenAt.Right:
						open_right()
					OpenAt.Both:
						open_both()
	else:
		if _follow.progress < _max:
			_follow.progress = min(_max, _follow.progress + _elevator_speed)
			if _follow.progress == _max:
				match open_at_end:
					OpenAt.Left:
						open_left()
					OpenAt.Right:
						open_right()
					OpenAt.Both:
						open_both()
	
	global_position = _follow.global_position


func open_left():
	_open_doors = [l_door]
	_open = true
	_start = false
	_door_speed = 0.0
	#_t = 0.0


func open_right():
	_open_doors = [r_door]
	_open = true
	_start = false
	_door_speed = 0.0
	#_t = 0.0


func open_both():
	_open_doors = [l_door, r_door]
	_open = true
	_start = false


#func ease_out_bounce(x: float) -> float:
	#const n1 := 7.5625
	#const d1 := 2.75
	#
	#if x < (1 / d1):
		#return n1 * x * x
	#elif x < (2 / d1):
		#x -= 1.5 / d1
		#return n1 * x * x + 0.75
	#elif x < (2.5 / d1):
		#x -= 2.25 / d1
		#return n1 * x * x + 0.9375
	#x -= 2.625 / d1
	#return n1 * x * x + 0.984375
#
#
#func ease_in_expo(x: float) -> float:
	#return 0 if x == 0.0 else pow(2, 10 * x - 10)
#
#
#func ease_quint(x: float) -> float:
	#return 16 * pow(x, 5) if x < 0.5 else 1 - pow(-2 * x + 2, 5) / 2.0


func _close_all():
	_open_doors = [l_door, r_door]
	_open = false
	_start = false
	_door_speed = 0.0


func _on_area_2d_body_entered(body: Node2D) -> void:
	if _shaft_exited:
		_shaft_exited = false
	else:
		return
	_reverse = !_reverse
	_close_all()


func _on_area_2d_2_body_exited(body: Node2D) -> void:
	_shaft_exited = true
	pass # Replace with function body.
