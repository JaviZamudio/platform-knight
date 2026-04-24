extends AnimatableBody2D

@export var relative_end_x = 100
@export var relative_end_y = 100
@export var speed = 1

var start_pos:Vector2
var end_pos:Vector2
var dir = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_pos = self.position
	end_pos = start_pos + Vector2(relative_end_x, relative_end_y)
	
	print(start_pos, end_pos)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var from = start_pos
	var to = end_pos
	
	if dir < 0:
		from = end_pos
		to = start_pos
			
	print(dir, from, to, self.position, abs(from+to), abs(from+self.position))
	
	self.position += to * speed * delta
	
	if abs(from + to) <= abs(from + self.position):
		self.dir *= -1
		
