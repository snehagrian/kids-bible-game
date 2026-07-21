extends Node2D

# David and Goliath - level 1.
#
# The player grabs the stone on the sling, drags it back, and lets go to
# launch it across the screen. Like a real sling, the stone flies in the
# opposite direction to the pull, and the harder it is pulled the faster
# it goes. Hitting Goliath completes the level. The Bible verse for the
# story is shown at the bottom so the lesson stays in view while playing.

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const STORY_INTRO_SCENE := "res://scenes/story_intro.tscn"

# How far the stone can be pulled back from the sling, how close a tap has
# to be to grab it, and how much launch power each pixel of pull gives.
# These are tuned so a full pull sends the stone roughly across the screen.
const MAX_DRAG := 160.0
const GRAB_RADIUS := 90.0
const LAUNCH_POWER := 8.0

@onready var sling_point: Marker2D = $SlingPoint
@onready var stone: RigidBody2D = $Stone
@onready var goliath: Area2D = $Goliath
@onready var verse_label: Label = $UI/Verse
@onready var back_button: Button = $UI/BackButton
@onready var try_again_button: Button = $UI/TryAgainButton
@onready var win_panel: Control = $UI/WinPanel
@onready var win_menu_button: Button = $UI/WinPanel/Center/Panel/VBox/MenuButton

# dragging: the player is currently pulling the stone back.
# launched: the stone has been let go and is flying.
# won: the stone has hit Goliath and the level is finished.
var dragging := false
var launched := false
var won := false


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	try_again_button.pressed.connect(_reset_stone)
	win_menu_button.pressed.connect(_on_menu_pressed)
	goliath.body_entered.connect(_on_goliath_hit)
	win_panel.visible = false
	_show_verse()
	_reset_stone()


func _show_verse() -> void:
	# Show the story's verse at the bottom of the screen.
	var story := GameState.get_story(GameState.current_story)
	if story.is_empty():
		return
	verse_label.text = story["verse"] + "   " + story["verse_reference"]


func _reset_stone() -> void:
	# Put the stone back on the sling, ready to be pulled and launched.
	launched = false
	dragging = false
	stone.freeze = true
	stone.linear_velocity = Vector2.ZERO
	stone.angular_velocity = 0.0
	stone.rotation = 0.0
	stone.global_position = sling_point.global_position


func _unhandled_input(event: InputEvent) -> void:
	if launched or won:
		return
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed:
				# Grab the stone if the tap started close enough to it.
				if stone.global_position.distance_to(button.position) <= GRAB_RADIUS:
					dragging = true
			elif dragging:
				dragging = false
				_launch()
	elif event is InputEventMouseMotion and dragging:
		# Follow the finger/mouse, but never further than the max pull.
		var motion := event as InputEventMouseMotion
		var offset := motion.position - sling_point.global_position
		if offset.length() > MAX_DRAG:
			offset = offset.normalized() * MAX_DRAG
		stone.global_position = sling_point.global_position + offset


func _launch() -> void:
	# Launch the stone in the opposite direction to the pull, with a
	# strength based on how far back it was pulled.
	var pull := sling_point.global_position - stone.global_position
	stone.freeze = false
	stone.apply_impulse(pull * LAUNCH_POWER)
	launched = true


func _on_goliath_hit(body: Node) -> void:
	# Goliath is an area; when the stone enters it the level is won. Other
	# bodies (like the ground touching the base) are ignored.
	if body == stone and not won:
		won = true
		win_panel.visible = true


func _process(_delta: float) -> void:
	# Redraw the sling band each frame while the player is still aiming.
	if not launched:
		queue_redraw()


func _draw() -> void:
	# Draw a simple band from the sling to the stone while aiming, so it
	# reads like pulling back a slingshot.
	if not launched and not won:
		draw_line(sling_point.position, stone.global_position, Color(0.35, 0.22, 0.12), 5.0)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(STORY_INTRO_SCENE)


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
