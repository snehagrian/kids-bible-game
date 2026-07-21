extends Control

# The screen where the player picks which Bible story to play. It reads
# the list of stories from GameState and makes one button for each story,
# so adding a new story later means adding it to that list and nothing
# more. Stories that are not built yet are shown but greyed out with a
# "coming soon" note. The Back button returns to the main menu.

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"

@onready var story_list: VBoxContainer = $CenterContainer/VBox/StoryList
@onready var back_button: Button = $BackButton


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	_build_story_buttons()


func _build_story_buttons() -> void:
	# Make one button for each story in the shared list.
	for story in GameState.STORIES:
		var button := Button.new()
		button.custom_minimum_size = Vector2(320, 70)
		if story["available"]:
			button.text = story["title"]
			button.pressed.connect(_on_story_pressed.bind(story["id"]))
		else:
			button.text = story["title"] + "  (coming soon)"
			button.disabled = true
		story_list.add_child(button)


func _on_story_pressed(story_id: String) -> void:
	# Remember which story was chosen. The story intro screen is the next
	# thing to build; until it exists this just confirms the choice.
	GameState.start_story(story_id)
	print("Starting story: ", story_id)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
