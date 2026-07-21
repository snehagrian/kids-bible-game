extends Area2D
class_name Goliath

# Goliath, the giant. He is drawn from simple shapes (helmet, beard, armour,
# shield and spear) with the origin at his feet, facing left toward David.
# He has health and takes several hits to defeat. When hit he flashes red
# and shakes, and a health bar above his head shows how much is left.

signal died

const SHAKE_TIME := 0.4
const FLASH_TIME := 0.4

@export var max_hp: int = 3

var hp: int = 3
var _shake: float = 0.0
var _flash: float = 0.0


func _ready() -> void:
	hp = max_hp
	queue_redraw()


func take_hit(amount: int = 1) -> void:
	# Lose health, react, and announce death when health runs out.
	if hp <= 0:
		return
	hp = max(hp - amount, 0)
	_shake = SHAKE_TIME
	_flash = FLASH_TIME
	if hp <= 0:
		died.emit()
	queue_redraw()


func _process(delta: float) -> void:
	var still_reacting := false
	if _shake > 0.0:
		_shake = max(_shake - delta, 0.0)
		still_reacting = true
	if _flash > 0.0:
		_flash = max(_flash - delta, 0.0)
		still_reacting = true
	if still_reacting:
		queue_redraw()


func _tint(base: Color) -> Color:
	# Blend a colour toward red for a moment after a hit.
	if _flash > 0.0:
		var amount: float = clampf(_flash / FLASH_TIME, 0.0, 1.0) * 0.7
		return base.lerp(Color(1, 0.35, 0.35), amount)
	return base


func _draw() -> void:
	# Shake sideways for a moment after a hit (the health bar is drawn
	# afterwards without the shake so it stays steady).
	var shake_x := 0.0
	if _shake > 0.0:
		shake_x = sin(_shake * 55.0) * 7.0 * (_shake / SHAKE_TIME)
	draw_set_transform(Vector2(shake_x, 0), 0.0, Vector2.ONE)

	var skin := _tint(Color(0.82, 0.62, 0.45))
	var armor := _tint(Color(0.42, 0.5, 0.42))
	var armor_dark := _tint(Color(0.3, 0.38, 0.3))
	var helmet := _tint(Color(0.72, 0.6, 0.25))
	var beard := _tint(Color(0.22, 0.16, 0.12))
	var leather := _tint(Color(0.4, 0.28, 0.16))
	var metal := _tint(Color(0.72, 0.74, 0.78))

	# Spear held behind the body.
	draw_line(Vector2(44, -60), Vector2(70, -252), leather, 7.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(70, -252), Vector2(60, -226), Vector2(84, -230)
	]), metal)

	# Legs, sandals and kilt.
	draw_rect(Rect2(-38, -100, 30, 100), armor_dark)
	draw_rect(Rect2(8, -100, 30, 100), armor_dark)
	draw_rect(Rect2(-44, -12, 34, 12), leather)
	draw_rect(Rect2(4, -12, 34, 12), leather)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-46, -112), Vector2(46, -112), Vector2(40, -70), Vector2(-40, -70)
	]), leather)

	# Torso armour with a belt and detail lines.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-52, -190), Vector2(52, -190), Vector2(46, -108), Vector2(-46, -108)
	]), armor)
	draw_line(Vector2(-30, -150), Vector2(30, -150), armor_dark, 3.0)
	draw_line(Vector2(0, -188), Vector2(0, -112), armor_dark, 3.0)
	draw_rect(Rect2(-48, -120, 96, 12), leather)

	# Front arm and round shield.
	draw_line(Vector2(-46, -175), Vector2(-66, -122), skin, 14.0)
	draw_circle(Vector2(-72, -122), 34, metal)
	draw_circle(Vector2(-72, -122), 20, helmet)
	draw_circle(Vector2(-72, -122), 6, armor_dark)

	# Back arm raised to the spear.
	draw_line(Vector2(46, -178), Vector2(46, -120), skin, 14.0)

	# Neck and head.
	draw_rect(Rect2(-12, -205, 24, 20), skin)
	draw_circle(Vector2(0, -222), 30, skin)

	# Beard.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, -214), Vector2(22, -214), Vector2(16, -186), Vector2(-16, -186)
	]), beard)

	# Helmet dome, brim and crest.
	draw_circle(Vector2(0, -244), 26, helmet)
	draw_rect(Rect2(-32, -236, 64, 7), armor_dark)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, -252), Vector2(5, -252), Vector2(5, -276), Vector2(-5, -276)
	]), Color(0.75, 0.2, 0.2))

	# Angry eyes and eyebrows (facing left).
	draw_circle(Vector2(-12, -224), 3, Color.BLACK)
	draw_circle(Vector2(2, -224), 3, Color.BLACK)
	draw_line(Vector2(-20, -234), Vector2(-6, -228), armor_dark, 3.0)
	draw_line(Vector2(-2, -228), Vector2(12, -234), armor_dark, 3.0)

	# Health bar (steady, no shake).
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_health_bar()


func _draw_health_bar() -> void:
	var w := 100.0
	var h := 12.0
	var x := -w / 2.0
	var y := -302.0
	draw_rect(Rect2(x - 3, y - 3, w + 6, h + 6), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(x, y, w, h), Color(0.25, 0.05, 0.05))
	var frac := float(hp) / float(max_hp)
	if frac > 0.0:
		draw_rect(Rect2(x, y, w * frac, h), Color(0.85, 0.2, 0.2))
