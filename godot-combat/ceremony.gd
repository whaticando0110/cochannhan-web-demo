extends Control

signal awakened(profile: Dictionary)
signal back_requested

const Rules = preload("res://awakening_rules.gd")
const Aperture = preload("res://aperture.gd")
const ThemeUI = preload("res://ui_theme.gd")
const CAVE = preload("res://assets/cave-tiles.png")
const FLOWERS = preload("res://assets/nguyet-lan-tiles.png")
const HOPE_ART = preload("res://assets/hy-vong-gu.png")
const SPRING = preload("res://assets/cave-spring.png")
const HERO = preload("res://assets/huyen-bao-travel.png")
const REU = preload("res://assets/ao-reu-travel.png")
const BOARD := Rect2(34, 144, 1132, 459)
const TILE := 51.0
const GOLD := ThemeUI.GOLD
const CYAN := ThemeUI.CYAN
const PALE := ThemeUI.PALE
const GREEN := ThemeUI.GREEN
const MUTE := ThemeUI.MUTE
const BACKDROP := ThemeUI.BG_DEEP
const TEXT := [
	"In ancient times, beasts called Predicaments hunted Renzu everywhere.",
	"Renzu traded his youth for Strength Gu, then his middle age for Wisdom Gu.",
	"When both abandoned him, a tiny Gu came and asked Renzu to give it his heart.",
	"Renzu agreed. Endless light shone from Hope Gu, driving back the Predicaments.",
	"Ever since, even in despair, humanity holds a spark of hope to press onward.",
]
const KEYS := {
	KEY_W: Vector2i.UP, KEY_UP: Vector2i.UP, KEY_A: Vector2i.LEFT, KEY_LEFT: Vector2i.LEFT,
	KEY_S: Vector2i.DOWN, KEY_DOWN: Vector2i.DOWN, KEY_D: Vector2i.RIGHT, KEY_RIGHT: Vector2i.RIGHT,
}

var hero_id := "huyen-bao"
var fixed_limit := 0
var state: Rules
var world_point := Vector2(1, 4)
var last_point := world_point
var remaining := 0.0
var duration := 1.0
var time := 0.0
var facing := 1
var route: Array[Vector2i] = []
var held: Array[int] = []
var heading: Label
var story: Label
var story_index := -1
var convergence := 0.0
var result_panel: Panel
var result_confirm: Button
var result: Dictionary


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	state = Rules.new(fixed_limit)
	ThemeUI.label(self, "GU YUE VILLAGE    /    MOON ORCHID CAVE", Rect2(34, 22, 870, 25), 16, CYAN)
	ThemeUI.label(self, "Awakening Ceremony", Rect2(32, 51, 830, 58), 46, GOLD, true)
	heading = ThemeUI.label(self, "0 steps  ·  Cross river", Rect2(810, 71, 354, 34), 20, PALE)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var back := ThemeUI.styled_button(self, "Back", Rect2(1001, 21, 165, 42), func(): back_requested.emit())
	back.name = "ceremony_back"
	ThemeUI.label(self, "Aptitude", Rect2(846, 108, 108, 22), 14, MUTE).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ThemeUI.styled_panel(self, Rect2(34, 614, 1132, 92), ThemeUI.PANEL_BG, ThemeUI.BORDER_JADE, 4, 1)
	ThemeUI.label(self, "THE LEGENDS OF RENZU", Rect2(50, 623, 320, 24), 14, GOLD)
	story = ThemeUI.label(self, "Cross the underground river at the shallows to begin the ceremony.", Rect2(50, 650, 1100, 48), 19, PALE)
	ThemeUI.label(self, "WASD / Arrow keys · Click a tile to move", Rect2(38, 716, 1122, 27), 15, MUTE)


func camera() -> float:
	return clampf((world_point.x + .5) * TILE - BOARD.size.x * .34, 0, Rules.WIDTH * TILE - BOARD.size.x)


