extends Area2D

signal checkpoint_reached(position: Vector2)

var reached: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# if reached, modulate sprite opacity until it disappears
	if reached:
		var sprite = $AnimatedSprite2D
		sprite.modulate.a = max(sprite.modulate.a - delta * 2, 0)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		checkpoint_reached.emit(position)
		self.reached = true

		# Virtual audio player on root for "power_up.wav"
		var audio_player = AudioStreamPlayer.new()
		audio_player.stream = preload("res://sounds/power_up.wav")
		get_tree().root.add_child(audio_player)
		audio_player.play()

		await audio_player.finished
		audio_player.queue_free()
		self.queue_free()