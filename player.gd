extends CharacterBody2D

@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0

var friction = 1.0
var is_invincible = false
var is_rolling = false
var is_dead = false

func _physics_process(delta: float) -> void:
	set_friction()

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead:
		velocity.x = 0
		move_and_slide()

		return

	handle_collisions()
	
	handle_movement_input(delta)

	play_movement_animation()

	move_and_slide()

## - Player reduces health [br]
## - becomes invincible for a short time [br]
## - Plays a hurt animation and sound when taking damage. [br]
## - If health reaches 0, the player dies
func hurt() -> void:
	if self.is_invincible:
		return

	play_animation_once("hurt")
	get_parent().reduce_health(1)
	self.is_invincible = true

	# Virtual audio Player, make it play the hurt sound, and queue free after it's done.
	var audio_player = AudioStreamPlayer2D.new()
	audio_player.stream = preload("res://sounds/hurt.wav")
	get_parent().add_child(audio_player)
	audio_player.play()
	audio_player.connect("finished", func():
		audio_player.queue_free())

	# After being hurt, if health is 0 or less, die.
	if get_parent().health <= 0:
		die()
		return

	# Create virtual timer to blink the sprite while invincible... repeatable, every 0.1 seconds
	var blink_timer = Timer.new()
	blink_timer.wait_time = 0.1
	blink_timer.one_shot = false
	add_child(blink_timer)
	blink_timer.start()

	# On each timer timeout, toggle sprite modulate between normal and a slightly transparent gray to create a blinking effect.
	blink_timer.connect("timeout", func():
		$AnimatedSprite2D.modulate = Color(0.7, 0.7, 0.7, 0.9) if $AnimatedSprite2D.modulate.a == 1 else Color(1, 1, 1, 1))

	# After 1 second, make the player vulnerable again, stop blinking, and reset sprite modulate to normal.
	await get_tree().create_timer(1.0).timeout
	self.is_invincible = false
	blink_timer.stop()
	blink_timer.queue_free()
	$AnimatedSprite2D.modulate = Color(1, 1, 1, 1)

	
func die() -> void:
	if is_dead:
		return

	is_dead = true
	set_collision_layer(0) # Disable collisions
	# freeze all enemies (parent's "enemies" group)
	get_tree().call_group("enemies", "set_collision_layer", 0)

	await play_animation_once("die")

	await $AnimatedSprite2D.animation_finished

	# Virtual timer to wait 0.5 seconds before showing game over screen.
	await get_tree().create_timer(0.5).timeout

	# Show game over screen (call parent's show_game_over())
	get_parent().show_game_over()


func play_animation_once(animation_name: String, should_wait: bool = true) -> bool:
	if should_wait:
		var current_animation = $AnimatedSprite2D.animation
		var current_animation_loops = $AnimatedSprite2D.sprite_frames.get_animation_loop(current_animation)
		var is_currently_playing = $AnimatedSprite2D.is_playing()

		if is_currently_playing and current_animation != animation_name and not current_animation_loops:
			# Wait for the current animation to finish before playing the new one.
			await $AnimatedSprite2D.animation_finished

	$AnimatedSprite2D.play(animation_name)

	# If the animation loops, wait for it to loop once, otherwise let it finish.
	var sprite_frames: SpriteFrames = $AnimatedSprite2D.sprite_frames
	if sprite_frames.get_animation_loop(animation_name):
		await $AnimatedSprite2D.animation_looped
		$AnimatedSprite2D.stop()
		
	return true

func set_friction() -> void:
	if is_on_floor():
		if floor_is_ice():
			self.friction = 0.45
		else:
			self.friction = 1.0
	else:
		var next_floor_tile = get_next_floor_tile(10)
		if floor_is_ice(next_floor_tile):
			self.friction = 0.45
		else:
			self.friction = self.friction

func handle_movement_input(delta: float) -> void:
	var seconds_to_max_speed = (1 / self.friction) - 1 # if friction is 1, it takes 0 seconds to reach max speed, if friction is 0.02, it takes 49 seconds to reach max speed.
	var speed_step = delta / seconds_to_max_speed if seconds_to_max_speed > 0 else 1.0

	if Input.is_action_just_pressed("roll") and is_on_floor() and not self.is_rolling:
		self.is_rolling = true
		play_animation_once("roll")

		# Increase speed immediately (like a jump) but with friction
		var roll_direction = -1 if $AnimatedSprite2D.flip_h else 1
		velocity.x = roll_direction * SPEED * 1.5 * self.friction

		await $AnimatedSprite2D.animation_finished
		self.is_rolling = false

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if self.is_rolling:
		return

	var movement_direction := Input.get_axis("move_left", "move_right")
	if movement_direction:
		velocity.x = move_toward(velocity.x, movement_direction * SPEED, SPEED * speed_step)
		if movement_direction > 0:
			$AnimatedSprite2D.flip_h = false
		else:
			$AnimatedSprite2D.flip_h = true
	
	
	if not movement_direction:
		velocity.x = move_toward(velocity.x, 0, SPEED * speed_step)

