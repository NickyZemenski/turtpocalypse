extends Node

# Gives XP for every slime kill, fills the XP bar and levels the player up.
# Any node with a "killed" signal counts, including slimes spawned mid-game.

signal leveled_up(new_level)

# Tune these in the Inspector: open MainGame.tscn and click XPSystem.
@export var xp_per_kill := 10
@export var xp_for_first_level := 30
# Extra XP needed for each level after the first
@export var extra_xp_per_level := 20

# Level-up reward (a placeholder guess): the gun fires faster.
# 0.9 means 10% less time between shots per level.
@export var fire_rate_multiplier := 0.9
# The time between shots never goes below this
@export var min_fire_rate := 0.08

@onready var xp_bar: ProgressBar = $"../HUD/VBoxContainer/HBoxContainer2/XPBar"
@onready var xp_label: Label = $"../HUD/VBoxContainer/HBoxContainer2/XPLabel"
@onready var gun = $"../Player/gunPivot/Gun"

@onready var gun_sprite: AnimatedSprite2D = gun.get_node("AnimatedSprite2D")
@onready var start_fire_rate: float = gun.fireRate

var level := 1
var xp := 0


func _ready() -> void:
	# Slimes already placed in the scene
	for node in get_parent().find_children("*", "", true, false):
		_watch_for_kill(node)
	# Slimes added later
	get_tree().node_added.connect(_watch_for_kill)
	update_bar()


func _watch_for_kill(node: Node) -> void:
	if node.has_signal("killed") and not node.is_connected("killed", _on_enemy_killed):
		node.connect("killed", _on_enemy_killed)


func _on_enemy_killed() -> void:
	add_xp(xp_per_kill)


func xp_needed() -> int:
	return maxi(1, xp_for_first_level + extra_xp_per_level * (level - 1))


func add_xp(amount: int) -> void:
	xp += amount
	# Leftover XP carries over to the next level
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		apply_reward()
		leveled_up.emit(level)
	update_bar()


func apply_reward() -> void:
	gun.fireRate = maxf(min_fire_rate, gun.fireRate * fire_rate_multiplier)
	# Speed the shoot animation up to match, so it still finishes between shots
	gun_sprite.speed_scale = start_fire_rate / gun.fireRate


func update_bar() -> void:
	xp_bar.max_value = xp_needed()
	xp_bar.value = xp
	xp_label.text = "Lv %d" % level
