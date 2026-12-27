extends CharacterBody2D

signal killed


@onready var player =$"../Player"
@onready var sprite = $Character

@export var separationStrength := 50.0

var speed :float = 150
var hp = 3
var isMoving = true
var moveDelay = 0.0

#add knockback variables
var knockbackDir = Vector2.ZERO
var knockbackTime = 0.0
var knockbackSpeed = 400.0


var launchSpeed :float = 415
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("enemies")
	
	# visual jitter to visually differentiate when clumped together
	sprite.position += Vector2(randf_range(-8, 8), randf_range(-8, 8))
	z_index = randi() % 3

func _physics_process(delta):
	if knockbackTime > 0:
		global_position += knockbackDir * knockbackSpeed * delta
		knockbackTime -= delta
		
		if knockbackTime <= 0:
			moveDelay = 0.2
			
		return
	if moveDelay > 0:
		moveDelay -= delta
		if moveDelay <= 0:
			isMoving = true
		return
		
	if isMoving:
		var direction = global_position.direction_to(player.global_position)
		global_position += direction * speed * delta
		
	move_and_slide()

func applyKnockback(from_position: Vector2):
	knockbackDir = (global_position - from_position).normalized()
	knockbackTime = 0.25    
	isMoving = false

func take_dmg(amount: int) -> void:
	# already dead, waiting to be removed
	if hp <= 0:
		return
	
	hp -= amount
	
	if hp <= 0:
		killed.emit()
		queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#if isMoving:
		#_MoveTowards(player, delta)

#func _MoveTowards(target,delta)->void:
	#if (position != target.position):
		#var direction: Vector2 = global_position.direction_to(target.global_position)
		#global_position += direction * speed * delta
#func _MoveTowardsTwo(target,delta)->void:
	#if (position != target.position):
		#position = position.lerp(target.position, speed* delta)
		
#func _MoveTowardsThree(target,delta)->void:
	#if (position != target.position):
	#pass
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	
	get_tree().call_group("enemies", "applyKnockback", player.global_position)
	
	if body.has_method("take_dmg"):
		body.take_dmg(1)
