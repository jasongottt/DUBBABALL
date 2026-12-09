extends Node2D

@export var ball: RigidBody2D      # drag your ball node here
@export var min_force: float = 400.0
@export var max_force: float = 1200.0
@export var oscillations_per_sec: float = 1.0  # how many full up-and-down sweeps the bar makes per second

@onready var golb = $"/root/global"

var charging: bool = false
var power_01: float = 0.0  # 0..1

var direction := 1

func _ready() -> void:
	hide()

# Input is polled instead of using _input() so it works no matter which
# of the game's windows has keyboard focus.
func _process(delta: float):
	if Input.is_action_just_pressed("space"):
		if golb.game_over:
			golb.new_game()
		elif ball.in_lane():
			charging = true
			power_01 = 0.0
			direction = 1
			show()
	elif Input.is_action_just_released("space") and charging:
		charging = false
		hide()
		launch_ball()

	if charging:
		power_01 += direction * delta * 2.0 * oscillations_per_sec
		if power_01 >= 1.0 or power_01 <= 0.0:
			direction *= -1  # bounce
		power_01 = clamp(power_01, 0.0, 1.0)
		$ProgressBar.value = power_01 * $ProgressBar.max_value

func launch_ball() -> void:
	if not is_instance_valid(ball) or not ball.in_lane():
		return
	var force = lerp(min_force, max_force, power_01)
	# Pinball usually shoots up, so negative Y
	ball.apply_central_impulse(Vector2(0, -force))
	# Reset bar after launch
	$ProgressBar.value = 0
	power_01 = 0.0
	ball.gone = true
