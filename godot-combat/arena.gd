extends Control

signal cell_selected(cell: int)
signal cell_focused(cell: int)
signal exchange_cue(cue: String)

const Rules = preload("res://battle_rules.gd")
const Pack = preload("res://kennel_pack.gd")
const Art = preload("res://combat_art.gd")
const ThemeUI = preload("res://ui_theme.gd")

const HERO = preload("res://assets/huyen-bao.png")
const TRAVEL = preload("res://assets/huyen-bao-travel.png")
const CAST = preload("res://assets/huyen-bao-combat.png")
const WOLF = preload("res://assets/dien-lang.png")
const MOON = preload("res://assets/nguyet-quang.png")
const WOLF_KING = preload("res://assets/cuong-dien-lang-motion.png")
const REU_TRAVEL = preload("res://assets/ao-reu-travel.png")
const REU_CAST = preload("res://assets/ao-reu-combat.png")
const REU_GUARD = preload("res://assets/ao-reu-guard.png")
const ROCK = preload("res://assets/rock-ridge.png")

const ORIGIN := Vector2(39, 35)
const TILE := Vector2(91, 82)
const ORDINARY_DOG_SPAN := 58.0
const GREEN := ThemeUI.GREEN
const CYAN := ThemeUI.CYAN
const GOLD := ThemeUI.GOLD
const AMBER := Color("#efae82")

var rules: Rules
var room := 0
var skin := "huyen-bao"
var hero_point := Vector2.ZERO
var wolf_point := Vector2.ZERO
var hound_point := Vector2.ZERO
var hound_frame := 0
var hound_visible := false
var ally_hound_point := Vector2.ZERO
var ally_hound_frame := 0
var ally_hound_visible := false
var aim_cell := -1
var hero_frame := 13
var wolf_frame := 0
var hero_art := "ready"
var selecting := false
var mouse_cell := -1
var available: Array = []
var threatened: Array = []
var projectile: AtlasTexture
var projectile_point := Vector2.ZERO
var projectile_angle := 0.0
var projectile_span := 50.0
var egg_flight := false
var egg_burst_point := Vector2.ZERO
var egg_burst_progress := 1.0
var pack_pieces: Array[Dictionary] = []
var binding_progress := -1.0
var bound_visible := false
var shock_point := Vector2.ZERO
var shock_damage := 0
var shock_progress := 1.0
var shock_cold := true
var shock_guarded := false
var shock_caption := ""
var shock_slash_dir := 0
var shock_tween: Tween
var ward_kind := ""
var mark_visible := false
var brew_prepared := false
var brew_stacks := 0
var stone_prepared := false
var loop_time := 0.0
var shake_timer := 0.0
var shake_amp := 0.0
var effects: Array[Dictionary] = []
var warned_row := -1
var charge_direction := 1
var bolt_warning := false
var thunder_warning := false
var poison_warning := false
var wind_direction := 0
var seal_warning := false
var pulse_warning := false
var hound_warning := false
var area_active := false
var flood_warning := false
var flood_active := false
var rubble_warning := false
var rubble_progress := 1.0
var veiled := false
var cover_ray := 0
var cover_target := -1
var bolt := PackedVector2Array()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	focus_mode = Control.FOCUS_CLICK
	mouse_exited.connect(point_to.bind(-1))
	set_process(true)


func _process(delta: float) -> void:
	loop_time += delta * 1000.0
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - delta)
	queue_redraw()


func set_state(state: Rules) -> void:
	rules = state
	pack_pieces.clear()
	if rules is Pack:
		for dog: Dictionary in (rules as Pack).dogs:
			var piece := dog.duplicate()
			piece.point = cell_center(dog.cell)
			piece.frame = 0
			pack_pieces.append(piece)
	hero_point = cell_center(rules.hero)
	wolf_point = cell_center(rules.wolf)
	bound_visible = rules.tactic == "kennel" and rules.result == Rules.VICTORY
	hound_visible = rules.live_hound() >= 0 and rules.result != Rules.VICTORY
	if hound_visible:
		hound_point = cell_center(rules.hound_cell)
		hound_frame = 0
	ally_hound_visible = rules.live_ally_hound() >= 0
	if ally_hound_visible:
		ally_hound_point = cell_center(rules.ally_hound_cell)
		ally_hound_frame = 0
	hero_art = "ready"
	hero_frame = 13
	if room == 2:
		wolf_frame = 13 if rules.wolf_hp == 0 else 16
	else:
		wolf_frame = 8 if rules.wolf_hp == 0 else 0
	available = rules.move_targets()
	threatened = rules.intent.get("cells", []).duplicate()
	ward_kind = ""
	if rules.jade_turns > 0:
		ward_kind = "white_jade" if rules.ward_strength > Rules.JADE_ABSORB else "jade_skin"
	mark_visible = rules.moon_mark
	brew_prepared = rules.brew_ready
	brew_stacks = rules.strong_strikes
	stone_prepared = rules.steps_bonus > 0
	warned_row = rules.intent.get("row", -1)
	charge_direction = rules.intent.get("direction", 1)
	bolt_warning = rules.intent.get("pattern") == "bolt"
	thunder_warning = rules.intent.get("pattern") == "thunder"
	poison_warning = rules.intent.get("pattern") == "poison"
	wind_direction = rules.intent.get("direction", 0) if rules.intent.get("pattern") == "wind" else 0
	seal_warning = rules.intent.get("pattern") == "seal_burst"
	pulse_warning = rules.intent.get("pattern") == "core_wave"
	hound_warning = rules.intent.get("pattern") == "hound_rush"
	flood_warning = rules.intent.get("pattern") == "water"
	rubble_warning = rules.intent.get("pattern") == "rubble"
	veiled = rules.veil_turns > 0
	queue_redraw()


func set_selecting(value: bool) -> void:
	selecting = value
	if not value:
		mouse_cell = -1
	queue_redraw()


func set_aim(cell: int) -> void:
	aim_cell = cell
	queue_redraw()


func show_cover_ray(value: int, target: int = -1) -> void:
	cover_ray = value
	cover_target = target
	queue_redraw()


func clear_effects() -> void:
	if shock_tween != null and shock_tween.is_valid():
		shock_tween.kill()
	shock_progress = 1.0
	egg_flight = false
	egg_burst_progress = 1.0
	projectile = null
	bolt.clear()
	flood_active = false
	area_active = false
	rubble_progress = 1.0
	shake_timer = 0.0
	for effect in effects:
		effect.tween.kill()
	effects.clear()
	queue_redraw()


func cell_center(cell: int) -> Vector2:
	return ORIGIN + (Vector2(Rules.grid(cell)) + Vector2(0.5, 0.5)) * TILE


func point_to(cell: int) -> void:
	if mouse_cell == cell:
		return
	mouse_cell = cell
	cell_focused.emit(cell)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var point := (((event as InputEventMouse).position - ORIGIN) / TILE).floor()
		var cell := -1
		if point.x >= 0 and point.y >= 0 and point.x < Rules.COLUMNS and point.y < Rules.ROWS:
			cell = int(point.x + point.y * Rules.COLUMNS)
		point_to(cell)
		if cell >= 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			cell_selected.emit(cell)
			accept_event()


