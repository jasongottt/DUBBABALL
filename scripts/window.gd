extends Window
## One piece of the table, shown as its own desktop window.
## The table lives in world coordinates; this window looks at the part of it
## starting at `world_position`, and keeps looking at the right spot if you drag it.

## World-space point shown at this window's top-left corner when the game starts.
## (Kept separate from `position` because the editor likes to shove Window
## positions around to fit the 2D view, which used to scramble the layout.)
@export var world_position: Vector2i = Vector2i.ZERO

@onready var _Camera: Camera2D = $Camera2D

var world_offset: = Vector2i.ZERO
var last_position: = Vector2i.ZERO
var velocity: = Vector2i.ZERO
var focused: = false

func _ready() -> void:
	# Set the anchor mode to "Fixed top-left"
	# Easier to work with since it corresponds to the window coordinates
	_Camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT

	transient = true # Make the window considered as a child of the main window
	close_requested.connect(queue_free) # Actually close the window when clicking the close button

## Called by the main scene once it knows where the table goes on screen.
func place(screen_offset: Vector2i) -> void:
	world_offset = screen_offset
	position = world_position + screen_offset
	last_position = position
	_Camera.position = get_camera_pos_from_window()

func _process(_delta: float) -> void:
	velocity = position - last_position
	last_position = position
	_Camera.position = get_camera_pos_from_window()

func get_camera_pos_from_window()->Vector2i:
	return (position + velocity - world_offset) / Vector2i(_Camera.zoom)
