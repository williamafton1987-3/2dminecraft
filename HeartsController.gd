extends Control

const heart_full = preload("res://Textures/ui/heart.png")
const heart_half = preload("res://Textures/ui/heart_half.png")
const heart_background = preload("res://Textures/ui/heart_background.png")
var hearts = []
var last_health = 20
onready var player = $"../../Map/Player"
onready var player_health = player.player_health

func _ready():
	$HealthBar.value = player_health

func _process(_delta):
	player_health = player.player_health
	if last_health != player_health:
		$HealthBar.value = player_health

func _input(event: InputEvent):
	if event.is_action_pressed("debug"):
		player.player_health -= 1
	pass
