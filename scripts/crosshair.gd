extends CenterContainer

var circle_radius = 2.0

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(0.0, 0.0), circle_radius, Color(1.0, 1.0, 1.0, 1.0))