func biome_palette() -> Dictionary:
	var tactic := rules.tactic if rules != null else ""
	if tactic in ["kennel", "kennel_boss", "nodo", "kennel_pack"]:
		return {"base": Color("#2a3e28"), "alt": Color("#2e442c"), "accent": Color("#46693e"), "rock": Color("#b4bca8")}
	if tactic == "bao_volcano":
		return {"base": Color("#2c1e1d"), "alt": Color("#332321"), "accent": Color("#5c342b"), "rock": Color("#a98780")}
	if tactic in ["ford", "marsh"]:
		return {"base": Color("#253632"), "alt": Color("#283b36"), "accent": Color("#426158"), "rock": Color("#b3c5cd")}
	if tactic in ["ambush", "wind_pass"]:
		return {"base": Color("#322f28"), "alt": Color("#37342c"), "accent": Color("#5c5345"), "rock": Color("#cbbba8")}
	if room == 2 or tactic in ["seal_altar", "pulse_boss", "tin_guardian", "thunder_boss"]:
		return {"base": Color("#222b2b"), "alt": Color("#263030"), "accent": Color("#445753"), "rock": Color("#aebbc4")}
	if room == 1 or tactic in ["ravine", "elite", "den", "armored_hound"]:
		return {"base": Color("#28342d"), "alt": Color("#2c3932"), "accent": Color("#495d51"), "rock": Color("#bdc7bd")}
	return {"base": Color("#213429"), "alt": Color("#253a2d"), "accent": Color("#3c5e47"), "rock": Color("#c8d1be")}


func paint_marker(rect: Rect2, color: Color, striped: bool, destination: bool, badge_diamond: bool = true) -> void:
	draw_rect(rect.grow(-2), Color(color, 0.16))
	draw_rect(rect.grow(-2), Color(color, 0.86), false, 1.5)
	if striped:
		for line in range(12, int(rect.size.x + rect.size.y), 16):
			var start := Vector2(maxf(0, line - rect.size.y), minf(line, rect.size.y))
			var end := Vector2(minf(line, rect.size.x), maxf(0, line - rect.size.x))
			draw_line(rect.position + start, rect.position + end, Color(color, 0.22), 1.5)
	if destination and badge_diamond:
		var center := rect.get_center()
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0, -6), center + Vector2(6, 0),
			center + Vector2(0, 6), center + Vector2(-6, 0)
		]), color)


func draw_tile_detail(cell: int, rect: Rect2, palette: Dictionary) -> void:
	var h := (cell * 37 + 17) % 13
	var p1 := rect.position + Vector2(float(10 + (h * 7) % 58), float(12 + (h * 11) % 48))
	var p2 := rect.position + Vector2(float(52 - (h * 5) % 42), float(56 - (h * 9) % 40))
	var accent: Color = palette.accent
	var soft := Color(accent.r, accent.g, accent.b, 0.42)
	var mid := Color(accent.r, accent.g, accent.b, 0.68)
	if room == 2:
		draw_rect(rect.grow(-5), Color(accent.r, accent.g, accent.b, 0.24), false, 1.0)
	draw_rect(Rect2(p2, Vector2(6, 3)), soft)
	if h < 5:
		draw_rect(Rect2(p1, Vector2(3, 7)), mid)
		draw_rect(Rect2(p1 + Vector2(4, 2), Vector2(3, 5)), mid)
		draw_rect(Rect2(p1 + Vector2(-4, 3), Vector2(3, 4)), soft)
	elif h < 9:
		draw_rect(Rect2(p1, Vector2(7, 3)), mid)
		draw_rect(Rect2(p1 + Vector2(9, 4), Vector2(4, 3)), soft)
		draw_rect(Rect2(p2 + Vector2(8, -6), Vector2(3, 3)), mid)
	else:
		draw_rect(Rect2(p1, Vector2(3, 3)), soft)
		draw_rect(Rect2(p2 + Vector2(-6, 5), Vector2(4, 4)), soft)


func paint_tiles() -> void:
	var shake_offset := Vector2.ZERO
	if shake_timer > 0.0:
		shake_offset = Vector2(sin(loop_time * 0.14), cos(loop_time * 0.19)) * shake_amp * (shake_timer / 0.16)
	draw_set_transform(shake_offset)

	draw_rect(Rect2(Vector2.ZERO, size), Color("#101a17"))
	var grid_rect := Rect2(ORIGIN, TILE * Vector2(Rules.COLUMNS, Rules.ROWS))
	draw_rect(grid_rect.grow(3), Color("#1d2b26"))
	draw_rect(grid_rect.grow(1), Color("#587365"), false, 2.0)

	var palette := biome_palette()
	var charge_cells: Array = rules.intent.get("charge_cells", []) if rules is Pack else []
	var hazard := hazard_style()

	for cell in range(Rules.ROWS * Rules.COLUMNS):
		var point := Rules.grid(cell)
		var rect := Rect2(ORIGIN + Vector2(point) * TILE, TILE)
		var even := (point.x + point.y) % 2 == 0
		draw_rect(rect, palette.alt if even else palette.base)
		draw_tile_detail(cell, rect, palette)
		draw_rect(rect, Color("#6e847626"), false, 1.0)

		if rules != null:
			paint_terrain(cell, rect, palette)

		var accessible := selecting and cell in available
		var is_quick := accessible and rules != null and rules.can_quick_step(cell)

		if cell in charge_cells:
			paint_hazard(rect, Color("#efb6ff"), 0, accessible, false, is_quick, "bolt")
		elif cell in threatened:
			paint_hazard(rect, hazard[0], hazard[1], accessible, hazard[2], is_quick, hazard[3])
		elif accessible:
			paint_marker(rect, CYAN if is_quick else GREEN, false, true, true)
			if is_quick:
				draw_rect(rect.grow(-5), Color(CYAN.r, CYAN.g, CYAN.b, 0.35), false, 1.0)

		if mouse_cell == cell:
			draw_rect(rect.grow(-3), GOLD, false, 2.0)

	# Dotted path preview to hovered tile during movement selection
	if selecting and rules != null and mouse_cell in available:
		var preview := rules.preview_action("move", mouse_cell)
		var path: Array = preview.get("path", [])
		var prev_pt := hero_point
		var path_col := CYAN if preview.get("quick_step", false) else GREEN
		for step_cell in path:
			var next_pt := cell_center(int(step_cell))
			draw_dashed_line(prev_pt, next_pt, path_col, 2.5, 6.0, true)
			prev_pt = next_pt

	for index in range(Rules.COLUMNS):
		draw_string(ThemeDB.fallback_font, Vector2(ORIGIN.x + TILE.x * index, 25), char(65 + index),
			HORIZONTAL_ALIGNMENT_CENTER, TILE.x, 14, Color("#c8d6cd"))
	for index in range(Rules.ROWS):
		draw_string(ThemeDB.fallback_font, Vector2(0, ORIGIN.y + TILE.y * index + 45), str(index + 1),
			HORIZONTAL_ALIGNMENT_CENTER, ORIGIN.x, 14, Color("#c8d6cd"))


