class_name Chunk
extends Node2D
 
const dirs = Global.dirs
var rng = Global.rng
var height = 100
var width = 16
var map: TileMap
var world_name: String
export var chunk_coordinate: int

func _init(chunkcoordinate: int, Map: TileMap, World_Name: String):
	map = Map
	chunk_coordinate = chunkcoordinate
	world_name = World_Name

func generate(mapseed: int) -> void:
	var chunk_start: int = chunk_coordinate * 16
	var chunk_end: int = chunk_start + width
	print(ResourceLoader.exists("%s.tres" % chunk_coordinate))
	if ResourceLoader.exists("user://%s" % world_name.plus_file("%s.tres" % chunk_coordinate)):
		print("generate %s" % chunk_coordinate)
		var chunk_data = ResourceLoader.load("user://%s" % world_name .plus_file("%s.tres" % chunk_coordinate))
		for x in range(chunk_start, chunk_end):
			var collumn: PoolIntArray = chunk_data.blocks.get(x)
			for y in range(height):
				var block_id = collumn[y]
				map.set_cell(x, y, block_id)
	else:
		var noise = [
			OpenSimplexNoise.new(),
			OpenSimplexNoise.new(),
			OpenSimplexNoise.new(),
			]
		var seedoffset := 0
		for n in noise:
			var Noise: OpenSimplexNoise = n
			Noise.seed = mapseed + seedoffset
			Noise.octaves = 4
			Noise.period = 40
			Noise.persistence = 0.5
			seedoffset += mapseed
		for x in range(chunk_start, chunk_end):
			var final_noise = (
				(
					noise[0].get_noise_1d(x) +
					noise[1].get_noise_1d(x / 15.0) +
					noise[2].get_noise_1d(x * 2.0)
				) / 3.0)
			
			var surface_height = floor((height / 2.0) + (final_noise * 20))
			for y in range(surface_height, height):
				var block_type: int
				if y == surface_height:
					block_type = Enum.block.GRASS
				elif y <= surface_height + 3:
					block_type = Enum.block.DIRT
				elif y == height:
					block_type = Enum.block.BEDROCK
				else:
					block_type = Enum.block.STONE
				map.set_cell(x, y, block_type)
		
func save():
	print("unloaded chunk %s" % chunk_coordinate)
	var chunk_blocks: Dictionary = {}
	var chunk_start = chunk_coordinate * 16
	var chunk_end = chunk_start + width
	
	for x in range(chunk_start, chunk_end):
		chunk_blocks[x] = PoolIntArray()
		var collumn: PoolIntArray = chunk_blocks[x]
		for y in range(height):
			collumn.resize(collumn.size() + 1)
			collumn.set(y, map.get_cell(x, y))
		chunk_blocks[x] = collumn
	
	var cs := ChunkSave.new()
	cs.blocks = chunk_blocks
	ResourceSaver.save("user://".plus_file(world_name).plus_file("%s.tres" % chunk_coordinate), cs)

func unload():
	save()
	print("unloaded chunk %s" % chunk_coordinate)
	var chunk_start = chunk_coordinate * 16
	var chunk_end = chunk_start + width
	for x in range(chunk_start, chunk_end):
		for y in range(height):
			map.set_cell(x, y, Enum.block.AIR)


func get_surrounding_blocks(block_origin: Vector2, dist: int = 1) -> Reference:
	var surrounding_blocks = SurroundingBlocks.new()
	for dir in dirs:
		for i in range(dist):
			var block_vector = block_origin + (dir * i)
			surrounding_blocks.blocks.append(map.get_cellv(block_vector))
			surrounding_blocks.blocks_dict[dir * i] = map.get_cellv(block_vector)
	return surrounding_blocks

func tick_block(block_pos: Vector2) -> void:
	var block_id = map.get_cellv(block_pos)
	match block_id:
		Enum.block.AIR:
			pass
		Enum.block.BEDROCK:
			pass
		Enum.block.GRASS:
			pass
		Enum.block.STONE:
			pass
		Enum.block.DIRT:
			var surrounding_blocks: SurroundingBlocks = get_surrounding_blocks(block_pos, 4)
			var nearby_blocks = surrounding_blocks.blocks
			var nearby_blocks_dict = surrounding_blocks.blocks_dict
			if Enum.block.GRASS in nearby_blocks:
				if nearby_blocks_dict[Vector2.UP] == Enum.block.AIR:
					map.set_cellv(block_pos, Enum.block.GRASS)

func tick(tick_amt: int = 3):
	var chunk_start = chunk_coordinate * 16
	var chunk_end = chunk_start + width
	for _i in range(tick_amt):
		var block_pos = Vector2(rng.randi_range(chunk_start, chunk_end), rng.randi_range(0, height))
		tick_block(block_pos)
