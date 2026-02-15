extends CharacterBody2D

const SPEED = 65.0
const JUMP_VELOCITY = -200.0

@onready var sprite_2d: AnimatedSprite2D = $Sprite2D

func _input(event: InputEvent) -> void:
	if event.is_action("mine"):
		var mouse := get_global_mouse_position()
		var dist := global_position.distance_squared_to(mouse)
		if dist > 144.0:
			return
		var coord := Vector2i(mouse) / 8
		
		#if (tile_map_layer_2.get_cell_tile_data(coord)):
			#tile_map_layer_2.set_cell(coord)
			##tile_map_layer_2.set_cells_terrain_connect([coord], 0, 0);
			#tile_map_layer.set_cell(coord)
			#tile_map_layer.set_cells_terrain_connect([coord], 0, -1);
		
		return
	
	#if event.is_action("throw"):
		#if event.is_pressed():
			#var mouse := get_global_mouse_position()
			#var dir := global_position.direction_to(mouse).normalized()
			#
			#var ball : RigidBody2D = light_ball_scene.instantiate()
			#
			#ball.apply_impulse(dir * 250.0)
			#ball.apply_torque_impulse(250.0)
			#ball.position = global_position + dir * 10.0
			#
			#get_parent().add_child(ball)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		if velocity.y < 200.0:
			velocity += get_gravity() * delta * 0.75
		else:
			velocity.y = 200.0

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		if sprite_2d.animation.ends_with("slow") or (sprite_2d.animation == "idle"):
			sprite_2d.play("jump_slow")
		else:
			sprite_2d.play("jump_fast")
		move_and_slide()
		return
	
	if (not is_on_floor()) and velocity.y > -10:
		if not sprite_2d.animation.begins_with("peak"):
			if sprite_2d.animation.ends_with("slow"):
				sprite_2d.play("peak_slow")
			else:
				sprite_2d.play("peak_fast")

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	
	if direction:
		sprite_2d.flip_h = direction < 0
		velocity.x = direction * SPEED
		if is_on_floor() and not sprite_2d.animation.begins_with("run"):
			sprite_2d.play("run_slow")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if is_on_floor() and sprite_2d.animation != "idle":
			sprite_2d.play("idle")

	move_and_slide()


func _on_sprite_2d_animation_finished() -> void:
	match sprite_2d.animation:
		"run_slow":
			sprite_2d.play("run_fast")
		"peak_slow":
			sprite_2d.play("fall")
