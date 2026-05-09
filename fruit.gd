@tool
extends Area2D

signal eaten(health_restore: int)


enum Season {
	SPRING,
	SUMMER,
	AUTUMN,
	WINTER,
}


enum FruitType {
	ROUND,
	LONG,
	GRAPE,
}


@export var health_restore: int = 1
@export var season: Season = Season.SPRING:
		set(value):
			season = value
			update_sprite()
@export var fruit_type: FruitType = FruitType.ROUND:
		set(value):
			fruit_type = value
			update_sprite()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_sprite()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		emit_signal("eaten", self.health_restore)

		# Create virtual audio Player, make it play the fruit sound, and queue free after it's done.
		var audio_player = AudioStreamPlayer2D.new()
		audio_player.stream = preload("res://sounds/jump.wav")
		self.get_tree().root.add_child(audio_player)
		audio_player.play()
		await audio_player.finished
		audio_player.queue_free()

		queue_free()

func update_sprite() -> void:
	var frame = int(season) * 4 + int(fruit_type)
	$Sprite2D.frame = frame
