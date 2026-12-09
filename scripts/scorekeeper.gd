extends Node
@onready var golb = $"/root/global"
@export var ball: RigidBody2D

func _process(_delta):
	$Label.text = "SCORE: " + str(golb.score)
	var balls := ""
	for i in golb.BALLS_PER_GAME:
		balls += "● " if i < golb.balls_left else "○ "
	$Balls.text = balls.strip_edges()
	if golb.game_over:
		$Status.text = "GAME OVER\nSPACE to play again"
	elif ball and ball.in_lane():
		$Status.text = "hold SPACE to launch"
	else:
		$Status.text = ""
