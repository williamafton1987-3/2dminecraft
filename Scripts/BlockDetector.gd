extends RayCast2D

const offset_dist = 1
var break_block_selected: Vector2 = Vector2()
var place_block_selected: Vector2 = Vector2()
var point: Vector2 = Vector2()
onready var selector: Sprite = $"../../Selected"
onready var map: TileMap = $"../../Map"
onready var player: KinematicBody2D = $".."

func is_valid_place_spot(spot: Vector2) -> bool:
	if map.get_cellv(spot) != Enum.block.AIR:
		return false
	var nearby_blocks_allowed := false
	var overlaps_player := false
	for offset in Global.dirs:
		var new_spot: Vector2 = spot + offset
		if not map.get_cellv(new_spot) in [-1, 3]:
			nearby_blocks_allowed = true
			break
	
	var world_spot := map.map_to_world(spot)
	var player_rect = player.get_rect2
	var block_rect := Rect2(world_spot, Vector2(16, 16))
	if player_rect.intersects(block_rect):
		overlaps_player = true
	
	print(nearby_blocks_allowed, overlaps_player)
	return nearby_blocks_allowed and not(overlaps_player)


func set_indicator(normal: Vector2):
	match normal:
		Vector2.ZERO:
			selector.frame = 0
		Vector2.DOWN:
			selector.frame = 1
		Vector2.UP:
			selector.frame = 2
		Vector2.RIGHT:
			selector.frame = 3
		Vector2.LEFT:
			selector.frame = 4

func _unhandled_input(event):
	if event.is_action_pressed("damage"):
		print("setcell %s" % break_block_selected)
		map.set_cellv(break_block_selected, Enum.block.AIR)
	if event.is_action_pressed("use"):
		if is_valid_place_spot(place_block_selected):
			map.set_cellv(place_block_selected, Enum.block.STONE)

func _physics_process(_delta):
	var cast_pos = get_local_mouse_position().limit_length(64.0)
	cast_to = cast_pos
	var place_point: Vector2 = get_collision_normal() + get_collision_point()
	var break_point: Vector2 = (get_collision_normal() * -1) + get_collision_point()
	if is_colliding():
		set_indicator(get_collision_normal())
		place_block_selected = map.world_to_map(place_point)
		break_block_selected = map.world_to_map(break_point)
	else:
		set_indicator(Vector2.ZERO)
		break_block_selected = map.world_to_map(to_global(cast_to))
		place_block_selected = map.world_to_map(to_global(cast_to))
	selector.position = map.map_to_world(break_block_selected)
	
	
	
