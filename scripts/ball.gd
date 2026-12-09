extends RigidBody2D
## True once the ball has been launched out of the plunger lane.
@export var gone = false;
## Falling below this world-space y loses the ball (it's dropped out the bottom of the table).
@export var drain_y: float = 1320.0
## Where the ball waits in the plunger lane. Defaults to wherever the ball is placed in the scene.
var start_pos: Vector2

@onready var golb = $"/root/global"
var _reset_requested := false

func _ready():
	start_pos = global_position

func _physics_process(_delta):
	if global_position.y > drain_y and not _reset_requested:
		golb.lose_ball()
		reset_to_lane()

func _process(_delta):
	# R puts the ball back in the plunger lane, e.g. if it gets stuck somewhere.
	if Input.is_action_just_pressed("restart"):
		reset_to_lane()

func reset_to_lane():
	gone = false
	_reset_requested = true
	# Wake the body so _integrate_forces runs even if it was sleeping.
	sleeping = false

## Ball is sitting in the plunger lane, ready to be launched.
func in_lane() -> bool:
	return abs(global_position.x - start_pos.x) < 40.0 and global_position.y > start_pos.y - 60.0 and linear_velocity.length() < 80.0

func _integrate_forces(state):
	if _reset_requested:
		_reset_requested = false
		state.transform = Transform2D(0.0, start_pos)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
