extends CharacterBody2D

const MaxFall := 160.0;
const Gravity := 900.0;
const HalfGravThreshold := 40.0;

const FastMaxFall := 240.0;
const FastMaxAccel := 300.0;

const MaxRun := 90.0;
const RunAccel := 1000.0;
const RunReduce := 400.0;
const AirMult := .65;

const JumpGraceTime := 0.1;
const JumpSpeed := -105;
const JumpHBoost := 40;
const VarJumpTime := .2;

const LightGradientDuck := 0.15
const LightGradient := 0.25

@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var point_light_2d: PointLight2D = $PointLight2D

var jump_speed := 0.0

var jump_grace_time := 0.0
var jump_timer := 0.0

var ducking := false
var jump_fast := false

var max_fall := MaxFall

var light_gradient := LightGradient

signal mined(coord: Vector2i)

func _input(event: InputEvent) -> void:
	if event.is_action("mine"):
		var mouse := get_global_mouse_position()
		var dist := global_position.distance_to(mouse)
	
		if dist > 30.0:
			return
		var coord := Vector2i(floor(mouse / 8))
		
		mined.emit(coord)
		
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


func _sprite_update(input: Vector2, delta: float) -> void:
	sprite_2d.scale.x = move_toward(sprite_2d.scale.x, 1, 1.75 * delta)
	sprite_2d.scale.y = move_toward(sprite_2d.scale.y, 1, 1.75 * delta)
	
	if sprite_2d.flip_h:
		sprite_2d.flip_h = velocity.x <= 0
	else:
		sprite_2d.flip_h = velocity.x < 0
	
	if ducking:
		sprite_2d.play("duck")
	elif is_on_floor():
		jump_fast = true
		if absf(velocity.x) <= RunAccel / 40.0 and input.x == 0:
			sprite_2d.play("idle")
		elif absf(velocity.x) < MaxRun * 0.5:
			sprite_2d.play("run_slow")
		else:
			sprite_2d.play("run_fast")
	elif velocity.y < -10:
		if jump_fast or absf(velocity.x) > MaxRun:
			jump_fast = true
			sprite_2d.play("jump_fast")
		else:
			sprite_2d.play("jump_slow")
	elif sprite_2d.animation.begins_with("jump") or sprite_2d.animation.begins_with("run"):
		if jump_fast:
			sprite_2d.play("peak_fast")
		else:
			sprite_2d.play("peak_slow")
	else:
		if jump_fast or velocity.y >= MaxFall:
			pass
		else:
			sprite_2d.play("fall")


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("left", "right", "up", "down")
	
	_sprite_update(input, delta)
	
	var tex := (point_light_2d.texture as GradientTexture2D)
	tex.gradient.set_offset(1, light_gradient + sin(Time.get_ticks_msec() * delta * 0.1) * 0.01)
	
	if jump_timer > 0:
		jump_timer -= delta
	
	if is_on_floor():
		jump_grace_time = JumpGraceTime
	elif jump_grace_time > 0.0:
		jump_grace_time -= delta
	
	if ducking:
		if input.y != 1.0 and velocity.y >= 0.0:
			ducking = false
			sprite_2d.scale = Vector2(0.8, 1.2)
	elif is_on_floor() and input.y == 1.0 and velocity.y >= 0.0:
		ducking = true
		sprite_2d.scale = Vector2(1.4, 0.6)
	
	if ducking:
		point_light_2d.position.y = -3
		light_gradient = move_toward(light_gradient, LightGradientDuck,  1.75 * delta)
	else:
		point_light_2d.position.y = -6
		light_gradient = move_toward(light_gradient, LightGradient,  1.75 * delta)
	
	# Run
	if false:
		pass
	else:
		var mult := 1.0 if is_on_floor() else AirMult
		var max := MaxRun
		
		if abs(velocity.x) > max and sign(velocity.x) == input.x:
			velocity.x = move_toward(velocity.x, max * input.x, RunReduce * mult * delta)
		else:
			velocity.x = move_toward(velocity.x, max * input.x, RunAccel * mult * delta)
	
	# Vertical
	var mf := MaxFall
	var fmf := FastMaxFall
	
	#var maxFall := MaxFall
	
	if input.y == 1.0 and velocity.y >= mf:
		max_fall = move_toward(max_fall, fmf, FastMaxAccel * delta)
		
		var half := mf + (fmf - mf) * 0.5
		if velocity.y >= half:
			var sprite_lerp := minf(1.0, (velocity.y - half) / (fmf - half))
			sprite_2d.scale.x = lerp(1.0, 0.5, sprite_lerp)
			sprite_2d.scale.y = lerp(1.0, 1.5, sprite_lerp)
	
	else:
		max_fall = move_toward(max_fall, mf, FastMaxAccel * delta)
	
	if not is_on_floor():
		var max := max_fall
		var check: bool = abs(velocity.y) < HalfGravThreshold and Input.is_action_pressed("jump")
		var mult := 0.5 if check else 1.0
		
		velocity.y = move_toward(velocity.y, max, Gravity * mult * delta)
	
	# Variable jumping
	if jump_timer > 0:
		if Input.is_action_pressed("jump"):
			velocity.y = min(velocity.y, jump_speed)
		else:
			jump_timer = 0
	
	# Jumping
	if Input.is_action_pressed("jump"):
		if jump_grace_time:
			jump(input)

	move_and_slide()


func jump(input: Vector2):
	jump_grace_time = 0
	jump_timer = VarJumpTime
	
	velocity.x += input.x
	velocity.y = JumpSpeed
	velocity += get_platform_velocity()
	
	jump_speed = velocity.y
	
	sprite_2d.scale = Vector2(0.6, 1.4)


func _on_sprite_2d_animation_finished() -> void:
	match sprite_2d.animation:
		"run_slow":
			sprite_2d.play("run_fast")
		"peak_slow":
			sprite_2d.play("fall")
