extends Node2D


# Declare member variables here. Examples:
onready var player = $"../CollisionShape2D"


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event):
	if event is InputEventMouseMotion:
		var screen_center = OS.get_window_size() / 2
		var mouse_offset = (event.position - screen_center) / 20
		position = mouse_offset + (player.shape.extents * global_scale)
