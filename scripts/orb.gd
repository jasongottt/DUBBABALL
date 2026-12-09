extends StaticBody2D

@export var worth: int = 1000
@export var kick_strength: float = 1000.0   # tune to taste
@export var min_kick: float = 800.0        # guarantees a satisfying pop
@export var kick_spread_deg: float = 25.0  # random wobble on the kick so the ball can't get stuck bouncing in a loop
@onready var sense_area: Area2D = $Area2D
@onready var cooldown: Timer = $Area2D/Timer
@onready var sprite: Sprite2D = $Area2D/Sprite2D
@onready var golb = $"/root/global"
var idle = preload("res://sprites/orb.png")
var bumped = preload("res://sprites/bumped.png")
var base_scale: Vector2
var pop_tween: Tween

func _ready():
	base_scale = sprite.scale
	sense_area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node):
	if cooldown.time_left > 0.0:  # avoid multiple impulses while overlapping
		return
	if body is RigidBody2D:
		golb.add_score(worth)
		var dir = (body.global_position - global_position).normalized()
		dir = dir.rotated(deg_to_rad(randf_range(-kick_spread_deg, kick_spread_deg)))
		(body).apply_impulse(dir * kick_strength)
		cooldown.start()
		_pop()

# Swap to the "bumped" face, punch the scale up and let it settle back.
func _pop():
	sprite.texture = bumped
	if pop_tween:
		pop_tween.kill()
	sprite.scale = base_scale * 1.3
	pop_tween = create_tween()
	pop_tween.tween_property(sprite, "scale", base_scale, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop_tween.tween_callback(func(): sprite.texture = idle)
	_score_popup()

func _score_popup():
	var label := Label.new()
	label.text = "+%d" % worth
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(100, 30)
	label.z_index = 10
	get_tree().current_scene.add_child(label)
	label.global_position = global_position + Vector2(-50, -60)
	var t := label.create_tween().set_parallel()
	t.tween_property(label, "global_position:y", label.global_position.y - 40, 0.6).set_ease(Tween.EASE_OUT)
	t.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.2)
	t.chain().tween_callback(label.queue_free)
