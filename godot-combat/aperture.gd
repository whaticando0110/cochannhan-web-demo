extends Control

const ThemeUI = preload("res://ui_theme.gd")

var target := 0.0
var fill := 0.0
var elapsed := 0.0
var realm := 1


func _process(delta: float) -> void:
	elapsed += delta
	fill = target * (1.0 - pow(1.0 - clampf(elapsed / 0.85, 0.0, 1.0), 3.0))
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	var radius := minf(size.x, size.y) * 0.37
	var palette: Dictionary = ThemeUI.realm_colors(realm)
	var sea_color: Color = palette.sea
	var foam_color: Color = palette.foam

	# Soft ambient aura behind aperture wall
	draw_circle(center, radius + 7.0, Color(sea_color.r, sea_color.g, sea_color.b, 0.10))
	draw_circle(center, radius, Color("#0d1719"), true, -1, true)

	var clamped := clampf(fill, 0.0, 1.0)
	if clamped >= 0.97:
		draw_circle(center, radius - 0.5, Color(sea_color.r, sea_color.g, sea_color.b, 0.88))
	elif clamped >= 0.02:
		var fill_radius := radius - 1.0
		var horizon := fill_radius - clamped * fill_radius * 2.0
		var dy := clampf(horizon, -fill_radius + 2.0, fill_radius - 2.0)
		var chord := sqrt(maxf(0.0, fill_radius * fill_radius - dy * dy))
		if chord > 4.0:
			var steps := 32
			var points := PackedVector2Array()
			var surface := PackedVector2Array()
			for i in range(steps + 1):
				var t := float(i) / float(steps)
				var sx := lerpf(-chord, chord, t)
				var taper := sin(t * PI)
				var wave := (sin(t * 7.5 + elapsed * 2.6) * 2.4 + cos(t * 13.0 - elapsed * 1.9) * 1.1) * taper
				var max_y := sqrt(maxf(0.0, fill_radius * fill_radius - sx * sx)) - 0.5
				var sy := clampf(dy + wave, -max_y, max_y)
				var pt := center + Vector2(sx, sy)
				points.append(pt)
				surface.append(pt)
			var theta_right := atan2(dy, chord)
			var theta_left := PI - theta_right
			for i in range(1, steps):
				var angle := lerpf(theta_right, theta_left, float(i) / float(steps))
				points.append(center + Vector2(cos(angle), sin(angle)) * fill_radius)
			if points.size() >= 3:
				draw_colored_polygon(points, Color(sea_color.r, sea_color.g, sea_color.b, 0.88))
			if surface.size() >= 2:
				draw_polyline(surface, foam_color, 2.0, true)
			for m in range(6):
				var phase := elapsed * 0.7 + float(m) * 1.15
				var mx := sin(phase * 1.4 + float(m)) * fill_radius * 0.55
				var my := lerpf(fill_radius * 0.75, dy + 6.0, fposmod(phase * 0.35, 1.0))
				if mx * mx + my * my < (fill_radius - 5.0) * (fill_radius - 5.0) and my > dy + 3.0:
					draw_circle(center + Vector2(mx, my), 1.6, Color(foam_color.r, foam_color.g, foam_color.b, 0.55))

	# Crystalline Aperture Membrane ring & cardinal ticks
	draw_arc(center, radius + 1.0, 0.0, TAU, 72, foam_color.lerp(Color("#a9d6c6"), 0.45), 2.4, true)
	draw_arc(center, radius + 4.5, 0.0, TAU, 72, Color(sea_color.r, sea_color.g, sea_color.b, 0.32), 1.0, true)
	for tick in range(4):
		var ang := float(tick) * (PI * 0.5)
		var dir := Vector2(cos(ang), sin(ang))
		draw_line(center + dir * (radius - 2.0), center + dir * (radius + 4.0), ThemeUI.GOLD, 1.8, true)