func play_movement_animation() -> void:
	if $AnimatedSprite2D.animation in ["hurt", "roll", "die"] and $AnimatedSprite2D.is_playing():
		return

	if velocity.x == 0 and velocity.y == 0:
		$AnimatedSprite2D.play("idle")
	elif velocity.y > 0:
		$AnimatedSprite2D.play("fall")
	elif velocity.y < 0:
		$AnimatedSprite2D.play("jump")
	elif velocity.x != 0:
		$AnimatedSprite2D.play("walk")

func handle_collisions() -> void:
	var collision_count = get_slide_collision_count()
	for i in range(collision_count):
		var collision: KinematicCollision2D = get_slide_collision(i)

		if not collision:
			print("Collision is null, skipping.")
			continue

		var collider = collision.get_collider()

		if collider and collider.is_in_group("enemies"):
			# Collision normal is the direction from the collider to the player
			var collision_normal = collision.get_normal()
			var collision_x_direction = - sign(collision_normal.x)

			print("Collided with enemy! Collision normal: " + str(collision_normal))

			# If the collision is vertical downwards, the player stomped the enemy, get enemy and call its die() 
			if collision_normal.y < -0.5:
				var enemy = collider as Enemy

				if enemy.is_dead:
					continue

				enemy.die()
				# Bounce the player up a bit after stomping the enemy.
				velocity.y = JUMP_VELOCITY / 1.5

				# Virtual audio Player, make it play the stomp sound, and queue free after it's done.
				var audio_player = AudioStreamPlayer2D.new()
				audio_player.name = "StompSoundPlayer"
				audio_player.stream = preload("res://sounds/jump.wav") # TODO: change to stomp sound
				get_tree().root.add_child(audio_player)
				audio_player.play()

				await audio_player.finished
				audio_player.queue_free()
			else:
				if not self.is_invincible:
					self.hurt()
					# If the collision is horizontal, knockback the player in the opposite direction of the collision.
					if collision_x_direction == 0:
						collision_x_direction = -1 if $AnimatedSprite2D.flip_h else 1

					# Knockback up and in the opposite direction of the collision.
					velocity.y = JUMP_VELOCITY / 2
					velocity.x = - collision_x_direction * SPEED / 2
					
					# Set friction to 0 (until hitting the ground)
					self.friction = 0.0


# --- HELPER FUNCTIONS ---

func get_player_feet(global: bool = false) -> Vector2:
	var player_pos = global_position if global else position

	var col_shape_relative_pos = $CollisionShape2D.position
	var col_shape_rect = $CollisionShape2D.shape.get_rect()
	var feet_direction = 1 if velocity.x < 0 else -1
	feet_direction = -1 if velocity.x == 0 and $AnimatedSprite2D.flip_h else 1 if velocity.x == 0 else feet_direction
	feet_direction = 0 # Disable horizontal offset for feet position, as it can cause issues when the player is moving fast or on ice.
	var feet_position = player_pos + col_shape_relative_pos + Vector2((col_shape_rect.size.x / 2 + 1) * feet_direction, col_shape_rect.size.y / 2)

	return feet_position

func get_floor_tile() -> TileData:
	if not is_on_floor():
		return null

	# Get floor tile data.

	var tilemap: TileMapLayer = get_parent().get_node("TileMapLayer")
	var player_feet_position: Vector2 = get_player_feet(false)
	player_feet_position.y += 1 # Move a bit down to ensure we are checking the tile below the player.
	var tile_coords: Vector2i = tilemap.local_to_map(tilemap.to_local(player_feet_position))

	var floor_tile = tilemap.get_cell_tile_data(tile_coords)

	return floor_tile

func get_next_floor_tile(max_distance: int = 5) -> TileData:
	# Get floor tile data.
	var tilemap: TileMapLayer = get_parent().get_node("TileMapLayer")
	var player_feet_position: Vector2 = get_player_feet(false)
	player_feet_position.y += 1 # Move a bit down to ensure we are checking the tile below the player.
	var tile_coords: Vector2i = tilemap.local_to_map(tilemap.to_local(player_feet_position))

	for i in range(max_distance):
		var next_tile_coords = tile_coords + Vector2i(0, i)
		var next_floor_tile = tilemap.get_cell_tile_data(next_tile_coords)
		if next_floor_tile:
			return next_floor_tile

	return null

func floor_is_tile(floor_tile: TileData = null) -> bool:
	if not floor_tile:
		floor_tile = get_floor_tile()

	return floor_tile != null

func floor_is_ice(floor_tile: TileData = null) -> bool:
	if not floor_tile:
		floor_tile = get_floor_tile()

	if floor_tile and floor_tile.has_custom_data("is_ice"):
		return floor_tile.get_custom_data("is_ice")
	return false
