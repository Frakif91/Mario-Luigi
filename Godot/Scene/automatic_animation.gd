@tool
extends AnimatedSprite3D

@export var animation_offsets : Dictionary[StringName, Vector2]

# Called when the node enters the scene tree for the first time.
func _ready():
	animation_changed.connect(_animation_changed)

func _animation_changed():
	play(&"")
	offset = animation_offsets.get(animation, Vector2.ZERO)
