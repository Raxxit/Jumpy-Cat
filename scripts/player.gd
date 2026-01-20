extends CharacterBody2D

# --- Configuration ---
@export_group("Movement Settings")
@export var walk_speed: float = 150.0
@export var gravity: float = 980.0

@export_group("Jump Settings")
@export var max_jump_force: float = 600.0
@export var min_jump_force: float = 100.0
@export var max_charge_time: float = 1.0 
@export var bounce_factor: float = 0.5 
@export var min_bounce_velocity: float = 200.0 

# --- Nodes ---
@onready var sprite = $AnimatedSprite2D 

# --- State Variables ---
var current_charge_time: float = 0.0
var is_charging: bool = false
var is_stunned: bool = false
var facing_direction: int = 1
var was_on_wall: bool = false  

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_on_floor():
		if is_stunned:
			is_stunned = false
			
		handle_grounded_input(delta)

	
	var velocity_before_move = velocity
	
	move_and_slide()
	

	if not is_on_floor() and get_slide_collision_count() > 0:
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var normal = collision.get_normal()
			
			if abs(normal.x) > 0.1:
				velocity = velocity_before_move.bounce(normal) * bounce_factor
				
				is_stunned = true
				facing_direction = -sign(normal.x)
				
				break 
				

	update_animations()

func handle_grounded_input(delta: float) -> void:
	if is_stunned: 
		velocity.x = 0
		return
	
	if Input.is_action_pressed("ui_accept"): 
		is_charging = true
		velocity.x = 0 
		current_charge_time = min(current_charge_time + delta, max_charge_time)
		
	elif Input.is_action_just_released("ui_accept"):
		if is_charging:
			execute_jump()
			reset_charge()
	
	elif not is_charging:
		var direction = Input.get_axis("ui_left", "ui_right")
		
		if direction != 0:
			facing_direction = sign(direction)
			velocity.x = direction * walk_speed
		else:
			velocity.x = move_toward(velocity.x, 0, walk_speed)

func execute_jump() -> void:
	var charge_percent = current_charge_time / max_charge_time
	var total_jump_force = lerp(min_jump_force, max_jump_force, charge_percent)
	
	var jump_vector = Vector2.ZERO
	jump_vector.y = -total_jump_force
	jump_vector.x = (total_jump_force * 0.5) * facing_direction
	
	velocity = jump_vector

func reset_charge() -> void:
	is_charging = false
	current_charge_time = 0.0

func update_animations():
	if facing_direction < 0:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	
	
	if is_stunned:
		if sprite.animation != "jump":
			sprite.play("jump")
			sprite.stop()
			
		sprite.frame = 4
		sprite.scale = Vector2(1, 1)
	
	elif is_charging:
		if sprite.animation != "jump":
			sprite.play("jump")
			sprite.stop() 
		
		sprite.frame = 2   
		
		var charge_percent = current_charge_time / max_charge_time
		var squash_amount = 1.0 - (charge_percent * 0.15) 
		sprite.scale = Vector2(1.0 / squash_amount, squash_amount)
		
	elif not is_on_floor():
		if sprite.animation != "jump":
			sprite.play("jump")
			sprite.stop() 
		
		sprite.frame = 3   
		sprite.scale = Vector2(1, 1)
	
	elif velocity.x != 0:
		if sprite.animation != "walk":
			sprite.play("walk")
		sprite.scale = Vector2(1, 1)
	
	else:
		if sprite.animation != "idle":
			sprite.play("idle")
		sprite.scale = Vector2(1, 1)
