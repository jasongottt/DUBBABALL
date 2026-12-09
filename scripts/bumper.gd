extends RigidBody2D
## Flipper. Frozen in kinematic mode, so the physics engine works out its
## swing velocity from the rotation we set and passes that on to the ball.

@export var flip_speed: float = 1400.0   # degrees per second going up
@export var return_speed: float = 900.0  # degrees per second falling back down
@export var max_rotation_angle: float = 45.0 # Max angle for the flipper
@export var right: bool = true

func _physics_process(delta: float) -> void:
	var pressed := Input.is_action_pressed("right" if right else "left")
	var target_rotation := deg_to_rad(max_rotation_angle) if pressed else 0.0
	# Constant angular speed (instead of easing) so every flip hits the ball the same way.
	var speed := deg_to_rad(flip_speed if pressed else return_speed)
	rotation = move_toward(rotation, target_rotation, speed * delta)
