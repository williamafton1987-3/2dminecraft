extends Node

# signals
signal initial_world_generated(player, newworld)

# exports
export var world_name: String = "Test World"
export var world_seed: int
export var world_exists = false

# script references
var fs = FileSaver.new(world_name)


# variables
var is_new_world: bool = false
var world_dir: String = "user://%s" % world_name
var current_player_chunk: int
var loaded_chunks: Array = []

# nodes
onready var gameloop = $GameLoop
onready var map = $Map
onready var savetimer = $SaveTimer
onready var player = $Player

func _ready():
	randomize()
	var dir: Directory = Directory.new()
	if not dir.dir_exists(world_dir):
		print("world doesnt exist, writing new files")
		dir.make_dir(world_dir)
		
		print(fs.set_value("world_seed", randi()))
		fs.set_value("generated_chunks", [])
		save_world()
		is_new_world = true
		print(is_new_world)
	else:
		world_exists = true
		print(world_dir)
		print("world already exists, reading from files")
		world_seed = fs.get_value("world_seed")
		
	# generate chunks
	print("Generating initial chunks")
	var current_chunks_generated: Array = fs.get_value("generated_chunks")
	for x in range(-3, 3):
		var c: Chunk = Chunk.new(x, $Map, world_name)
		loaded_chunks.append(c)
		if ! c in current_chunks_generated:
			c.generate(fs.get_value("world_seed"))
			current_chunks_generated.append(x)
			fs.set_value("generated_chunks", current_chunks_generated)
		else:
			c.generate(fs.get_value("world_seed"))
		print("finished chunk %s" % x)
	emit_signal("initial_world_generated", fs.get_value("player"), is_new_world)
	
func get_player_chunk() -> int:
	return int(floor(map.world_to_map(player.position).x / 16))

var last_player_pos: Vector2
func _physics_process(_delta):
	var player_pos: Vector2 = player.global_position
	if last_player_pos != player_pos:
		current_player_chunk = get_player_chunk()
		for i in range(loaded_chunks.size() -1 , 0, -1):
			if abs(loaded_chunks[i].chunk_coordinate - current_player_chunk) > 3:
				loaded_chunks[i].unload()
				loaded_chunks.pop_at(i).queue_free()
		for cx in range(current_player_chunk - 3, current_player_chunk + 3):
			var chunk_exists: bool = is_chunk_loaded(cx)
			
			if not chunk_exists:
				var c: Chunk = Chunk.new(cx, $Map, world_name)
				c.generate(world_seed)
				loaded_chunks.append(c)
		last_player_pos = player_pos

func save_world() -> void:
	fs.set_value("player",
		{
			"player_pos": player.position,
			"player_health": player.player_health,
			"player_velocity": player.velocity
		}
	)
	for chunk in loaded_chunks:
		chunk.save()

func _on_SaveTimer_timeout():
	save_world()
	savetimer.start()

func _notification(what):
	if what == NOTIFICATION_WM_QUIT_REQUEST:
		save_world()

func is_chunk_loaded(cx) -> bool:
	for chunk in loaded_chunks:
		if cx == chunk.chunk_coordinate:
			return true
	return false


func _on_GameLoop_timeout():
	for chunk in loaded_chunks:
		chunk.tick(4)
	gameloop.start()


func _on_Game_initial_world_generated(_2, _1):
	gameloop.start()
