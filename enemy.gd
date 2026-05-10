class_name Enemy
extends CharacterBody2D

@export var initial_direction: int = -1 # 1 for right, -1 for left

const SPEED = 40.0
const JUMP_VELOCITY = -400.0

var is_dead = false
var is_awake = false
var is_idle = false
var direction = -1 # 1 for right, -1 for left


func _ready() -> void:
	direction = initial_direction
	$RayCast2D.target_position.x = abs($RayCast2D.target_position.x) * direction
	$AnimatedSprite2D.flip_h = direction == -1

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Move left or right
	if is_awake and not is_idle:
		velocity.x = direction * SPEED
		$AnimatedSprite2D.play("default")

	if is_on_floor() and not $RayCast2D.is_colliding() and not is_idle:
		# print("Stopping to turn around")
		# print("Raycast x position: ", $RayCast2D.target_position.x)
		# print("Direction: ", direction)

		is_idle = true
		velocity.x = 0
		self.direction *= -1
		$RayCast2D.target_position.x = abs($RayCast2D.target_position.x) * direction

		var timer = Timer.new()
		timer.wait_time = 1
		timer.one_shot = true
		add_child(timer)
		timer.start()

		await timer.timeout
		is_idle = false
		$AnimatedSprite2D.flip_h = direction == -1
		

	
	move_and_slide()


func die() -> void:
	# Disable collisions and movement
	set_collision_layer(0)

	self.is_dead = true
	$AnimatedSprite2D.modulate = Color(0.7, 0.7, 0.7, 0.9)

	# Play death animation, then queue free.
	$AnimatedSprite2D.play("damage")
	await $AnimatedSprite2D.animation_finished
	queue_free()


func _on_screen_entered() -> void:
	print("entered screen")

	# $AnimatedSprite2D.modulate = Color(1, 1, 1, 0)

	# Make it have the spawn animation on the first frame
	$AnimatedSprite2D.animation = "spawn"
	$AnimatedSprite2D.pause()

	# create virtual timer to make visible, play one-shot spawn animation, and then play the normal idle animation
	var timer = Timer.new()
	timer.wait_time = 0.3
	timer.one_shot = true
	add_child(timer)
	timer.start()

	await timer.timeout

	# $AnimatedSprite2D.modulate = Color(1, 1, 1, 1)
	$AnimatedSprite2D.play("spawn")

	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("default")
	self.is_awake = true
