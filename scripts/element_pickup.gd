extends Area2D

# An element lying on the ground. It stays there until the player walks over it.

@onready var icon = $Icon

var element: Element
var age = 0.0


func _ready() -> void:
	icon.sprite_frames = element.frames
	icon.play("icon")


func _process(delta: float) -> void:
	age += delta
	# float up and down
	icon.position.y = sin(age * 4.0) * 5.0


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("pick_up_element"):
		body.pick_up_element(element)
		queue_free()
