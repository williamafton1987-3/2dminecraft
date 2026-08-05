class_name FileSaver
extends Node

var world_dir: String
var world_save: String

func _init(world: String):
	world_dir = "user://" + world
	world_save = world_dir.plus_file("world_save.tres")

func get_value(key):
	var gamedataresource: DataSave
	if not ResourceLoader.exists(world_save):
		gamedataresource = DataSave.new()
		gamedataresource.data = {}
		ResourceSaver.save(world_save, gamedataresource)
	gamedataresource = ResourceLoader.load(world_save)
	
	var gamedata: Dictionary = gamedataresource.data
	return gamedata.get(key)

func set_value(key, value) -> void:
	var newresource: DataSave = DataSave.new()
	var gamedataresource: DataSave
	if ResourceLoader.exists(world_save):
		gamedataresource = ResourceLoader.load(world_save)
	else:
		gamedataresource = DataSave.new()
	var gamedata = gamedataresource.data
	gamedata[key] = value
	newresource.data = gamedata
	ResourceSaver.save(world_save, newresource)
	return
