extends Node


const dirs := [
	Vector2.UP,
	Vector2.DOWN,
	Vector2.RIGHT,
	Vector2.LEFT,
	Vector2(1, 1),
	Vector2(1, -1),
	Vector2(-1, 1),
	Vector2(-1, -1),
]
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
func set_rng(Seed):
	rng.seed = Seed