func advance(point: Vector2i) -> void:
	var before: Vector2i = state.position
	if not state.step(point):
		return
	if point.x != before.x:
		facing = signi(point.x - before.x)
	last_point = world_point
	duration = state.seconds()
	remaining = duration
	var profile := Rules.profile_for(hero_id, state.depth)
	var rank := " · %s" % profile.grade if not profile.is_empty() else ""
	if state.depth == 10 or state.depth == 11:
		rank = " · Grade D"
	elif state.depth == 0:
		rank = " · Cross river"
	elif rank.is_empty():
		rank = " · Need 12 steps"
	heading.text = "%d steps%s" % [state.depth, rank]
	var line := -1
	if state.depth >= 34:
		line = 4
	elif state.depth >= 22:
		line = 3
	elif state.depth >= 12:
		line = 2
	elif state.depth >= 2:
		line = 1
	elif point.x >= 3:
		line = 0
	story_index = maxi(story_index, line)
	if story_index >= 0:
		story.text = TEXT[story_index]
		if state.limit - state.depth <= 4 and not state.finished():
			story.text += "  Your steps grow heavy."


func _process(delta: float) -> void:
	time += delta
	if remaining > 0.0:
		remaining = maxf(remaining - delta, 0)
		world_point = last_point.lerp(Vector2(state.position), 1.0 - remaining / duration)
	if remaining == 0.0 and result_panel == null:
		if state.finished():
			convergence += delta
			if convergence >= .62:
				show_result()
		elif not held.is_empty():
			advance(state.position + KEYS[held.back()])
		elif not route.is_empty():
			advance(route.pop_front())
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not KEYS.has(event.keycode) or result_panel != null:
		return
	if event.pressed and not event.echo:
		route.clear()
		held.erase(event.keycode)
		held.append(event.keycode)
	elif not event.pressed:
		held.erase(event.keycode)
	get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if result_panel != null:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and BOARD.has_point(event.position):
		var target := (Vector2(event.position) - BOARD.position + Vector2(camera(), 0)) / TILE
		held.clear()
		route = state.path_to(Vector2i(target.floor()))
		accept_event()


func tile_art(atlas: Texture2D, src: Vector2, atlas_size: float, point: Vector2, span: float, tint: Color = Color.WHITE) -> void:
	draw_texture_rect_region(atlas, Rect2(point, Vector2.ONE * span), Rect2(src * atlas_size, Vector2.ONE * atlas_size), tint)


func draw_chevron(center: Vector2, half_size: Vector2, tone: Color, width: float = 2.0) -> void:
	draw_polyline(PackedVector2Array([
		center + Vector2(-half_size.x, -half_size.y),
		center + Vector2(half_size.x, 0.0),
		center + Vector2(-half_size.x, half_size.y),
	]), tone, width, true)


func draw_aptitude_bar() -> void:
	var thresholds := [[0, 19], [19, 29], [29, 39], [39, 49]]
	var tier_unlocks: Array[int] = [12, 20, 30, 40]
	var bar_start := Vector2(964, 115)
	var seg_width := 46.0
	var gap := 4.0
	for index in range(thresholds.size()):
		var span: Array = thresholds[index]
		var box := Rect2(bar_start + Vector2((seg_width + gap) * index, 0), Vector2(seg_width, 7))
		draw_rect(box, Color("#20302b"))
		var low := float(span[0])
		var high := float(span[1])
		var ratio := clampf((float(state.depth) - low) / (high - low), 0.0, 1.0)
		if ratio > 0.0:
			var reached_tier: bool = state.depth >= tier_unlocks[index]
			var fill_tone := GOLD if index == 3 and reached_tier else (CYAN if reached_tier else GREEN)
			draw_rect(Rect2(box.position, Vector2(box.size.x * ratio, box.size.y)), fill_tone)
		draw_rect(box, Color("#4a6158"), false, 1.0)


