extends RayCast2D

const offset = 1
var currentblocksel = Vector2()
var point: Vector2
onready var selector:Sprite = $"../../../Selected"
onready var map:TileMap = $"../.."

func _unhandled_input(event):
	if event.is_action_pressed("damage"):
		print("setcell %s" % currentblocksel)
		map.set_cellv(currentblocksel, Enum.block.AIR)
	if event.is_action_pressed("use"):
		if map.get_cellv(currentblocksel) == Enum.block.AIR:
			map.set_cellv(currentblocksel, Enum.block.STONE)

func _physics_process(_delta):
	var cast_pos = get_local_mouse_position().limit_length(64.0)
	cast_to = cast_pos
	point = get_collision_point() + (get_local_mouse_position().normalized() * offset)
	if is_colliding():
		currentblocksel = map.world_to_map(point)
	else:
		currentblocksel = map.world_to_map(to_global(cast_to))
	selector.position = map.map_to_world(currentblocksel)
	
	
