extends KinematicBody2D

enum gamemode {
	survival,
	creative,
	spectator
}
const max_player_health = 20
var sprinting = false
var velocity = Vector2()
var moved_to_floor: bool = false
export var player_health: int = max_player_health
export var speed = 100
export var jumppower = 100
export var gravity = 200
onready var map = $".."
var jumpdelay = 0


func get_input():
	if Input.is_action_pressed("move right"):
		velocity.x += speed
	if Input.is_action_pressed("move_left"):
		velocity.x -= speed
#	if Input.is_action_pressed("move_down"):
#		velocity.y += speed
	if Input.is_action_pressed("move_up") and is_on_floor() and jumpdelay < 0:
		velocity.y = 0 - jumppower
		jumpdelay = 0.1
	if Input.is_action_just_pressed("debug"):
		print(position)

func _process(delta):
	jumpdelay -= delta


func _physics_process(delta):
	velocity.x = (velocity.x*0.99) * delta
	get_input()
	move_and_slide(velocity, Vector2.UP)
	if is_on_floor(): # stops the player from snapping down if they havent jumped in a while
		velocity.y = 0
	elif is_on_ceiling():
		velocity.y = 1
	else:
		velocity.y += gravity * delta




func _on_Node2D_initial_world_generated():
	velocity.y = 10000
