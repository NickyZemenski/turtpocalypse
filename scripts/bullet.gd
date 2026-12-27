extends Area2D

var direction = Vector2.ZERO
var speed = 800.0
var damage = 1

func _physics_process(delta):
	global_position += direction * speed * delta


func _on_area_entered(area: Area2D) -> void:
	# one bullet only hits one enemy
	if is_queued_for_deletion():
		return
	
	var enemy = area.get_parent()
	if enemy.is_in_group("enemies"):
		enemy.take_dmg(damage)
		queue_free()


# remove bullets that missed
func _on_screen_exited() -> void:
	queue_free()