func paint_terrain(cell: int, rect: Rect2, palette: Dictionary) -> void:
	var center := rect.get_center()
	if cell in rules.rocks:
		draw_set_transform(center + Vector2(0, 18), 0, Vector2(1, 0.32))
		draw_circle(Vector2.ZERO, 30.0, Color("#060c09aa"))
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(ROCK, Rect2(center - Vector2(36, 40), Vector2(72, 72)), false, palette.rock)
	elif cell in rules.water:
		var marsh := rules.tactic == "marsh"
		var deep := Color("#234935") if marsh else Color("#1c4658")
		var mid := Color("#366b47") if marsh else Color("#2a6278")
		var foam := Color("#8bc576") if marsh else Color("#8ad3e8")
		draw_rect(rect, deep)
		draw_rect(rect.grow(-3), mid)
		var mask := water_mask(Rules.grid(cell))
		if (mask & 1) == 0:
			draw_line(rect.position + Vector2(2, 3), rect.position + Vector2(rect.size.x - 2, 3), foam, 2.0)
		if (mask & 4) == 0:
			draw_line(rect.position + Vector2(2, rect.size.y - 3), rect.end - Vector2(2, 3), foam, 2.0)
		if (mask & 8) == 0:
			draw_line(rect.position + Vector2(3, 2), rect.position + Vector2(3, rect.size.y - 2), foam, 2.0)
		if (mask & 2) == 0:
			draw_line(rect.position + Vector2(rect.size.x - 3, 2), rect.end - Vector2(3, 2), foam, 2.0)
		var drift := sin(loop_time * 0.003 + float(cell)) * 4.0
		draw_line(center + Vector2(-16 + drift, -6), center + Vector2(4 + drift, -6), Color(foam.r, foam.g, foam.b, 0.72), 2.0)
		draw_line(center + Vector2(-4 - drift, 8), center + Vector2(16 - drift, 8), Color(foam.r, foam.g, foam.b, 0.65), 2.0)
	elif cell in rules.cracks:
		var volcanic := rules.tactic == "bao_volcano"
		draw_rect(rect.grow(-3), Color("#41241c") if volcanic else Color("#3c3029"))
		var fissure := Color("#ff7e3a") if volcanic else Color("#c99d7a")
		draw_polyline(PackedVector2Array([
			center + Vector2(-22, -10), center + Vector2(-6, 3),
			center + Vector2(6, -5), center + Vector2(22, 10)
		]), fissure, 2.5, true)
		if volcanic:
			draw_circle(center + Vector2(-4, 2), 4.0, Color("#ffb24c88"))
	if rules is Pack and (rules as Pack).round_number == 3 and cell == Pack.PIT_CELL:
		draw_rect(rect.grow(-4), Color("#1d201a"))
		draw_arc(center, 18, 0, TAU, 20, Color("#c9b18e"), 2.0, true)
	if cell in rules.runes:
		var pulse := 0.7 + 0.3 * sin(loop_time * 0.005)
		var rune := PackedVector2Array([
			center + Vector2(0, -14), center + Vector2(14, 0),
			center + Vector2(0, 14), center + Vector2(-14, 0), center + Vector2(0, -14)
		])
		draw_colored_polygon(rune.slice(0, 4), Color("#4f3e7c"))
		draw_polyline(rune, Color(0.86, 0.78, 1.0, pulse), 2.0, true)


func hazard_style() -> Array:
	if warned_row >= 0:
		return [AMBER, charge_direction, false, "arrow"]
	if flood_warning:
		return [Color("#c99dff"), 0, flood_active, "bolt"]
	if rubble_warning:
		return [Color("#ff9d5c"), 0, rubble_progress >= .65 and rubble_progress < 1.0, "rock"]
	if thunder_warning or bolt_warning:
		return [Color("#b2ccff"), 0, area_active, "bolt"]
	if poison_warning:
		return [Color("#d9ee7e"), 0, area_active, "drop"]
	if seal_warning:
		return [Color("#ff9cb2"), 0, area_active, "ring"]
	if pulse_warning:
		return [Color("#ffd88f"), 0, area_active, "ring"]
	if hound_warning:
		return [AMBER, rules.hound_facing, false, "arrow"]
	if wind_direction != 0:
		return [Color("#8ed8f8"), wind_direction, area_active, "arrow"]
	return [Color("#f08870"), 0, false, "strike"]


func paint_hazard(rect: Rect2, tone: Color, direction: int, reachable: bool, active: bool, is_quick: bool, motif: String) -> void:
	paint_marker(rect, tone, true, false, false)
	if active:
		draw_rect(rect.grow(-4), Color(tone, 0.38))
	var center := rect.get_center()
	match motif:
		"arrow":
			if direction != 0:
				var tip := center + Vector2(direction * 12, 0)
				draw_polyline(PackedVector2Array([
					tip + Vector2(-direction * 10, -7), tip, tip + Vector2(-direction * 10, 7)
				]), tone, 2.2, true)
		"bolt":
			draw_polyline(PackedVector2Array([
				rect.position + Vector2(18, 10), rect.position + Vector2(12, 20),
				rect.position + Vector2(20, 20), rect.position + Vector2(14, 30)
			]), tone, 2.0, true)
		"rock":
			var ratio := clampf(rubble_progress, 0.15, 0.9) if rubble_progress < 1.0 else 0.35
			draw_arc(center, 16.0 * (1.0 - ratio * 0.4), 0.0, TAU, 16, Color(tone.r, tone.g, tone.b, 0.65), 1.8, true)
		"ring":
			draw_arc(center, 14.0, 0.0, TAU, 18, Color(tone.r, tone.g, tone.b, 0.65), 1.5, true)
		"drop":
			draw_circle(rect.position + Vector2(16, 16), 3.5, tone)
	if reachable:
		var dest := Vector2(rect.end.x - 13, rect.position.y + 13)
		var r_col := CYAN if is_quick else GREEN
		draw_colored_polygon(PackedVector2Array([
			dest + Vector2(0, -6), dest + Vector2(6, 0),
			dest + Vector2(0, 6), dest + Vector2(-6, 0)
		]), r_col)


func water_mask(point: Vector2i) -> int:
	var offsets := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	var mask := 0
	for bit in range(offsets.size()):
		var neighbor: Vector2i = point + offsets[bit]
		if Rect2i(0, 0, Rules.COLUMNS, Rules.ROWS).has_point(neighbor) and neighbor.y * Rules.COLUMNS + neighbor.x in rules.water:
			mask |= 1 << bit
	return mask


func atlas_frame(texture: Texture2D, cols: int, rows: int, frame: int, center: Vector2, span: float, face: int, tint: Color) -> void:
	var cell_size := texture.get_size() / Vector2(cols, rows)
	@warning_ignore("integer_division")
	var region := Rect2(Vector2(frame % cols, frame / cols) * cell_size, cell_size)
	var pivot := Vector2(-span * .5, -span * .77)
	draw_set_transform(center, 0, Vector2(face, 1))
	draw_texture_rect_region(texture, Rect2(pivot, Vector2(span, span)), region, tint)
	draw_set_transform(Vector2.ZERO)


