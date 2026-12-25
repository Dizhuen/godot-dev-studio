class_name Player2DTopDown
extends CharacterBody2D
## Starter 2D top-down controller with normalized 8-way movement and smooth acceleration.

@export var move_speed: float = 220.0
@export var acceleration: float = 1600.0
@export var friction: float = 1800.0

var facing_direction: Vector2 = Vector2.DOWN


func _physics_process(delta: float) -> void:
	var input_vec: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if input_vec.length_squared() > 0.001:
		facing_direction = input_vec.normalized()
		velocity = velocity.move_toward(facing_direction * move_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()
