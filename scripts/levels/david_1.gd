extends Node2D

# David and Goliath - level 1 (Angry Birds style).
#
# David stands on the left with his sling; there is a single stone. The
# player pulls the stone back to aim (a dotted line previews the path), then
# lets go to fling it. David changes pose as he does this - resting, pulling
# back, and throwing - using his three sprites. The stone spins as it flies.
# Goliath is perched on a tower of blocks that stands frozen and steady until
# the first stone strikes it, then it can topple. Goliath is beaten by direct
# hits or by being knocked off. The player has a limited number of stones.

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const STORY_INTRO_SCENE := "res://scenes/story_intro.tscn"

const MAX_DRAG := 200.0
const GRAB_RADIUS := 150.0
const LAUNCH_POWER := 7.5
const GRAVITY := 980.0
const START_STONES := 5

@onready var sling_point: Marker2D = $SlingPoint
@onready var stone: RigidBody2D = $Stone
@onready var goliath: Goliath = $Goliath
@onready var david_idle: Sprite2D = $David/Idle
@onready var david_pull: Sprite2D = $David/Pull
@onready var david_throw: Sprite2D = $David/Throw
@onready var verse_label: Label = $UI/VerseLabel
@onready var stones_label: Label = $UI/StonesLabel
@onready var back_button: Button = $UI/BackButton
@onready var result_panel: Control = $UI/ResultPanel
@onready var result_title: Label = $UI/ResultPanel/Center/Panel/VBox/ResultTitle
@onready var result_text: Label = $UI/ResultPanel/Center/Panel/VBox/ResultText
@onready var play_again_button: Button = $UI/ResultPanel/Center/Panel/VBox/PlayAgainButton
@onready var menu_button: Button = $UI/ResultPanel/Center/Panel/VBox/MenuButton

var dragging := false
var launched := false
var won := false
var game_over := false
var stones_left := START_STONES
var _turn_ended := false
var _rest_time := 0.0
var _awake := false
var _stone_hit_goliath := false


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	play_again_button.pressed.connect(_on_play_again_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	goliath.died.connect(_on_goliath_died)
	stone.contact_monitor = true
	stone.max_contacts_reported = 8
	stone.body_entered.connect(_on_stone_body_entered)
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


func _set_pose(pose: String) -> void:
	# Show one of David's three poses: resting, pulling back, or throwing.
	david_idle.visible = pose == "idle"
	david_pull.visible = pose == "pull"
	david_throw.visible = pose == "throw"


func _load_stone() -> void:
	# Put a fresh stone on the sling, ready to be pulled and thrown.
	launched = false
	dragging = false
	_turn_ended = false
	_rest_time = 0.0
	_stone_hit_goliath = false
	stone.freeze = true
	stone.linear_velocity = Vector2.ZERO
	stone.angular_velocity = 0.0
	stone.rotation = 0.0
	stone.global_position = sling_point.global_position
	stone.visible = true
	_set_pose("idle")
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if launched or won or game_over:
		return
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed:
				if stone.global_position.distance_to(button.position) <= GRAB_RADIUS:
					dragging = true
					_set_pose("pull")
			elif dragging:
				dragging = false
				_launch()
	elif event is InputEventMouseMotion and dragging:
		var motion := event as InputEventMouseMotion
		var offset := motion.position - sling_point.global_position
		if offset.length() > MAX_DRAG:
			offset = offset.normalized() * MAX_DRAG
		stone.global_position = sling_point.global_position + offset
		queue_redraw()


func _launch() -> void:
	var pull := sling_point.global_position - stone.global_position
	if pull.length() < 12.0:
		# Too small a pull to count as a throw.
		_set_pose("idle")
		queue_redraw()
		return
	stone.freeze = false
	stone.apply_impulse(pull * LAUNCH_POWER)
	stone.angular_velocity = 14.0
	launched = true
	stones_left -= 1
	_update_hud()
	queue_redraw()
	# Show the throwing pose, then settle back to resting.
	_set_pose("throw")
	await get_tree().create_timer(0.45).timeout
	if not dragging and not won and not game_over:
		_set_pose("idle")


func _on_stone_body_entered(body: Node) -> void:
	# The first time a stone strikes the structure, the whole tower wakes up
	# and can move. A direct hit on Goliath also hurts him (once per stone).
	if body.is_in_group("structure"):
		_wake_structure()
		if body is Goliath and not _stone_hit_goliath:
			_stone_hit_goliath = true
			(body as Goliath).take_hit(1)


func _wake_structure() -> void:
	if _awake:
		return
	_awake = true
	for node in get_tree().get_nodes_in_group("structure"):
		if node.has_method("wake"):
			node.wake()


func _physics_process(delta: float) -> void:
	if not launched or _turn_ended or won:
		return
	var p := stone.global_position
	var off_screen := p.y > 820.0 or p.x > 1450.0 or p.x < -170.0
	if stone.linear_velocity.length() < 30.0:
		_rest_time += delta
	else:
		_rest_time = 0.0
	if off_screen or _rest_time > 0.8:
		_end_turn()


func _end_turn() -> void:
	_turn_ended = true
	if won:
		return
	if stones_left <= 0:
		# Give the tumbling tower a moment to settle before deciding.
		await get_tree().create_timer(1.3).timeout
		if not won:
			_lose()
	else:
		_load_stone()


func _on_goliath_died() -> void:
	if won:
		return
	won = true
	_show_result(
		"You did it!",
		"Goliath is down! David was not the biggest or the strongest, but he trusted God, and God gave him the victory."
	)


func _lose() -> void:
	if won:
		return
	game_over = true
	_show_result(
		"Out of stones!",
		"Goliath is still standing. Take a breath and try again - aim for the giant, or knock away what protects him."
	)


func _show_result(title: String, text: String) -> void:
	result_title.text = title
	result_text.text = text
	result_panel.visible = true


func _process(_delta: float) -> void:
	if dragging:
		queue_redraw()


func _draw() -> void:
	if dragging:
		_draw_trajectory()


func _draw_trajectory() -> void:
	var velocity := (sling_point.global_position - stone.global_position) * LAUNCH_POWER
	var pos := stone.global_position
	var gravity := Vector2(0, GRAVITY)
	var dt := 0.05
	for i in range(30):
		velocity += gravity * dt
		pos += velocity * dt
		if pos.y > 700.0:
			break
		if i % 2 == 0:
			draw_circle(pos, 5.0, Color(1, 1, 1, 0.8))


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(STORY_INTRO_SCENE)


func _on_play_again_pressed() -> void:
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
