extends Node2D

@export var bullet_scene: PackedScene
## Used instead of the normal bullet while the gun has an element.
@export var element_bullet_scene: PackedScene
## The guns in upgrade order. The player starts with the first one.
@export var weapons: Array[Resource] = []

@onready var gun: AnimatedSprite2D = $AnimatedSprite2D
# Child of the sprite, so it flips together with it
@onready var muzzle = $AnimatedSprite2D/Muzzle
@onready var flash: AnimatedSprite2D = $AnimatedSprite2D/Muzzle/Flash
@onready var shoot_sound: AudioStreamPlayer = $ShootSound
@onready var element_sound: AudioStreamPlayer = $ElementSound

var weapon
var weaponIndex = 0
var fireRate = 0.2
var shootTimer = 0.0
# The element from the last pickup, or null for normal bullets
var element: Element
var elementTimer = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	equip(0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var mousePos = get_global_mouse_position()
	
	# Keep the gun upright when aiming left
	gun.scale.y = -1.0 if mousePos.x < get_parent().global_position.x else 1.0
	
	if element and element.duration > 0:
		elementTimer -= delta
		if elementTimer <= 0:
			set_element(null)
	
	shootTimer -= delta
	
	if Input.is_action_pressed("shoot") and shootTimer <= 0:
		shoot()
		shootTimer = fireRate


func equip(index: int) -> void:
	weaponIndex = index
	weapon = weapons[index]
	
	gun.sprite_frames = weapon.sprite_frames
	gun.offset = weapon.sprite_offset
	muzzle.position = weapon.muzzle_position
	shoot_sound.stream = weapon.shoot_sound
	update_flash()
	update_element_sound()
	set_fire_rate(weapon.fire_rate)
	gun.play("idle")


# Gives the gun an element until its time runs out. The element stays when the gun is upgraded.
# Picking up another one replaces it and starts the time again. null goes back to normal bullets.
func set_element(new_element: Element) -> void:
	element = new_element
	elementTimer = element.duration if element else 0.0
	update_flash()
	update_element_sound()


# Start of the element's animation names for this gun, such as "pistol"
func element_gun_name() -> String:
	return weapon.name.to_lower()


func has_element_shots() -> bool:
	return element != null and element.frames.has_animation(element_gun_name() + "_shot")


func update_flash() -> void:
	flash.hide()
	flash.stop()
	if has_element_shots():
		flash.sprite_frames = element.frames
		flash.animation = element_gun_name() + "_flash"
	else:
		flash.sprite_frames = weapon.muzzle_flash
		flash.animation = "default"
	# Start the flash at the muzzle instead of centering it there
	flash.offset.x = flash.sprite_frames.get_frame_texture(flash.animation, 0).get_width() / 2.0


# The same element sounds heavier on a big gun and lighter on a small one
func update_element_sound() -> void:
	if has_element_shots():
		element_sound.stream = element.shoot_sound
		element_sound.pitch_scale = weapon.element_pitch
		element_sound.volume_db = weapon.element_volume_db


# Switches to the next gun. Returns false when the player already has the last one.
func upgrade() -> bool:
	if weaponIndex + 1 >= weapons.size():
		return false
	equip(weaponIndex + 1)
	return true


func set_fire_rate(seconds: float) -> void:
	fireRate = seconds
	# Speed the shoot animation up on fast guns, so it still finishes between shots
	var frames = gun.sprite_frames
	var shoot_time = frames.get_frame_count("shoot") / frames.get_animation_speed("shoot")
	gun.speed_scale = maxf(1.0, shoot_time / fireRate)


func shoot():
	# stop() first so a new shot restarts the animation from its first frame
	gun.stop()
	gun.play("shoot")
	if has_element_shots():
		element_sound.play()
	else:
		shoot_sound.play()
	flash.show()
	flash.stop()
	flash.play()

	var direction = aim_direction()
	var start = bullet_start()
	
	for i in weapon.bullets_per_shot:
		var angle = randf_range(-0.5, 0.5)
		if weapon.bullets_per_shot > 1:
			angle = float(i) / (weapon.bullets_per_shot - 1) - 0.5
		
		var bullet
		if has_element_shots():
			bullet = element_bullet_scene.instantiate()
			bullet.element = element
			bullet.gun_name = element_gun_name()
			bullet.damage = weapon.damage + element.bonus_damage
		else:
			bullet = bullet_scene.instantiate()
			bullet.damage = weapon.damage
			bullet.texture = weapon.bullet_texture
		bullet.global_position = start
		bullet.direction = direction.rotated(deg_to_rad(weapon.spread * angle))
		bullet.speed = weapon.bullet_speed
		get_tree().current_scene.add_child(bullet)


# From the muzzle to the mouse. When the mouse is closer than the muzzle, aim at a point
# further along the barrel instead, or the long guns would shoot backwards.
func aim_direction() -> Vector2:
	var pivot = get_parent().global_position
	var to_mouse = get_global_mouse_position() - pivot
	var min_distance = pivot.distance_to(muzzle.global_position) + 100.0
	var target = pivot + to_mouse.normalized() * maxf(to_mouse.length(), min_distance)
	return muzzle.global_position.direction_to(target)


# Normally the muzzle. When a slime stands between the player and the muzzle, start at the slime,
# or the bullets of the long guns would appear behind it and miss.
func bullet_start() -> Vector2:
	var query = PhysicsRayQueryParameters2D.create(get_parent().global_position, muzzle.global_position)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.hit_from_inside = true
	
	var hit = get_world_2d().direct_space_state.intersect_ray(query)
	while hit:
		if hit.collider.get_parent().is_in_group("enemies"):
			return hit.position
		# something else, such as another bullet: look past it
		query.exclude = query.exclude + [hit.rid]
		hit = get_world_2d().direct_space_state.intersect_ray(query)
	return muzzle.global_position


func _on_gun_animation_finished() -> void:
	gun.play("idle")
