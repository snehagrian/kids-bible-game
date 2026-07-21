extends Control

# The screen shown after the player picks a story and before the first
# level begins. It reads the chosen story from GameState and shows the
# story title, a short introduction, and the Bible verse tied to the
# story. The Start button begins the first level; the Back button
# returns to the story selection screen.

const STORY_SELECT_SCENE := "res://scenes/story_select.tscn"

@onready var title_label: Label = $CenterContainer/VBox/Title
@onready var intro_label: Label = $CenterContainer/VBox/Intro
@onready var verse_label: Label = $CenterContainer/VBox/Verse
@onready var reference_label: Label = $CenterContainer/VBox/Reference
@onready var start_button: Button = $CenterContainer/VBox/StartButton
@onready var back_button: Button = $BackButton


func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	back_button.pressed.connect(_on_back_pressed)
	_show_story()


func _show_story() -> void:
	# Fill the screen with the details of the chosen story. If no story is
	# set (for example when this scene is opened on its own during
	# testing) the labels are simply left as they are.
	var story := GameState.get_story(GameState.current_story)
	if story.is_empty():
		return
	title_label.text = story["title"]
	intro_label.text = story["intro"]
	verse_label.text = story["verse"]
	reference_label.text = story["verse_reference"]


func _on_start_pressed() -> void:
	# The first level is the next thing to build. For now this confirms
	# the intro leads into the game.
	print("Starting level ", GameState.current_level, " of ", GameState.current_story)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(STORY_SELECT_SCENE)
