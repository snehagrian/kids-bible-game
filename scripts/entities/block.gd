extends RigidBody2D
class_name Block

# A physics block in Goliath's tower (stone, crate, pot, plank...). It
# starts frozen so the whole tower stands rock-steady, and is "woken" into
# a moving body the moment the first stone strikes the structure, so it can
# topple and tumble realistically.


func _ready() -> void:
	freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	freeze = true


func wake() -> void:
	freeze = false