func actor_ring(center: Vector2, tone: Color) -> void:
	draw_set_transform(center + Vector2(0, 19), 0, Vector2(1, .31))
	draw_circle(Vector2.ZERO, 22.0, Color("#070d0ab8"))
	draw_arc(Vector2.ZERO, 22.0, 0, TAU, 30, tone, 2.0, true)
	draw_set_transform(Vector2.ZERO)


func draw_effect(clip: Dictionary, elapsed: float, at: Vector2, span: float, face: int) -> void:
	var size := span * .72
	var pivot := Vector2(-size * .5, -size * float(clip.get("pivot", .77)))
	draw_set_transform(at, 0, Vector2(face, 1))
	draw_texture_rect_region(clip.texture, Rect2(pivot, Vector2.ONE * size), Art.frame_region(clip, elapsed),
		Color(1, 1, 1, .90))
	draw_set_transform(Vector2.ZERO)


func draw_loop_aura(clip: Dictionary, at: Vector2, span: float, face: int, offset_y: float = 0.0) -> void:
	var size := span * .72
	var pivot := Vector2(-size * .5, -size * float(clip.get("pivot", .77)))
	draw_set_transform(at + Vector2(0, offset_y), 0, Vector2(face, 1))
	draw_texture_rect_region(clip.texture, Rect2(pivot, Vector2.ONE * size), Art.frame_region(clip, loop_time, true),
		Color(1, 1, 1, 0.88))
	draw_set_transform(Vector2.ZERO)


func play_effect(clip: Dictionary, at: Vector2, span: float = 112.0, face: int = 1, cue: Callable = Callable()) -> Tween:
	var tween := create_tween()
	var effect := {"clip": clip, "at": at, "span": span, "face": face, "elapsed": 0.0, "tween": tween}
	effects.append(effect)
	var update := func(elapsed: float):
		effect.elapsed = elapsed
		queue_redraw()
	var length := float(Art.length_ms(clip))
	var split: float = clip.cue if cue.is_valid() else 0.0
	if cue.is_valid():
		tween.tween_method(update, 0.0, split, split / 1000.0)
		tween.tween_callback(cue)
	tween.tween_method(update, split, length, (length - split) / 1000.0)
	tween.tween_callback(func():
		effects.erase(effect)
		queue_redraw())
	return tween


