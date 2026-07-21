extends Node

# Keeps track of information that has to stay alive while the player
# moves between screens, such as which story they picked and which
# level they are on. This node is loaded automatically at startup
# (see the autoload section in project.godot) so every scene can read
# and update it. It is deliberately small for now and will grow as
# more of the game is built.

# The list of Bible stories in the game. Every screen that needs to show
# the stories (like the story selection screen) reads this one list, so
# there is a single place to add a new story later. "available" is false
# for stories that are planned but not built yet, so they can be shown as
# "coming soon" without letting the player open them.
const STORIES := [
	{
		"id": "david_and_goliath",
		"title": "David and Goliath",
		"available": true,
		"intro": "A giant named Goliath frightened everyone. Young David was not afraid, because he trusted God to help him.",
		"verse": "\"The battle is the LORD's.\"",
		"verse_reference": "1 Samuel 17:47",
	},
	{
		"id": "noahs_ark",
		"title": "Noah's Ark",
		"available": false,
		"intro": "",
		"verse": "",
		"verse_reference": "",
	},
]

var current_story: String = ""
var current_level: int = 1


func get_story(story_id: String) -> Dictionary:
	# Finds a story in the list by its id. Returns an empty dictionary if
	# no story matches, so callers can check with .is_empty().
	for story in STORIES:
		if story["id"] == story_id:
			return story
	return {}


func start_story(story_name: String) -> void:
	# Called when the player opens a story from the menu. Resets the
	# level so every story begins at the first level.
	current_story = story_name
	current_level = 1


func advance_level() -> void:
	# Moves the player to the next level of the current story.
	current_level += 1
