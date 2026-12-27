extends Area2D

var direction = Vector2.ZERO
var speed = 800.0
var damage = 1
var texture: Texture2D

@export var hit_scene: PackedScene


func _ready() -> void:
	rotation = direction.angle()
	$Sprite2D.texture = texture
	# Put the back end of the bullet at the muzzle, so it does not start inside the gun
	$Sprite2D.position.x = texture.get_width() / 2.0
	$CollisionShape2D.position.x = $Sprite2D.position.x


func _physics_process(delta):
	global_position += direction * speed * delta


func _on_area_entered(area: Area2D) -> void:
	# one bullet only hits one enemy
	if is_queued_for_deletion():
		return
	
	var enemy = area.get_parent()
	if enemy.is_in_group("enemies"):
		enemy.take_dmg(damage)
		show_hit()
		queue_free()


# A small spark at the tip of the bullet. It removes itself when it is done.
func show_hit() -> void:
	var hit = hit_scene.instantiate()
	hit.position = position + direction * texture.get_width()
	get_parent().add_child.call_deferred(hit)


# remove bullets that missed
func _on_screen_exited() -> void:
	queue_free()