func _draw() -> void:
	paint_tiles()
	if rules == null:
		return
	var opponent_face := 1 if hero_point.x > wolf_point.x else -1
	var facing_point := hound_point if hound_visible and aim_cell == rules.hound_cell and not selecting else wolf_point
	var direction := 1 if hero_point.x <= facing_point.x else -1
	var breath := sin(loop_time * 0.004) * 1.1 if hero_art == "ready" and rules.result.is_empty() else 0.0

	actor_ring(hero_point, GREEN)
	if not rules is Pack:
		actor_ring(wolf_point, GREEN if bound_visible else AMBER)
	if aim_cell >= 0 and rules.result.is_empty():
		draw_rect(Rect2(cell_center(aim_cell) - TILE * .5 + Vector2.ONE * 3, TILE - Vector2.ONE * 6), Color("#f3c98cc8"), false, 2)
	if cover_ray > 0 and rules.uses_cover():
		var target := rules.attack_cell(cover_target)
		var blocker := rules.shot_blocker(target)
		if blocker >= 0 and Rules.distance(rules.hero, target) <= cover_ray:
			var stop := cell_center(blocker)
			draw_dashed_line(hero_point, stop, Color("#c5f7ffb0"), 2.0, 7.0, true, true)
			draw_line(stop - Vector2(7, 7), stop + Vector2(7, 7), Color("#c5f7ff"), 3, true)
			draw_line(stop + Vector2(-7, 7), stop + Vector2(7, -7), Color("#c5f7ff"), 3, true)

	# Allied Hound companion (if active)
	if ally_hound_visible:
		actor_ring(ally_hound_point, GOLD)
		var ally_face := 1 if ally_hound_point.x <= wolf_point.x else -1
		atlas_frame(WOLF, 4, 4, ally_hound_frame, ally_hound_point + Vector2(0, 9), ORDINARY_DOG_SPAN, ally_face, Color("#ead8a8"))
		var ally_bar := Rect2(ally_hound_point + Vector2(-20, -24), Vector2(40, 4))
		draw_rect(ally_bar, Color("#15201b"))
		draw_rect(Rect2(ally_bar.position, Vector2(40.0 * clampf(float(rules.ally_hound_hp) / float(rules.ally_hound_max), 0.0, 1.0), 4)), GOLD)

	# Hero sprite
	var hero_tint := Color("#7f8b86") if rules.result == Rules.DEFEAT and hero_art == "ready" else Color.WHITE
	if veiled:
		hero_tint = Color("#b6e7e7a6")
	var female := skin == "ao-reu"
	var draw_hero_pt := hero_point + Vector2(0, breath)
	if hero_art == "cast":
		atlas_frame(REU_CAST if female else CAST, 8, 2, hero_frame, draw_hero_pt, 112, direction, hero_tint)
	elif female and hero_art == "guard":
		atlas_frame(REU_GUARD, 1, 1, 0, draw_hero_pt, 112, direction, hero_tint)
	elif female or hero_art == "move":
		atlas_frame(REU_TRAVEL if female else TRAVEL, 8, 4, hero_frame if hero_art == "move" else 0,
			draw_hero_pt, 109, direction, hero_tint)
	else:
		atlas_frame(HERO, 8, 6, hero_frame, draw_hero_pt, 113, direction, hero_tint)

	# Restored pixel-art Gu aura loops around hero
	if not ward_kind.is_empty() and Art.LOOPS.has(ward_kind):
		draw_loop_aura(Art.LOOPS[ward_kind], draw_hero_pt, 112, direction)
	if brew_stacks >= 2:
		draw_loop_aura(Art.LOOPS.stack_two, draw_hero_pt, 112, direction)
	elif brew_stacks == 1:
		draw_loop_aura(Art.LOOPS.stack_one, draw_hero_pt, 112, direction)
	elif brew_prepared:
		draw_loop_aura(Art.LOOPS.brew, draw_hero_pt, 112, direction)
	if veiled:
		draw_loop_aura(Art.LOOPS.scale_veil, draw_hero_pt, 112, direction)
	elif stone_prepared:
		draw_loop_aura(Art.LOOPS.stone_veil, draw_hero_pt, 112, direction)

	# Enemy / Rival sprite
	var fallen := rules.wolf_hp == 0 and wolf_frame == (13 if room == 2 else 8)
	var wolf_tint := Color("#818985") if fallen else Color.WHITE
	if not fallen:
		if rules.tactic == "thunder_boss":
			wolf_tint = Color("#c9bcff") if rules.wolf_hp * 2 <= rules.wolf_max else Color("#acc9ff")
		elif rules.tactic == "marsh":
			wolf_tint = Color("#bddf9b")
		elif rules.tactic == "wind_pass":
			wolf_tint = Color("#bbdeff")
		elif rules.tactic == "seal_altar":
			wolf_tint = Color("#bdb2dc") if rules.seal_turns == 0 else Color("#edd2b8")
		elif rules.tactic == "pulse_boss":
			wolf_tint = Color("#f49c73") if rules.wolf_hp * 2 <= rules.wolf_max else Color("#ded0b1")
		elif rules.tactic == "armored_hound":
			wolf_tint = Color("#8a8981")
		elif rules.tactic == "bao_volcano":
			wolf_tint = Color("#f38e66")

	if rules is Pack:
		paint_pack()
	elif rules.tactic in ["nodo", "tin_guardian"]:
		var opponent_female := skin != "ao-reu" if rules.tactic == "nodo" else true
		var opponent_tint := (Color("#b8d7ee") if rules.tactic == "tin_guardian" else Color("#dec49b")) if not fallen else Color("#818985")
		var fight_clip := wolf_frame in [10, 12, 13, 14, 15]
		if fight_clip:
			atlas_frame(REU_CAST if opponent_female else CAST, 8, 2, 9 if wolf_frame >= 12 else 0,
				wolf_point, 112, opponent_face, opponent_tint)
		else:
			atlas_frame(REU_TRAVEL if opponent_female else TRAVEL, 8, 4, maxi(0, wolf_frame - 4),
				wolf_point, 109, opponent_face, opponent_tint)
		if hound_visible:
			actor_ring(hound_point, Color("#df8f64"))
			var hound_face := 1 if hound_point.x < hero_point.x else -1
			atlas_frame(WOLF, 4, 4, hound_frame, hound_point + Vector2(0, 11), 119, hound_face, Color("#cca986"))
			if rules.hound_mark:
				draw_loop_aura(Art.LOOPS.moon_mark, hound_point, 90, 1, -36.0)
	elif room == 2:
		atlas_frame(WOLF_KING, 4, 5, wolf_frame, wolf_point + Vector2(0, 25), 193, -direction, wolf_tint)
	else:
		var wolf_size := 142 if rules.tactic in ["den", "marsh", "wind_pass", "armored_hound", "bao_volcano"] else 118
		if rules.tactic == "kennel":
			wolf_size = int(ORDINARY_DOG_SPAN)
			wolf_tint = Color("#c6c7bc")
		var face := rules.hound_facing if rules.tactic == "armored_hound" else -direction
		atlas_frame(WOLF, 4, 4, wolf_frame, wolf_point + Vector2(0, 11), wolf_size, face, wolf_tint)
		if hound_visible:
			actor_ring(hound_point, Color("#df8f64"))
			var hound_face := 1 if hound_point.x < hero_point.x else -1
			atlas_frame(WOLF, 4, 4, hound_frame, hound_point + Vector2(0, 11), ORDINARY_DOG_SPAN, hound_face, Color("#cca986"))

	# Moon mark above targeted enemy
	if mark_visible and rules.result != Rules.VICTORY:
		draw_loop_aura(Art.LOOPS.moon_mark, wolf_point, 96, 1, -44.0)

	# Active VFX & projectiles
	for effect in effects:
		draw_effect(effect.clip, effect.elapsed, effect.at, effect.span, effect.face)
	if projectile != null:
		draw_set_transform(projectile_point, projectile_angle)
		var span := Vector2.ONE * projectile_span * .78
		draw_texture_rect(projectile, Rect2(-span * .5, span), false)
		draw_set_transform(Vector2.ZERO)
	if egg_flight:
		draw_circle(projectile_point, 9.0, Color("#a33622"))
		draw_circle(projectile_point + Vector2(-2, -2), 4.5, Color("#ffaa5a"))
		draw_arc(projectile_point, 11.0, 0.0, TAU, 16, Color("#ffd17e"), 1.5, true)
	if egg_burst_progress < 1.0:
		var a := 1.0 - egg_burst_progress
		var rad := 16.0 + egg_burst_progress * 64.0
		draw_circle(egg_burst_point, rad * 0.45, Color(1.0, 0.56, 0.25, a * 0.48))
		draw_arc(egg_burst_point, rad, 0.0, TAU, 28, Color(1.0, 0.82, 0.42, a * 0.9), 3.0, true)
	if binding_progress >= 0.0:
		var origin := hero_point + Vector2(0, -18)
		var goal := wolf_point + Vector2(0, 3)
		var spark := origin.lerp(goal, binding_progress)
		var tail := origin.lerp(goal, maxf(0.0, binding_progress - .27))
		draw_line(tail, spark, Color("#74e7bc88"), 8, true)
		draw_line(tail, spark, Color("#d2ffee"), 2, true)
		draw_circle(spark, 7, Color("#74e7bc66"))
		draw_circle(spark, 3, Color("#e0fff4"))
	if not bolt.is_empty():
		draw_polyline(bolt, Color("#e4f2ff"), 2.5, true)
	if shock_progress < 1.0:
		var tone := Color("#f8d68c") if shock_guarded else Color("#c5f7ff") if shock_cold else Color("#ffb994")
		var alpha := 1.0 - shock_progress
		draw_arc(shock_point, 6 + shock_progress * 28, 0, TAU, 24, Color(tone, alpha * 0.85), 2.2, true)
		if shock_slash_dir != 0:
			var arc_ang := 0.0 if shock_slash_dir > 0 else PI
			draw_arc(shock_point, 26.0, arc_ang - 0.85, arc_ang + 0.85, 14, Color("#e9fff8", alpha), 3.5, true)
		var marker := shock_caption if not shock_caption.is_empty() else ("Guard  −%d" % shock_damage if shock_guarded else "−%d" % shock_damage)
		draw_string(ThemeDB.fallback_font, shock_point + Vector2(-12, -10 - 28 * shock_progress), marker,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(tone, alpha))

	draw_set_transform(Vector2.ZERO)


func paint_pack() -> void:
	var pack := rules as Pack
	for id in range(pack_pieces.size()):
		var dog := pack_pieces[id]
		if dog.hp == 0:
			continue
		var center: Vector2 = dog.point
		var tone := GREEN if dog.allied else AMBER
		var face: int = dog.get("face", 1 if center.x <= hero_point.x else -1)
		actor_ring(center, tone)
		atlas_frame(WOLF, 4, 4, dog.frame, center + Vector2(0, 9), ORDINARY_DOG_SPAN, face,
			Color("#bfcabd") if dog.allied else Color("#d6c3aa") if id != 3 else Color("#c4c4bb"))
		var hp_y := center.y - 24.0
		var hp_bar := Rect2(Vector2(center.x - 22, hp_y), Vector2(44, 4))
		draw_rect(hp_bar, Color("#16211b"))
		hp_bar.size.x *= float(dog.hp) / float(dog.max_hp)
		draw_rect(hp_bar, tone)
		if id == int(pack.intent.get("howler", Pack.NO_ACTOR)):
			draw_arc(center + Vector2(0, 8), 29, 0, TAU, 32, Color("#ffd48e"), 2, true)
		elif id == int(pack.intent.get("charger", Pack.NO_ACTOR)):
			draw_arc(center + Vector2(0, 4), 24, 0, TAU, 32, Color("#f1baff"), 2, true)