func draw_map() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKDROP)
	draw_aptitude_bar()
	var offset := camera()
	var first := floori(offset / TILE)
	var last := mini(Rules.WIDTH - 1, ceili((offset + BOARD.size.x) / TILE))
	for y in range(Rules.HEIGHT):
		for x in range(first, last + 1):
			var p := BOARD.position + Vector2(x * TILE - offset, y * TILE)
			var rect := Rect2(p, Vector2.ONE * TILE)
			var v := (x * 13 + y * 11 + x * y) % 12
			var cell := Vector2i(x, y)
			var kind := Rules.terrain(cell)
			var src: Vector2
			var tile_tint := Color("#dbe5e0")
			match kind:
				"bank":
					src = Vector2(v % 3, 1)
				"ford":
					src = Vector2(x + 2, 1)
					tile_tint = Color("#e8f2ed")
				"water":
					src = Vector2(3 + v % 2, 1)
					tile_tint = Color("#d2e8f2")
				"garden":
					src = Vector2(4 + v % 2 if y == 4 else v % 4, 2)
					tile_tint = Color("#e3efe9") if y == 4 else Color("#bfd2ca")
				_:
					src = Vector2(v % 3, 0)
					tile_tint = Color("#adbcb6")
			tile_art(CAVE, src, 32, p, TILE, tile_tint)
			if y in [1, 7]:
				tile_art(CAVE, Vector2(3 + v % 3 if y == 1 else 6 + v % 2, 0), 32, p, TILE, Color("#c8d6d0"))
			if kind == "ford":
				draw_chevron(rect.get_center(), Vector2(4, 6), Color("#bdeed070"), 1.8)
			elif kind == "water":
				var shimmer := sin(time * 2.5 + float(x + y)) * 2.0
				draw_line(p + Vector2(10 + shimmer, 25), p + Vector2(34 + shimmer, 25), Color("#8fd4e855"), 1.5)
			elif kind == "garden" and x < 55 and y in [2, 3, 5, 6] and (x * 5 + y * 3) % 3 != 1:
				var accent := TILE * 0.72
				tile_art(FLOWERS, Vector2((x + y) % 4, 0), 32,
					p + Vector2((TILE - accent) * 0.5, TILE - accent - 2.0), accent, Color(0.86, 0.94, 0.96, 0.82))
			if cell in Rules.HOPE and cell not in state.gathered:
				var pulse := 0.5 + 0.5 * sin(time * 3.4 + float(x))
				var fly := rect.get_center() + Vector2(sin(time * 2.4 + x) * 3.0, cos(time * 3.1 + x) * 3.0)
				draw_circle(fly, 15.0 + pulse * 3.0, Color(0.55, 0.88, 0.86, 0.08 + 0.05 * pulse))
				draw_circle(fly, 9.0 + pulse * 1.5, Color(0.65, 0.95, 0.92, 0.16 + 0.06 * pulse))
				tile_art(HOPE_ART, Vector2(floori(time * 8) % 4, 0), 16, fly - Vector2(13, 13), 26)
	if last >= 55:
		draw_texture_rect(SPRING, Rect2(BOARD.position + Vector2(55 * TILE - offset, 2 * TILE), Vector2(2, 5) * TILE), false)
	elif not state.finished() and result_panel == null:
		draw_chevron(Vector2(BOARD.end.x - 16.0, BOARD.position.y + 4.5 * TILE), Vector2(5, 8), Color("#a9e2bb96"), 2.0)
	if not route.is_empty():
		for step_index in range(route.size()):
			var step_center := BOARD.position + (Vector2(route[step_index]) + Vector2(.5, .5)) * TILE - Vector2(offset, 0)
			if step_index == route.size() - 1:
				draw_colored_polygon(PackedVector2Array([
					step_center + Vector2(0, -5), step_center + Vector2(5, 0),
					step_center + Vector2(0, 5), step_center + Vector2(-5, 0),
				]), GREEN)
			else:
				draw_circle(step_center, 2.5, Color("#a9e2bb80"))
	var center := BOARD.position + (world_point + Vector2(.5, .5)) * TILE - Vector2(offset, 0)
	draw_set_transform(center + Vector2(0, 14), 0, Vector2(1, .30))
	draw_circle(Vector2.ZERO, 16.0, Color("#06110ec8"))
	draw_arc(Vector2.ZERO, 16.0, 0, TAU, 24, GREEN, 1.5, true)
	draw_set_transform(center, 0, Vector2(facing, 1))
	var anim := mini(7, floori(8.0 * (1 - remaining / duration))) if remaining > 0 else 0
	var bob := sin(time * 3.0) * 0.8 if remaining == 0.0 else 0.0
	tile_art(REU if hero_id == "ao-reu" else HERO, Vector2(anim, 0), 64, Vector2(-50, -72 + bob), 100)
	draw_set_transform(Vector2.ZERO)
	for i in range(state.gathered.size()):
		var orbit := Vector2.from_angle(time * 2.2 + i * TAU / state.gathered.size())
		var fly := center + Vector2(orbit.x * 30, orbit.y * 15 - 16)
		tile_art(HOPE_ART, Vector2(floori(time * 8 + i) % 4, 0), 16, fly - Vector2(8, 8), 16, Color(1, 1, 1, 0.9))
	if convergence > 0.0 and result_panel == null:
		var progress := clampf(convergence / .62, 0, 1)
		draw_arc(center - Vector2(0, 22), 14.0 + 26.0 * progress, 0, TAU, 36, Color(CYAN, 1.0 - progress * 0.35), 1.8, true)
	draw_rect(Rect2(0, BOARD.position.y, BOARD.position.x, BOARD.size.y), BACKDROP)
	draw_rect(Rect2(BOARD.end.x, BOARD.position.y, 34, BOARD.size.y), BACKDROP)
	draw_rect(BOARD, ThemeUI.BORDER_JADE, false, 1.5)


