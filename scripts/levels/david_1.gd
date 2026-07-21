extends Node2D

# David and Goliath - level 1.
#
# The player grabs the stone on the sling, drags it back to set the angle
# and power, and lets go to launch it. A dotted line previews the path
# while aiming, the way slingshot games teach aiming on their first level.
# Goliath has health and takes several hits to defeat, reacting to each
# one. The player has a limited number of stones: beat Goliath before they
# run out. The Bible verse stays on screen the whole time.

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const STORY_INTRO_SCENE := "res://scenes/story_intro.tscn"

# Tuning: how far the stone can be pulled, how close a tap must be to grab
# it, how much power each pixel of pull gives, gravity (matches the engine
# default), and how many stones the player starts with.
const MAX_DRAG := 190.0
const GRAB_RADIUS := 120.0
const LAUNCH_POWER := 7.0
const GRAVITY := 980.0
const START_STONES := 5

# The two forks of the sling that the elastic bands are drawn from.
const LEFT_FORK := Vector2(286, 466)
const RIGHT_FORK := Vector2(318, 466)

@onready var sling_point: Marker2D = $SlingPoint
@onready var stone: RigidBody2D = $Stone
@onready var goliath: Goliath = $Goliath
@onready var verse_label: Label = $UI/VerseLabel
@onready var stones_label: Label = $UI/StonesLabel
@onready var back_button: Button = $UI/BackButton
@onready var result_panel: Control = $UI/ResultPanel
@onready var result_title: Label = $UI/ResultPanel/Center/Panel/VBox/ResultTitle
@onready var result_text: Label = $UI/ResultPanel/Center/Panel/VBox/ResultText
@onready var play_again_button: Button = $UI/ResultPanel/Center/Panel/VBox/PlayAgainButton
@onready var menu_button: Button = $UI/ResultPanel/Center/Panel/VBox/MenuButton

# dragging: the player is pulling the stone back.
# launched: the stone has been let go and is flying.
# won / game_over: the level has been finished (with a win or a loss).
var dragging := false
var launched := false
var won := false
var game_over := false
var stones_left := START_STONES
var _turn_ended := false
var _rest_time := 0.0


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	play_again_button.pressed.connect(_on_play_again_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	goliath.body_entered.connect(_on_goliath_body_entered)
	goliath.died.connect(_on_goliath_died)
	result_panel.visible = false
	stones_left = START_STONES
	_show_verse()
	_update_hud()
	_load_stone()


func _show_verse() -> void:
	var story := GameState.get_story(GameState.current_story)
	if story.is_empty():
		return
	verse_label.text = story["verse"] + "   " + story["verse_reference"]


func _update_hud() -> void:
	stones_label.text = "Stones left: %d" % stones_left


func _load_stone() -> void:
	# Place a fresh stone on the sling, ready to be pulled and thrown.
	launched = false
	dragging = false
	_turn_ended = false
	_rest_time = 0.0
	stone.freeze = true
	stone.linear_velocity = Vector2.ZERO
	stone.angular_velocity = 0.0
	stone.rotation = 0.0
	stone.global_position = sling_point.global_position
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if launched or won or game_over:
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
		queue_redraw()


func _launch() -> void:
	# A very small pull is treated as a miss-tap and ignored.
	var pull := sling_point.global_position - stone.global_position
	if pull.length() < 10.0:
		queue_redraw()
		return
	stone.freeze = false
	stone.apply_impulse(pull * LAUNCH_POWER)
	launched = true
	stones_left -= 1
	_update_hud()
	queue_redraw()


func _physics_process(delta: float) -> void:
	# After a throw, watch the stone. The turn ends once it leaves the
	# screen or comes to rest, and the next stone is loaded (or the level
	# is lost if no stones remain).
	if not launched or _turn_ended or won:
		return
	var p := stone.global_position
	var off_screen := p.y > 820.0 or p.x > 1450.0 or p.x < -170.0
	if stone.linear_velocity.length() < 30.0:
		_rest_time += delta
	else:
		_rest_time = 0.0
	if off_screen or _rest_time > 0.6:
		_end_turn()


func _end_turn() -> void:
	_turn_ended = true
	if won:
		return
	if stones_left <= 0:
		_lose()
	else:
		_load_stone()


func _on_goliath_body_entered(body: Node) -> void:
	# Only the flying stone can hurt Goliath.
	if body == stone and launched and not won:
		goliath.take_hit(1)


func _on_goliath_died() -> void:
	won = true
	_show_result(
		"You did it!",
		"The stone struck Goliath and he fell. David was not the biggest or the strongest, but he trusted God, and God gave him the victory."
	)


func _lose() -> void:
	game_over = true
	_show_result(
		"Out of stones!",
		"Goliath is still standing. Take a breath and try again - line up the white dots and aim for the giant."
	)


func _show_result(title: String, text: String) -> void:
	result_title.text = title
	result_text.text = text
	result_panel.visible = true


func _process(_delta: float) -> void:
	if dragging:
		queue_redraw()


func _draw() -> void:
	_draw_slingshot()
	if not launched and not won and not game_over:
		_draw_bands()
	if dragging:
		_draw_trajectory()


func _draw_slingshot() -> void:
	var brown := Color(0.45, 0.32, 0.18)
	draw_line(Vector2(302, 620), Vector2(302, 486), brown, 12.0)
	draw_line(Vector2(302, 500), LEFT_FORK, brown, 9.0)
	draw_line(Vector2(302, 500), RIGHT_FORK, brown, 9.0)


func _draw_bands() -> void:
	var band := Color(0.5, 0.28, 0.15)
	draw_line(LEFT_FORK, stone.global_position, band, 6.0)
	draw_line(RIGHT_FORK, stone.global_position, band, 6.0)


func _draw_trajectory() -> void:
	# Step the launch physics forward a little at a time and drop a white
	# dot every few steps, so the player can see where the stone will go.
	var velocity := (sling_point.global_position - stone.global_position) * LAUNCH_POWER
	var pos := stone.global_position
	var gravity := Vector2(0, GRAVITY)
	var dt := 0.05
	for i in range(28):
		velocity += gravity * dt
		pos += velocity * dt
		if pos.y > 640.0:
			break
		if i % 2 == 0:
			draw_circle(pos, 4.0, Color(1, 1, 1, 0.75))


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(STORY_INTRO_SCENE)


func _on_play_again_pressed() -> void:
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