func set_hero_frame(frame: float) -> void:
	hero_frame = int(frame)
	queue_redraw()


func set_wolf_frame(frame: float) -> void:
	wolf_frame = int(frame)
	queue_redraw()


func impact(point: Vector2, damage: int, cold: bool, guarded: bool = false, caption: String = "", slash_dir: int = 0) -> void:
	shock_point = point
	shock_damage = damage
	shock_cold = cold
	shock_guarded = guarded
	shock_caption = caption
	shock_slash_dir = slash_dir
	if damage > 0:
		shake_timer = 0.16
		shake_amp = 4.0 if damage >= 18 else 2.5
	if shock_tween != null and shock_tween.is_valid():
		shock_tween.kill()
	shock_tween = create_tween()
	shock_tween.tween_method(func(progress: float): shock_progress = progress; queue_redraw(), 0.0, 1.0, .38)


func slide_hero(path: Array[int], fast: bool = false) -> void:
	var tween := create_tween()
	var step_start := hero_point
	var step_sec := 0.12 if fast else 0.15
	for cell in path:
		var step_end := cell_center(cell)
		tween.tween_method(func(value: Vector2): hero_point = value; queue_redraw(), step_start, step_end, step_sec)
		tween.parallel().tween_method(set_hero_frame, 0.0, 7.9, step_sec)
		step_start = step_end
	await tween.finished


func cast(at: Vector2, refined: bool, empowered: bool) -> void:
	hero_art = "cast"
	var cast_pose := create_tween()
	cast_pose.tween_method(set_hero_frame, 0.0, 4.0, .28)
	await cast_pose.finished
	var to := at - Vector2(0, 6)
	var launch := hero_point + Vector2(23 if to.x >= hero_point.x else -23, -8)
	projectile = AtlasTexture.new()
	projectile.atlas = Art.MOON_EDGE if refined else MOON
	projectile_span = (73.0 if empowered else 61.0) if refined else 50.0
	var cell := 64 if refined else 32
	var row := 2 if refined and empowered else 0
	var duration := .30 if refined else .23
	projectile.region = Rect2(0, row * cell, cell, cell)
	projectile_angle = launch.angle_to_point(to)
	var flight := create_tween().set_parallel()
	flight.tween_method(func(point: Vector2):
		projectile_point = point
		var phase := clampf(launch.distance_to(point) / maxf(launch.distance_to(to), 1), 0, 1)
		projectile.region.position.x = mini(7, floori(phase * 8)) * cell
		queue_redraw(), launch, to, duration)
	flight.tween_method(set_hero_frame, 4.0, 7.9, duration)
	await flight.finished
	projectile = null
	hero_art = "ready"
	hero_frame = 13


func cast_egg(at: Vector2) -> void:
	hero_art = "cast"
	var windup := create_tween()
	windup.tween_method(set_hero_frame, 0.0, 4.0, 0.18)
	await windup.finished
	var launch := hero_point + Vector2(0, -14)
	egg_flight = true
	var arc := create_tween().set_parallel()
	arc.tween_method(func(t: float):
		projectile_point = launch.lerp(at, t) + Vector2(0, -sin(t * PI) * 34.0)
		queue_redraw(), 0.0, 1.0, 0.24)
	arc.tween_method(set_hero_frame, 4.0, 7.9, 0.24)
	await arc.finished
	egg_flight = false
	egg_burst_point = at
	egg_burst_progress = 0.0
	var burst := create_tween()
	burst.tween_method(func(p: float): egg_burst_progress = p; queue_redraw(), 0.0, 1.0, 0.26)
	hero_art = "ready"
	hero_frame = 13


func play_binding() -> void:
	hero_art = "cast"
	var cast_pose := create_tween()
	cast_pose.tween_method(set_hero_frame, 0.0, 4.0, .26)
	await cast_pose.finished
	var travel := create_tween().set_parallel()
	travel.tween_method(func(progress: float): binding_progress = progress; queue_redraw(), 0.0, 1.0, .24)
	travel.tween_method(set_hero_frame, 4.0, 7.9, .24)
	await travel.finished
	binding_progress = -1.0
	bound_visible = true
	impact(wolf_point + Vector2(-29, -10), 0, true, false, "Tamed")
	await get_tree().create_timer(.34).timeout


func enemy_contact(exchange: Dictionary, point: Vector2, guarding: bool, recoil: bool = false) -> void:
	exchange_cue.emit("enemy_contact")
	var face := 1 if hero_point.x <= wolf_point.x else -1
	if exchange.evaded:
		veiled = false
		play_effect(Art.CONTACTS.uncloak, hero_point, 112, face)
		play_effect(Art.CONTACTS.lost_target, wolf_point + Vector2(0, -58), 44)
		impact(hero_point + Vector2(0, -15), 0, true, false, "Lost Sight")
		return
	if exchange.absorbed > 0 and Art.CONTACTS.has(ward_kind):
		play_effect(Art.CONTACTS[ward_kind], hero_point, 112, face)
		if rules.white_light_hits == 0:
			ward_kind = ""
	if exchange.hero_damage > 0:
		var caption := "Block %d  /  −%d" % [exchange.absorbed, exchange.hero_damage] if exchange.absorbed > 0 else ""
		impact(point, exchange.hero_damage, false, guarding, caption)
		if recoil:
			if guarding:
				hero_frame = 14
			else:
				hero_art = "cast"
				hero_frame = 9
	elif exchange.absorbed > 0:
		impact(point, 0, true, false, "Block %d" % exchange.absorbed)


func storm_shot(target: Vector2, exchange: Dictionary, guarding: bool) -> void:
	set_wolf_frame(8)
	await get_tree().create_timer(.18).timeout
	var origin := wolf_point + Vector2(0, -22)
	var end := target + Vector2(0, -19)
	var cross := (end - origin).normalized().orthogonal() * 12
	bolt = PackedVector2Array([origin, origin.lerp(end, .24) + cross, origin.lerp(end, .47) - cross,
		origin.lerp(end, .68) + cross, end])
	set_wolf_frame(10)
	enemy_contact(exchange, end, guarding, true)
	queue_redraw()
	await get_tree().create_timer(.15).timeout
	bolt.clear()
	queue_redraw()
	await get_tree().create_timer(.12).timeout


func play_hound_lunge(exchange: Dictionary, guarding: bool) -> void:
	var start := hound_point
	var target := cell_center(exchange.enemy_intent.cells[0])
	var landing := target - (target - start).normalized() * 34
	hound_frame = 8
	var rush := create_tween()
	rush.tween_method(func(p: Vector2): hound_point = p; queue_redraw(), start, landing, .22)
	await rush.finished
	hound_frame = 10
	enemy_contact(exchange, hero_point, guarding, true)
	var retreat := create_tween()
	retreat.tween_method(func(p: Vector2): hound_point = p; queue_redraw(), landing, start, .18)
	await retreat.finished


