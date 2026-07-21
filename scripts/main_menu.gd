extends Control

# The first screen the player sees when the app opens. It shows the
# game title and the main buttons. For now the Play button prints a
# message; it will lead to the story selection screen once that screen
# is built.

@onready var play_button: Button = $CenterContainer/VBox/PlayButton
@onready var quit_button: Button = $CenterContainer/VBox/QuitButton


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)


func _on_play_pressed() -> void:
	# The story selection screen is the next thing to build. Until it
	# exists this simply notes that the button works.
	print("Play pressed - story selection screen coming soon")


func _on_quit_pressed() -> void:
	get_tree().quit()
