extends Camera2D
func _ready():
	var target_size = Vector2(320, 180)
	var window_size = get_viewport_rect().size
	var scale = window_size / target_size
	zoom = Vector2(scale.x, scale.y)