func play_ally_events(events: Array) -> void:
	for event: Dictionary in events:
		if event.kind == "move":
			var to_pt := cell_center(int(event.to))
			var step := create_tween().set_parallel()
			step.tween_method(func(p: Vector2): ally_hound_point = p; queue_redraw(), ally_hound_point, to_pt, 0.16)
			step.tween_method(func(f: float): ally_hound_frame = int(f); queue_redraw(), 4.0, 7.9, 0.16)
			await step.finished
			ally_hound_frame = 0
		elif event.kind == "bite":
			var target_pt := cell_center(int(event.to))
			var from_pt := ally_hound_point
			var rush_pt := from_pt.lerp(target_pt, 0.45)
			ally_hound_frame = 9
			var rush := create_tween()
			rush.tween_method(func(p: Vector2): ally_hound_point = p; queue_redraw(), from_pt, rush_pt, 0.11)
			await rush.finished
			impact(target_pt, int(event.damage), true, false, "", 1)
			var back := create_tween()
			back.tween_method(func(p: Vector2): ally_hound_point = p; queue_redraw(), rush_pt, from_pt, 0.12)
			await back.finished
			ally_hound_frame = 0


func gu_contact(exchange: Dictionary) -> void:
	match exchange.action:
		"jade_skin", "white_jade":
			ward_kind = exchange.action
		"white_light":
			ward_kind = "white_jade"
		"vital_leaf":
			impact(hero_point + Vector2(0, -16), 0, false, true, "+%d" % exchange.healed)
		"brew", "four_flavors":
			brew_prepared = rules.brew_ready
			brew_stacks = rules.strong_strikes
		"stone_veil":
			stone_prepared = true
		"scale_veil":
			veiled = true
	exchange_cue.emit("player_contact")


func play_pack_exchange(exchange: Dictionary) -> void:
	available.clear()
	exchange_cue.emit("player")
	if not exchange.hero_path.is_empty():
		hero_art = "move"
		await slide_hero(exchange.hero_path)
		hero_art = "ready"
	elif exchange.hero_guard:
		hero_art = "guard"
		hero_frame = 13
		queue_redraw()
		await get_tree().create_timer(.15).timeout
	for event: Dictionary in exchange.player_events:
		await play_pack_event(event)
	exchange_cue.emit("player_contact")
	if not exchange.enemy_events.is_empty():
		exchange_cue.emit("enemy")
		for event: Dictionary in exchange.enemy_events:
			await play_pack_event(event)
		exchange_cue.emit("enemy_contact")
	set_state(rules)


func play_pack_event(event: Dictionary) -> void:
	var dog := pack_pieces[int(event.actor)]
	match event.kind:
		"cover":
			var swaps_hero: bool = event.partner == Pack.HERO_ID
			var other := {} if swaps_hero else pack_pieces[int(event.partner)]
			var from: Vector2 = dog.point
			var to: Vector2 = hero_point if swaps_hero else Vector2(other.point)
			var offset := (to - from).orthogonal().normalized() * 10.0
			if to.x != from.x:
				dog.face = 1 if to.x > from.x else -1
				if not swaps_hero:
					other.face = -dog.face
			if swaps_hero:
				hero_art = "move"
			var swap := create_tween()
			swap.tween_method(func(weight: float):
				var side := offset * sin(weight * PI)
				dog.point = from.lerp(to, weight) + side
				dog.frame = 4 + mini(3, int(weight * 4))
				var retreat := to.lerp(from, weight) - side
				if swaps_hero:
					hero_point = retreat
					hero_frame = mini(7, int(weight * 8))
				else:
					other.point = retreat
					other.frame = dog.frame
				queue_redraw(), 0.0, 1.0, .28)
			await swap.finished
			dog.frame = 0
			if swaps_hero:
				hero_art = "ready"
			else:
				other.frame = 0
		"move", "charge":
			var walk := create_tween()
			var from: Vector2 = dog.point
			var duration := .08 if event.kind == "charge" else .14
			for cell: int in event.path:
				var to := cell_center(cell)
				if to.x != from.x:
					walk.tween_callback((func(face: int): dog.face = face).bind(1 if to.x > from.x else -1))
				walk.tween_method(func(value: Vector2): dog.point = value; queue_redraw(), from, to, duration)
				walk.parallel().tween_method(func(value: float): dog.frame = int(value), 4.0, 7.9, duration)
				from = to
			await walk.finished
			dog.frame = 0
		"bind":
			wolf_point = dog.point
			await play_binding()
			dog.allied = true
			hero_art = "ready"
		"bite":
			var from: Vector2 = dog.point
			var at := hero_point if event.victim == Pack.HERO_ID else Vector2(pack_pieces[event.victim].point)
			var lunge := from.lerp(at, .45)
			if at.x != from.x:
				dog.face = 1 if at.x > from.x else -1
			dog.frame = 9
			var rush := create_tween()
			rush.tween_method(func(value: Vector2): dog.point = value; queue_redraw(), from, lunge, .12)
			await rush.finished
			if event.victim != Pack.HERO_ID:
				pack_pieces[event.victim].hp = event.hp
			impact(at, event.damage, bool(dog.allied))
			var retreat := create_tween()
			retreat.tween_method(func(value: Vector2): dog.point = value; queue_redraw(), lunge, from, .14)
			await retreat.finished
			dog.frame = 0


