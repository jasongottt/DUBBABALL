extends Node

@onready var _MainWindow: Window = get_window()
var windows: Array[Window] = []

@export var player_size: Vector2i = Vector2i(80, 80) # Should be the size of your character sprite, or slightly bigger

@export_range(0, 19) var player_visibility_layer: int = 1
@export_range(0, 19) var world_visibility_layer: int = 0

@export_node_path("Camera2D") var main_camera: NodePath
@onready var _MainCamera: Camera2D = get_node(main_camera)
@onready var golb = $"/root/global"

## Space left above each table window for its title bar when centering the table on screen.
const TITLE_BAR_ROOM := 40
## How often the ball window re-asserts that it's above the table windows.
const RAISE_INTERVAL := 0.5

# Ball position at the last two physics ticks. The ball window is placed
# between them every frame so it glides instead of stepping at the physics rate.
var _prev_ball_pos: Vector2
var _cur_ball_pos: Vector2
var _raise_timer := 0.0

func _ready():
	for child in get_children():
		if child is Window:
			windows.append(child)
	# Enable per-pixel transparency, required for transparent windows but has a performance cost
	# Can also break on some systems
	# Set the window settings - most of them can be set in the project settings
	_MainWindow.borderless = true		# Hide the edges of the window
	_MainWindow.unresizable = true		# Prevent resizing the window
	_MainWindow.always_on_top = true	# Force the window always be on top of the screen
	_MainWindow.gui_embed_subwindows = false # Make subwindows actual system windows <- VERY IMPORTANT
	_MainWindow.transparent = true		# Allow the window to be transparent
	# The ball window never takes keyboard focus; the table windows do. Input is
	# read through the global Input singleton, which hears keys from any of our windows.
	# This also lets the ball window jump back on top without stealing focus.
	_MainWindow.unfocusable = true
	# Settings that cannot be set in project settings
	_MainWindow.transparent_bg = true	# Make the window's background transparent

	# The window's size may need to be smaller than the default minimum size
	# so we have to change the minimum size BEFORE setting the window's size
	_MainWindow.min_size = player_size * Vector2i(_MainCamera.zoom)
	_MainWindow.size = _MainWindow.min_size

	# To only see the character in the main window, we need to
	# move its sprite on a separate visibility layer from the world
	# and set the main window to cull (not show) the world's visibility layer
	_MainWindow.set_canvas_cull_mask_bit(player_visibility_layer, true)
	_MainWindow.set_canvas_cull_mask_bit(world_visibility_layer, false)

	# Contrarily to the main window, hide the player and show the world
	for window in windows:
		if window == _MainWindow:
			continue
		window.set_canvas_cull_mask_bit(player_visibility_layer, false)
		window.set_canvas_cull_mask_bit(world_visibility_layer, true)
		window.borderless = false;
		window.world_2d = _MainWindow.world_2d
		# Clicking a table window brings it to the front; put the ball back over it.
		window.focus_entered.connect(_keep_ball_on_top, CONNECT_DEFERRED)
		# The ball window can't take focus, so once every table window is closed
		# there'd be nothing left to quit from. Quit along with the last one.
		window.tree_exited.connect(_on_window_closed)

	# vsync is off (with several windows it splits the frame rate between them),
	# so cap the frame rate at the monitor's refresh rate instead of running flat out.
	var hz := DisplayServer.screen_get_refresh_rate(DisplayServer.window_get_current_screen(_MainWindow.get_window_id()))
	Engine.max_fps = int(clamp(hz, 60.0, 240.0)) if hz > 0 else 60

	_layout_table()
	_cur_ball_pos = _ball_pos()
	_prev_ball_pos = _cur_ball_pos
	_MainWindow.position = get_window_pos_from_camera()

## Centers the table windows on the monitor the game opened on.
func _layout_table() -> void:
	var bounds := Rect2i()
	var first := true
	for window in windows:
		if not "world_position" in window:
			continue
		var r := Rect2i(window.world_position - Vector2i(0, TITLE_BAR_ROOM), window.size + Vector2i(0, TITLE_BAR_ROOM))
		bounds = r if first else bounds.merge(r)
		first = false
	var screen := DisplayServer.window_get_current_screen(_MainWindow.get_window_id())
	var usable := DisplayServer.screen_get_usable_rect(screen)
	var offset := usable.position + (usable.size - bounds.size) / 2 - bounds.position
	# Screen too small to fit it all? Keep the top-left corner on screen.
	offset = offset.max(usable.position - bounds.position)
	golb.screen_offset = offset
	for window in windows:
		if window.has_method("place"):
			window.place(offset)

func _physics_process(_delta):
	_prev_ball_pos = _cur_ball_pos
	_cur_ball_pos = _ball_pos()

func _process(delta):
	# Update the main window's position
	_MainWindow.position = get_window_pos_from_camera()

	_raise_timer -= delta
	if _raise_timer <= 0.0:
		_keep_ball_on_top()

	if Input.is_physical_key_pressed(KEY_ESCAPE):
		get_tree().quit()

func _on_window_closed():
	if is_queued_for_deletion() or not is_inside_tree():
		return
	for window in windows:
		if is_instance_valid(window) and window.is_inside_tree():
			return
	get_tree().quit()

func _keep_ball_on_top():
	_raise_timer = RAISE_INTERVAL
	# Re-applying the flag moves the window to the top of the always-on-top stack.
	_MainWindow.always_on_top = true

func _ball_pos() -> Vector2:
	return _MainCamera.global_position + _MainCamera.offset

func get_window_pos_from_camera()->Vector2i:
	var p := _prev_ball_pos.lerp(_cur_ball_pos, Engine.get_physics_interpolation_fraction())
	return (Vector2i(p.round()) - player_size / 2) * Vector2i(_MainCamera.zoom) + golb.screen_offset
