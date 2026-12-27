extends Node

# Spawns slimes just outside the screen, faster and faster until the timer runs out.
# The numbers below are first guesses, not playtested. Tune them in the Inspector
# by selecting the EnemySpawner node in MainGame.tscn.

@export var enemy_scene: PackedScene = preload("res://scene/Enemy.tscn")
## Seconds between slimes at the start of the round (guess).
@export var start_interval := 2.5
## Seconds between slimes at the end of the round (guess). Lower is harder.
@export var end_interval := 0.6
## How far outside the visible screen slimes appear, in pixels (guess).
@export var spawn_margin := 60.0

@onready var player = $"../Player"
@onready var timer = $"../Timer"

var spawnTimer = 0.0

func _ready() -> void:
	spawnTimer = start_interval

func _process(delta: float) -> void:
	spawnTimer -= delta
	if spawnTimer <= 0:
		spawn_enemy()
		spawnTimer = current_interval()

# Goes from start_interval to end_interval as the round timer runs down.
func current_interval() -> float:
	var progress = 1.0 - timer.time_left / timer.wait_time
	return lerpf(start_interval, end_interval, progress)

func spawn_enemy() -> void:
	var enemy = enemy_scene.instantiate()
	# enemy.gd looks for the player at "../Player", so slimes must be siblings of the player
	enemy.position = pick_spawn_position()
	get_parent().add_child(enemy)

# A random direction from the player, just past the edge of the screen.
func pick_spawn_position() -> Vector2:
	var direction = Vector2.RIGHT.rotated(randf() * TAU)
	var camera_zoom = get_viewport().get_camera_2d().zoom
	var half_screen = get_viewport().get_visible_rect().size / camera_zoom / 2.0 + Vector2.ONE * spawn_margin
	var distance = minf(
		half_screen.x / maxf(absf(direction.x), 0.001),
		half_screen.y / maxf(absf(direction.y), 0.001)
	)
	return player.global_position + direction * distance
