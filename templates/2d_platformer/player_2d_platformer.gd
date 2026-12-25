class_name Player2DPlatformer
extends CharacterBody2D
## Starter 2D platformer controller with coyote time, jump buffering, and variable jump height.

@export var move_speed: float = 260.0
@export var acceleration: float = 1800.0
@export var friction: float = 2000.0
@export var jump_velocity: float = -440.0
@export var gravity_scale: float = 1.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0


func _physics_process(delta: float) -> void:
	var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)) * gravity_scale
	if not is_on_floor():
		velocity.y += gravity * delta
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	else:
		_coyote_timer = coyote_time

	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0

	if Input.is_action_just_released(&"jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	var dir: float = Input.get_axis(&"move_left", &"move_right")
	if not is_zero_approx(dir):
		velocity.x = move_toward(velocity.x, dir * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	move_and_slide()
