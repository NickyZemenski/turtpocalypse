extends Node

# Slimes sometimes leave an element behind when they die.
# Any node with a "killed" signal counts, including slimes spawned mid-game.

@export var pickup_scene: PackedScene
## One of these is picked at random for each drop.
@export var elements: Array[Element] = []
## How often a killed slime drops an element (guess). 0 is never, 1 is always.
@export_range(0.0, 1.0, 0.01) var drop_chance := 0.12


func _ready() -> void:
	# Slimes already placed in the scene
	for node in get_parent().find_children("*", "", true, false):
		_watch_for_kill(node)
	# Slimes added later
	get_tree().node_added.connect(_watch_for_kill)


func _watch_for_kill(node: Node) -> void:
	if node.has_signal("killed"):
		node.connect("killed", _on_enemy_killed.bind(node))


func _on_enemy_killed(enemy: Node2D) -> void:
	if elements.is_empty() or randf() >= drop_chance:
		return
	
	var pickup = pickup_scene.instantiate()
	pickup.element = elements.pick_random()
	pickup.position = enemy.position
	# Deferred because this runs inside a physics callback
	get_parent().add_child.call_deferred(pickup)
