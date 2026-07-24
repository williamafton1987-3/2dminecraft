class_name Chunk
extends Node2D
 
var height = 100
var width = 16
var map: TileMap

func _init(Map: TileMap):
	map = Map

func generate(mapseed: int, chunk_coordinate):
	var chunk_start = chunk_coordinate * 16
	var chunk_end = chunk_start + width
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
		Noise.period = 45
		Noise.persistence = 0.5
		seedoffset += mapseed
	for x in range(chunk_start, chunk_end):
		var final_noise = (
				noise[0].get_noise_1d(x) + \
				noise[1].get_noise_1d(x / 15.0) + \
				noise[2].get_noise_1d(x * 2.0)
			) / 3.0
		var surface_height = floor((height / 2.0) + (final_noise * 20))
		for y in range(surface_height, height):
			if y == surface_height:
				map.set_cell(x, y, Enum.block.GRASS)
			elif y <= surface_height + 3:
				map.set_cell(x, y, Enum.block.DIRT)
			else:
				map.set_cell(x, y, Enum.block.STONE)
		
