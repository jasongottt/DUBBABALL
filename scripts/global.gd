extends Node

const BALLS_PER_GAME := 3

var score: int = 0
var balls_left: int = BALLS_PER_GAME
var game_over := false

## Where world (0, 0) sits on the screen. The table is laid out in world
## coordinates and this offset is picked at startup so it lands centered
## on whatever monitor the game opens on.
var screen_offset := Vector2i.ZERO

func add_score(points: int) -> void:
	if not game_over:
		score += points

func lose_ball() -> void:
	balls_left -= 1
	if balls_left <= 0:
		balls_left = 0
		game_over = true

func new_game() -> void:
	score = 0
	balls_left = BALLS_PER_GAME
	game_over = false
