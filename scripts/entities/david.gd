extends Node2D

# Draws David, the young shepherd, standing by the sling. He is made from
# simple shapes on purpose so he is easy to read; nicer artwork can replace
# this later. The origin is at his feet and he faces right toward Goliath.


func _draw() -> void:
	var skin := Color(0.86, 0.68, 0.52)
	var tunic := Color(0.83, 0.6, 0.32)
	var tunic_dark := Color(0.68, 0.46, 0.22)
	var hair := Color(0.26, 0.16, 0.09)
	var sandal := Color(0.4, 0.28, 0.16)

	# Legs and sandals.
	draw_rect(Rect2(-15, -44, 12, 44), tunic_dark)
	draw_rect(Rect2(3, -44, 12, 44), tunic_dark)
	draw_rect(Rect2(-20, -8, 18, 8), sandal)
	draw_rect(Rect2(2, -8, 18, 8), sandal)

	# Tunic and belt.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, -46), Vector2(22, -46), Vector2(15, -102), Vector2(-15, -102)
	]), tunic)
	draw_rect(Rect2(-22, -70, 44, 6), tunic_dark)

	# Arms: the front arm reaches toward the sling.
	draw_line(Vector2(-14, -96), Vector2(-26, -78), skin, 7.0)
	draw_line(Vector2(14, -96), Vector2(44, -82), skin, 7.0)
	draw_circle(Vector2(44, -82), 4, skin)

	# Head: hair as a dark circle with the face on top.
	draw_circle(Vector2(0, -116), 16, hair)
	draw_circle(Vector2(1, -114), 14, skin)
	draw_circle(Vector2(6, -116), 1.6, Color.BLACK)
	draw_circle(Vector2(-2, -116), 1.6, Color.BLACK)
	draw_line(Vector2(-2, -108), Vector2(6, -108), Color(0.4, 0.2, 0.1), 1.5)
