extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func reset_hud() -> void:
	update_points(0)
	update_health(6)


func update_points(points: int) -> void:
	$PointsContainer/PointsLabel.text = str(points)

func update_health(health: int) -> void:
	# $HeartsContainer/heart1 2 or 3 are textureRect, loading: "res://sprites/full_heart.tres", "res://sprites/half_heart.tres", "res://sprites/empty_heart.tres"

	if clamp(health, 0, 6) - health != 0:
		push_warning("Health value out of bounds: " + str(health))

	health = clamp(health, 0, 6)

	for i in range(3):
		var heart_texture_rect = $HeartsContainer.get_node("heart" + str(i + 1))
		if health >= (i + 1) * 2:
			heart_texture_rect.texture = preload("res://sprites/full_heart.tres")
		elif health == (i * 2) + 1:
			heart_texture_rect.texture = preload("res://sprites/half_heart.tres")
		else:
			heart_texture_rect.texture = preload("res://sprites/empty_heart.tres")