func _draw() -> void:
	if state != null:
		draw_map()


func show_result() -> void:
	result = Rules.profile_for(hero_id, state.depth)
	held.clear()
	route.clear()
	var shade := ColorRect.new()
	shade.color = Color("#0a1210cc")
	shade.size = size
	add_child(shade)
	result_panel = ThemeUI.styled_panel(self, Rect2(290, 158, 620, 444), Color("#152520"), ThemeUI.BORDER_GOLD, 6, 1)
	ThemeUI.label(result_panel, "Aperture Awakened", Rect2(34, 24, 552, 50), 36, GOLD, true)
	var aperture := Aperture.new()
	aperture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aperture.position = Vector2(30, 102)
	aperture.size = Vector2(194, 194)
	aperture.target = result.sea_pct / 100.0
	result_panel.add_child(aperture)
	ThemeUI.label(result_panel, "%s  ·  %d steps" % [result.grade, result.depth], Rect2(242, 102, 348, 34), 24, PALE)
	ThemeUI.label(result_panel, "Green Copper Primeval Sea  %d%%" % result.sea_pct, Rect2(242, 144, 348, 32), 21, CYAN)
	ThemeUI.label(result_panel, "Starting capacity: %d PE" % result.max_qi, Rect2(242, 186, 348, 30), 18, PALE)
	var leaf_word := "Vitality Leaf" if int(result.leaves) == 1 else "Vitality Leaves"
	ThemeUI.label(result_panel, "Carried: %d primeval stones · %d %s" % [result.stones, result.leaves, leaf_word],
		Rect2(242, 226, 348, 44), 16, GREEN)
	ThemeUI.label(result_panel, result.trait, Rect2(242, 278, 348, 54), 15, MUTE)
	result_confirm = ThemeUI.styled_button(result_panel, "Begin Journey", Rect2(36, 354, 548, 52), Callable(), true, 20)
	result_confirm.pressed.connect(func(): awakened.emit(result))
	result_confirm.grab_focus()
