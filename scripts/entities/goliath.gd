extends RigidBody2D
class_name Goliath

# Goliath, the giant, standing on top of the tower. He is a physics body so
# he can be knocked over. He starts frozen (steady) and is woken when the
# fight begins. He has health and takes several direct hits to defeat; he is
# also beaten if he topples over or is knocked off his perch.

signal died

const FLASH_TIME := 0.35
const FALL_Y := 660.0
const TOPPLE_ANGLE := 1.2

@export var max_hp: int = 3

@onready var sprite: Sprite2D = $Sprite

var hp: int
var _flash := 0.0
var _dead := false


func _ready() -> void:
	hp = max_hp
	freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	freeze = true


func wake() -> void:
	freeze = false


func take_hit(amount: int = 1) -> void:
	if _dead:
		return
	hp = max(hp - amount, 0)
	_flash = FLASH_TIME
	if hp <= 0:
		_die()


func _die() -> void:
	if _dead:
		return
	_dead = true
	died.emit()


func _process(delta: float) -> void:
	# Flash red briefly after a hit.
	if _flash > 0.0:
		_flash = max(_flash - delta, 0.0)
		sprite.modulate = Color(1, 1, 1).lerp(Color(1, 0.4, 0.4), _flash / FLASH_TIME)
	elif sprite.modulate != Color(1, 1, 1):
		sprite.modulate = Color(1, 1, 1)


func _physics_process(_delta: float) -> void:
	# Once he is free to move, falling off or tipping over also defeats him.
	if _dead or freeze:
		return
	if global_position.y > FALL_Y or absf(rotation) > TOPPLE_ANGLE:
		_die()
