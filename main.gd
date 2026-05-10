extends Node

var points = 0
var health = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Player.position = $PlayerSpawn.position
	$Player/Camera2D.reset_smoothing()

	# Get tilemaplayer $TileMapLayer, get alternative "1" of source "5" tile, and set all of its tiles to opacity 0. This is used to make the alternative tile invisible, which is useful for the "invisible floor" mechanic.
	var tilemap: TileMapLayer = get_node("TileMapLayer")
	var tile_set_source: TileSetAtlasSource = tilemap.tile_set.get_source(5)
	var data = tile_set_source.get_tile_data(Vector2i(6, 2), 1)
	data.modulate = Color(1, 1, 1, 0)
	
	self.connect_signals()
	$HUD.reset_hud()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Just to test, listen to jump imput action and remove a health point, and update the HUD.
	# if Input.is_action_just_pressed("jump"):
	# 	health -= 1
	# 	$HUD.update_health(health)
	pass

func connect_signals() -> void:
	var coin_nodes = get_tree().get_nodes_in_group("coins")
	for coin in coin_nodes:
		coin.connect("collected", _on_coin_collected)
	
	var fruit_nodes = get_tree().get_nodes_in_group("fruits")
	for fruit in fruit_nodes:
		fruit.connect("eaten", _on_fruit_eaten)

func reduce_health(amount: int = 1) -> void:
	health -= amount
	$HUD.update_health(health)

func increase_points(amount: int = 1) -> void:
	points += amount
	$HUD.update_points(points)

func show_game_over() -> void:
	# instantiate resource "res://game_over_screen.tscn" and add it as a child of the current node.
	# var game_over_screen = preload("res://game_over_screen.tscn").instantiate()
	# add_child(game_over_screen)
	$GameOverScreen.visible = true
	$GameOverScreen/PointsContainer/PointsLabel.text = str(points)
	$GameOverScreen/RestartButton.pressed.connect(restart_game)

func restart_game() -> void:
	get_tree().reload_current_scene()

func _on_coin_collected() -> void:
	print("Coin collected!")
	points += 1
	$HUD.update_points(points)

func _on_fruit_eaten(health_restore: int) -> void:
	print("Fruit eaten!")
	health = min(health + health_restore, 6) # Assuming max health is 6
	$HUD.update_health(health)
	
func _input(event: InputEvent) -> void:
	# R to send player back to spawn point
	if event.is_action_pressed("reset"):
		$Player.position = $PlayerSpawn.position
		$Player/Camera2D.reset_smoothing()

	# M to toggle music
	if event.is_action_pressed("toggle_music"):
		var music_player: AudioStreamPlayer = get_node("MusicPlayer")
		if music_player.playing:
			music_player.stop()
		else:
			music_player.play()

func _on_void_player_fell() -> void:
	$Player.position = $PlayerSpawn.position
	$Player.hurt()

func _on_checkpoint_reached(position: Vector2) -> void:
	$PlayerSpawn.position = position