func play_exchange(exchange: Dictionary) -> void:
	if rules is Pack:
		await play_pack_exchange(exchange)
		return
	available.clear()
	exchange_cue.emit("player")
	var guarding: bool = exchange.action == "guard"
	var has_cast_art := Art.CASTS.has(exchange.action)
	var aimed_at := cell_center(exchange.target_cell)
	var direction := 1 if hero_point.x <= aimed_at.x else -1
	if exchange.action == "move":
		hero_art = "move"
		var is_quick := bool(exchange.get("quick_step", false))
		await slide_hero(exchange.hero_path, is_quick)
		if stone_prepared and not veiled:
			play_effect(Art.CONTACTS.step_reveal, hero_point, 112, direction)
		stone_prepared = false
		if is_quick:
			hero_art = "ready"
			set_state(rules)
			return
	elif exchange.action == "bind_hound":
		await play_binding()
	elif exchange.action == "exploding_egg":
		await cast_egg(aimed_at)
	elif exchange.action == "dog_control":
		hero_art = "cast"
		var summon_pose := create_tween()
		summon_pose.tween_method(set_hero_frame, 0.0, 5.0, 0.20)
		await summon_pose.finished
		ally_hound_visible = true
		ally_hound_point = cell_center(rules.ally_hound_cell)
		impact(ally_hound_point, 0, true, false, "Ally Hound")
	elif exchange.action in ["moon", "moon_edge", "moon_link"]:
		await cast(aimed_at, exchange.action != "moon", exchange.set_trigger or exchange.action == "moon_link")
		mark_visible = rules.moon_mark
	elif exchange.action == "strike":
		hero_art = "cast"
		var rally := hero_point
		var lunge_to := rally.lerp(aimed_at, 0.42)
		var strike_in := create_tween().set_parallel()
		strike_in.tween_method(func(p: Vector2): hero_point = p; queue_redraw(), rally, lunge_to, 0.11)
		strike_in.tween_method(set_hero_frame, 0.0, 4.9, 0.11)
		await strike_in.finished
		impact(aimed_at, exchange.wolf_damage + exchange.hound_damage, true, false, "", direction)
		await get_tree().create_timer(0.045).timeout
		var strike_out := create_tween().set_parallel()
		strike_out.tween_method(func(p: Vector2): hero_point = p; queue_redraw(), lunge_to, rally, 0.11)
		strike_out.tween_method(set_hero_frame, 5.0, 7.9, 0.11)
		await strike_out.finished
		brew_stacks = rules.strong_strikes
	elif guarding:
		hero_art = "guard"
		var brace := create_tween()
		brace.tween_method(set_hero_frame, 6.0, 13.0, .20)
		await brace.finished
	elif has_cast_art:
		await play_effect(Art.CASTS[exchange.action], hero_point, 112, direction, gu_contact.bind(exchange)).finished
	if not guarding:
		hero_art = "ready"
	if not has_cast_art:
		exchange_cue.emit("player_contact")
	if exchange.wolf_damage > 0 or exchange.hound_damage > 0:
		if exchange.action in ["moon_edge", "moon_link"]:
			var empowered: bool = exchange.set_trigger or exchange.action == "moon_link"
			var clip: Dictionary = Art.CONTACTS.marked_edge if empowered else Art.CONTACTS.moon_edge
			play_effect(clip, aimed_at + Vector2(0, 12), 94 if empowered else 78, direction)
		if exchange.action != "strike":
			impact(aimed_at, exchange.wolf_damage + exchange.hound_damage, true, false, "", direction)
		var hit := create_tween()
		if exchange.hound_damage > 0:
			hit.tween_method(func(f: float): hound_frame = int(f); queue_redraw(), 12.0, 15.9, .18)
		else:
			hit.tween_method(set_wolf_frame, 12.0, 15.9, .18)
		await hit.finished
		if exchange.hound_damage > 0 and rules.live_hound() < 0:
			hound_visible = false
		hound_frame = 0
	var ally_events: Array = exchange.get("ally_events", [])
	if not ally_events.is_empty():
		await play_ally_events(ally_events)
	if not exchange.reaction.is_empty():
		exchange_cue.emit("enemy")
	if exchange.reaction == "advance":
		var approach := create_tween().set_parallel()
		approach.tween_method(func(p: Vector2): wolf_point = p; queue_redraw(), wolf_point, cell_center(rules.wolf), .24)
		var walk_start := 0.0 if room == 2 else 4.0
		approach.tween_method(set_wolf_frame, walk_start, walk_start + 3.99, .24)
		await approach.finished
	elif exchange.enemy_intent.kind in ["thunder", "poison", "wind", "seal_burst", "core_wave"] and not exchange.reaction.is_empty():
		await get_tree().create_timer(.16).timeout
		area_active = true
		queue_redraw()
		enemy_contact(exchange, hero_point + Vector2(0, -15), guarding)
		await get_tree().create_timer(.28).timeout
		area_active = false
	elif exchange.enemy_intent.kind == "flood" and not exchange.reaction.is_empty():
		await get_tree().create_timer(.16).timeout
		flood_active = true
		queue_redraw()
		enemy_contact(exchange, hero_point + Vector2(0, -15), guarding)
		await get_tree().create_timer(.32).timeout
		flood_active = false
	elif exchange.enemy_intent.kind == "fall" and not exchange.reaction.is_empty():
		var rubble := create_tween()
		rubble.tween_method(func(p: float): rubble_progress = p; queue_redraw(), 0.0, .64, .28)
		await rubble.finished
		rubble_progress = .75
		queue_redraw()
		enemy_contact(exchange, hero_point + Vector2(0, -15), guarding)
		await get_tree().create_timer(.20).timeout
		rubble_progress = 1.0
	elif exchange.reaction == "hound_advance":
		var step := create_tween().set_parallel()
		step.tween_method(func(p: Vector2): hound_point = p; queue_redraw(), hound_point, cell_center(rules.hound_cell), .21)
		step.tween_method(func(f: float): hound_frame = int(f); queue_redraw(), 4.0, 7.9, .21)
		await step.finished
	elif exchange.enemy_intent.kind == "nodo_hound" and not exchange.reaction.is_empty():
		await play_hound_lunge(exchange, guarding)
	elif exchange.enemy_intent.kind in ["shot", "nodo_shot"] and not exchange.reaction.is_empty():
		await storm_shot(cell_center(exchange.enemy_intent.cells[0]), exchange, guarding)
	elif exchange.reaction in ["heavy", "strike", "ambush", "miss"]:
		var start := wolf_point
		var target := cell_center(rules.hero) if exchange.reaction != "miss" else cell_center(exchange.hero_from)
		if exchange.enemy_intent.get("pattern") == "hound_rush" and exchange.reaction == "miss":
			target = cell_center(exchange.enemy_intent.cells.back())
		var vector := target - start
		var landing := target - vector.normalized() * minf(47, vector.length() * .42)
		var row: int = exchange.enemy_intent.get("row", -1)
		var charge_start := start
		var charge_end := landing
		if row >= 0:
			var first := cell_center(row * Rules.COLUMNS)
			var last := cell_center(row * Rules.COLUMNS + Rules.COLUMNS - 1)
			var rightward: bool = exchange.enemy_intent.direction > 0
			charge_start = first if rightward else last
			charge_end = last if rightward else first
			landing = Vector2(clampf(target.x, first.x, last.x), first.y)
		var windup := create_tween().set_parallel()
		var coil := 14.0 if room == 2 else 8.0
		windup.tween_method(set_wolf_frame, coil, coil, .18)
		var windup_end := charge_start if row >= 0 else start - vector.normalized() * 10
		windup.tween_method(func(p: Vector2): wolf_point = p; queue_redraw(), start, windup_end, .18)
		await windup.finished
		var attack := create_tween().set_parallel()
		attack.tween_method(func(p: Vector2): wolf_point = p; queue_redraw(), wolf_point, landing, .16)
		var strike_start := 14.0 if room == 2 else 8.0
		attack.tween_method(set_wolf_frame, strike_start, strike_start + (1.0 if room == 2 else 2.0), .16)
		await attack.finished
		enemy_contact(exchange, hero_point + (Vector2(0, -9) if guarding else Vector2.ZERO), guarding, true)
		var recover := create_tween()
		if row >= 0 and not landing.is_equal_approx(charge_end):
			recover.tween_method(func(p: Vector2): wolf_point = p; queue_redraw(), landing, charge_end, .17)
		recover.tween_method(func(p: Vector2): wolf_point = p; queue_redraw(), charge_end if row >= 0 else landing, start, .16)
		await recover.finished
	if guarding:
		var lower := create_tween()
		lower.tween_method(set_hero_frame, 14.0, 18.0, .18)
		await lower.finished
	set_state(rules)
