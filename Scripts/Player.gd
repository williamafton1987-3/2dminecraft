extends KinematicBody2D

enum gamemode {
	survival,
	creative,
	spectator
}
const max_player_health = 20
var sprinting = false
var velocity = Vector2()
var world_generated: bool = false
var can_jump = false
var moved_to_floor: bool = false
var jumpdelay = 0
var get_rect2: Rect2 setget , getrect
export var player_health: int = max_player_health
export var coyote_time: float
export var speed = 100
export var jumppower = 100
export var gravity = 200
onready var hud = $"../CanvasLayer/HUD"
onready var map = $"../Map"

func getrect():
	return Rect2( global_position + get_rect2.position, get_rect2.size )

func _ready():
	for child in get_children():
		if child is CollisionShape2D && child.shape is RectangleShape2D:
			get_rect2 = Rect2(child.position - child.shape.extents, child.shape.extents * 2)
			

func get_input():
	if Input.is_action_pressed("move right"):
		velocity.x += speed
	if Input.is_action_pressed("move_left"):
		velocity.x -= speed
#	if Input.is_action_pressed("move_down"):
#		velocity.y += speed
	if Input.is_action_pressed("move_up") and (is_on_floor() or coyote_time != 0.0) and jumpdelay < 0:
		velocity.y = 0 - jumppower
		jumpdelay = 0.1
	if Input.is_action_just_pressed("debug"):
		print(position)

func _process(delta):
	coyote_time = clamp(coyote_time - delta, 0.0, 0.05)
	jumpdelay -= delta


func _physics_process(delta):
	velocity.x = 0
	get_input()
	if velocity.y > 1000 and velocity.y <= 5000:
		player_health = 0
	move_and_slide(velocity, Vector2.UP)
	if is_on_floor(): # stops the player from snapping down if they havent jumped in a while
		velocity.y = 0
		coyote_time = 0.05
	elif is_on_ceiling():
		velocity.y = 1
	else:
		velocity.y += gravity * delta




func _on_Game_initial_world_generated(player_data, is_new_world: bool):
	print("loaded player")
	print(player_data)
	if $"..".world_exists:
		print("world exists")
		position = player_data["player_pos"]
		player_health = player_data["player_health"]
		velocity = player_data["player_velocity"]
	print(is_new_world)
	if is_new_world:
		print("new world")
		velocity.y = 10000
	world_generated = true
	
