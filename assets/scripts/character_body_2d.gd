extends CharacterBody2D

const SPEED = 50.0
const JUMP_VELOCITY = -200.0

var light_ball_scene := preload("uid://br3jc58tdx5ou")

@onready var camera_2d: Camera2D = $Camera2D

@onready var tile_map_layer: TileMapLayer = $"../TileMapLayer"
@onready var tile_map_layer_2: TileMapLayer = $"../TileMapLayer2"

@onready var sprite_2d: Sprite2D = $Sprite2D

func _input(event: InputEvent) -> void:
	if event.is_action("mine"):
		var mouse := get_global_mouse_position()
		var dist := global_position.distance_squared_to(mouse)
		if dist > 144.0:
			return
		var coord := Vector2i(mouse) / 8
		
		if (tile_map_layer_2.get_cell_tile_data(coord)):
			tile_map_layer_2.set_cell(coord)
			#tile_map_layer_2.set_cells_terrain_connect([coord], 0, 0);
			tile_map_layer.set_cell(coord)
			tile_map_layer.set_cells_terrain_connect([coord], 0, -1);
		
		return
	
	if event.is_action("throw"):
		if event.is_pressed():
			var mouse := get_global_mouse_position()
			var dir := global_position.direction_to(mouse).normalized()
			
			var ball : RigidBody2D = light_ball_scene.instantiate()
			
			ball.apply_impulse(dir * 250.0)
			ball.apply_torque_impulse(250.0)
			ball.position = global_position + dir * 10.0
			
			get_parent().add_child(ball)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	
	if direction:
		sprite_2d.flip_h = direction < 0
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
