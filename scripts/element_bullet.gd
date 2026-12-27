extends "res://scripts/bullet.gd"

# A bullet with the look of an element: an animated shot with a trail, and a burst when it hits.

## How far the tip of the shot is ahead of the bullet's own position, in pixels.
@export var tip := 12.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var element: Element
# Start of the animation names, such as "pistol"
var gun_name = ""
var length = 0.0
var travelled = 0.0


func _ready() -> void:
	rotation = direction.angle()
	sprite.sprite_frames = element.frames
	sprite.play(gun_name + "_shot")
	length = element.frames.get_frame_texture(gun_name + "_shot", 0).get_width()
	# Put the tip at the front, so that the trail follows behind
	sprite.position.x = tip
	sprite.offset.x = -length / 2.0
	stretch_trail()


func _physics_process(delta):
	super(delta)
	travelled += speed * delta
	stretch_trail()


# The trail grows out of the muzzle, so it does not start inside the gun
func stretch_trail() -> void:
	sprite.scale.x = clampf((travelled + tip) / length, 0.0, 1.0)


func show_hit() -> void:
	var hit = hit_scene.instantiate()
	hit.sprite_frames = element.frames
	hit.animation = gun_name + "_hit"
	hit.autoplay = gun_name + "_hit"
	hit.position = position + direction * tip
	get_parent().add_child.call_deferred(hit)
