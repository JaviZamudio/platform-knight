extends Area2D

signal collected

var was_collected = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if was_collected:
		position.y -= 50 * delta
		# Lower the coin's opacity as it rises, to create a fading effect.
		var sprite = $AnimatedSprite2D
		sprite.modulate.a = max(sprite.modulate.a - delta * 2, 0)


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player" or was_collected:
		return

	# Get animation, make default go faster, and rise a bit the coin when collected.
	$AnimatedSprite2D.speed_scale = 3.0
	was_collected = true
	emit_signal("collected")

	# Create virtual audio Player, make it play the coin sound, and queue free after it's done.
	var audio_player = AudioStreamPlayer2D.new()
	audio_player.stream = preload("res://sounds/coin.wav")
	self.get_tree().root.add_child(audio_player)
	audio_player.play()
	audio_player.connect("finished", func():
		audio_player.queue_free())

	# Create and await virtual timer
	var timer = Timer.new()
	timer.wait_time = 0.5
	timer.one_shot = true
	add_child(timer)
	timer.start()
	await timer.timeout

	timer.queue_free()
	queue_free()
