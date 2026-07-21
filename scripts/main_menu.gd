extends Control

# The first screen the player sees when the app opens. It shows the
# game title and the main buttons. The Play button opens the story
# selection screen; the Quit button closes the game.

const STORY_SELECT_SCENE := "res://scenes/story_select.tscn"

@onready var play_button: Button = $CenterContainer/VBox/PlayButton
@onready var quit_button: Button = $CenterContainer/VBox/QuitButton


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


func _on_play_pressed() -> void:
	# Open the story selection screen so the player can pick a story.
	get_tree().change_scene_to_file(STORY_SELECT_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
