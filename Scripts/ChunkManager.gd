extends Node

var current_player_chunk: int = 0
signal initial_world_generated
export var world_name: String = "Test World"
export var world_seed: int
onready var map = $Map
onready var player = $Map/Player

func _ready():
	randomize()
	world_seed = randi()
	print("Generating initial chunks")
	for x in range(-5, 5):
		var c = Chunk.new($Map)
		c.generate(world_seed, x)
		print("finished chunk %s" % x)
	emit_signal("initial_world_generated")
		
		
func get_player_chunk():
	return floor(map.world_to_map(player.position).x / 16)

var last_player_pos: Vector2
func _physics_process(_delta):
	var player_pos: Vector2 = player.global_position
	if last_player_pos != player_pos:
		current_player_chunk = get_player_chunk()
		
