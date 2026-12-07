extends Control

var target := 0.0
var fill := 0.0
var elapsed := 0.0


func _process(delta: float) -> void:
	elapsed += delta
	fill = target * (1 - pow(1 - clampf(elapsed / .85, 0, 1), 3))
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := 70.0
	draw_circle(center, radius, Color("#111d20"), true, -1, true)
	var clamped := clampf(fill, 0.0, 1.0)
	if clamped > 0.0:
		var horizon := radius - clamped * radius * 2.0
		var dy := clampf(horizon, -radius, radius)
		var theta := asin(clampf(dy / radius, -1.0, 1.0))
		var points := PackedVector2Array()
		var steps := 40
		for index in range(steps + 1):
			var angle := lerpf(theta, PI - theta, float(index) / float(steps))
			points.append(center + Vector2(cos(angle), sin(angle)) * radius)
		if points.size() >= 3:
			draw_colored_polygon(points, Color("#37826f"))
		if clamped < 0.995:
			var breadth := sqrt(maxf(0.0, radius * radius - dy * dy))
			if breadth > 1.0:
				draw_line(center + Vector2(-breadth, dy), center + Vector2(breadth, dy), Color("#bdeedc"), 2.0, true)
	draw_arc(center, 71.0, 0.0, TAU, 72, Color("#a9d6c6"), 2.5, true)
