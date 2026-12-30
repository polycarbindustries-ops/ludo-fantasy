extends Node2D

@export var enabled: bool = false
@export var route_points: Array[Vector2] = []
@export var home_slots: Array[Vector2] = []

func _draw() -> void:
	if not enabled:
		return
	var font := ThemeDB.fallback_font
	for i in range(route_points.size()):
		var p := route_points[i]
		draw_circle(p, 10.0, Color(1.0, 0.25, 0.2, 0.82))
		draw_string(font, p + Vector2(-8, 4), str(i), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color.WHITE)
	for j in range(home_slots.size()):
		var h := home_slots[j]
		draw_circle(h, 12.0, Color(0.2, 0.85, 1.0, 0.82))
		draw_string(font, h + Vector2(-8, 4), "H" + str(j), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, Color.BLACK)

func toggle() -> void:
	enabled = not enabled
	queue_redraw()
