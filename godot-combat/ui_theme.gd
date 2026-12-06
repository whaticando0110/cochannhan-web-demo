extends RefCounted

const Art = preload("res://combat_art.gd")
const MOON_TEX = preload("res://assets/nguyet-quang.png")
const HOPE_TEX = preload("res://assets/hy-vong-gu.png")
const LEAF_TEX = preload("res://assets/gu-review/sinh-co-diep-icon.png")

const BG_DEEP := Color("#0d1614")
const PANEL_BG := Color("#14221d")
const PANEL_ALT := Color("#192b24")
const PANEL_DARK := Color("#0f1a17")
const GOLD := Color("#f1d89f")
const BORDER_GOLD := Color("#b89b67")
const BORDER_JADE := Color("#4e7665")
const CYAN := Color("#91d8db")
const GREEN := Color("#a9e2bb")
const PALE := Color("#d5e4db")
const MUTE := Color("#8ea398")
const DANGER := Color("#ef937e")

const REALM_COLORS := {
	1: {"sea": Color("#48b996"), "foam": Color("#bdf3de"), "name": "Rank 1 · Green Copper"},
	2: {"sea": Color("#d9655c"), "foam": Color("#f9c3b8"), "name": "Rank 2 · Red Steel"},
	3: {"sea": Color("#9bdce8"), "foam": Color("#eafaff"), "name": "Rank 3 · White Silver"},
	4: {"sea": Color("#edc46a"), "foam": Color("#fff0be"), "name": "Rank 4 · Inheritance"},
}


static func serif_font() -> Font:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Cambria", "Georgia", "Times New Roman"])
	return font


static func label(parent: Control, text_value: String, bounds: Rect2, font_size: int, tint: Color = PALE, serif: bool = false) -> Label:
	var node := Label.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", tint)
	if serif:
		node.add_theme_font_override("font", serif_font())
	node.position = bounds.position
	node.size = bounds.size
	node.text = text_value
	parent.add_child(node)
	node.position = bounds.position
	node.size = bounds.size
	return node


static func styled_panel(parent: Control, bounds: Rect2, fill: Color = PANEL_BG, border: Color = BORDER_JADE, corner: int = 4, border_px: int = 1) -> Panel:
	var box := Panel.new()
	box.position = bounds.position
	box.size = bounds.size
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_px)
	style.set_corner_radius_all(corner)
	box.add_theme_stylebox_override("panel", style)
	parent.add_child(box)
	return box


static func apply_button_theme(button: Button, primary: bool = false, radius: int = 4) -> void:
	var bg := Color("#233a30") if primary else Color("#182822")
	var edge := BORDER_GOLD if primary else Color("#537667")
	var hover_bg := Color("#2c4a3c") if primary else Color("#20362e")
	var hover_edge := GOLD if primary else Color("#8ab09d")
	for state_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(radius)
		style.set_border_width_all(1)
		match state_name:
			"normal":
				style.bg_color = bg
				style.border_color = edge
			"hover":
				style.bg_color = hover_bg
				style.border_color = hover_edge
			"pressed":
				style.bg_color = hover_bg.darkened(0.14)
				style.border_color = GOLD
			"focus":
				style.bg_color = hover_bg
				style.border_color = GOLD
				style.set_border_width_all(2)
			"disabled":
				style.bg_color = Color("#121c19")
				style.border_color = Color("#2b3b35")
		button.add_theme_stylebox_override(state_name, style)
	button.add_theme_color_override("font_color", GOLD if primary else PALE)
	button.add_theme_color_override("font_hover_color", GOLD)
	button.add_theme_color_override("font_pressed_color", Color("#fff2cc"))
	button.add_theme_color_override("font_focus_color", GOLD)
	button.add_theme_color_override("font_disabled_color", Color("#5c6d66"))


static func styled_button(parent: Control, caption: String, bounds: Rect2, on_press: Callable = Callable(), primary: bool = false, font_size: int = 18) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = bounds.position
	button.size = bounds.size
	button.add_theme_font_size_override("font_size", font_size)
	apply_button_theme(button, primary)
	if on_press.is_valid():
		button.pressed.connect(on_press)
	parent.add_child(button)
	return button


static func styled_option(select: OptionButton) -> void:
	apply_button_theme(select, false)
	select.add_theme_color_override("font_color", PALE)


static func realm_colors(realm: int) -> Dictionary:
	return REALM_COLORS.get(clampi(realm, 1, 4), REALM_COLORS[1])


static func make_badge(parent: Control, item_id: String, at: Vector2, span: float = 38.0, tooltip: String = "") -> Control:
	var badge := BadgeControl.new()
	badge.item_id = item_id
	badge.position = at
	badge.size = Vector2(span, span)
	badge.tooltip_text = tooltip
	badge.mouse_filter = Control.MOUSE_FILTER_STOP if not tooltip.is_empty() else Control.MOUSE_FILTER_IGNORE
	parent.add_child(badge)
	return badge


static func make_hp_meter(parent: Control, bounds: Rect2, tint: Color = Color("#4cb983")) -> Control:
	var meter := HpMeterControl.new()
	meter.position = bounds.position
	meter.size = bounds.size
	meter.bar_tint = tint
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(meter)
	return meter


static func make_qi_orbs(parent: Control, at: Vector2, radius: float = 8.0, gap: float = 6.0, width: float = 276.0) -> Control:
	var orbs := QiOrbsControl.new()
	orbs.position = at
	orbs.radius = radius
	orbs.gap = gap
	orbs.size = Vector2(width, radius * 2.4)
	orbs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(orbs)
	return orbs


class BadgeControl extends Control:
	var item_id := ""
	var highlighted := false

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var box := Rect2(Vector2.ZERO, size)
		var bg := Color("#182b24")
		var border := BORDER_GOLD if highlighted else Color("#527466")
		draw_rect(box, bg)
		draw_rect(box, border, false, 1.5 if highlighted else 1.0)
		var pad := size.x * 0.14
		var inner := Rect2(Vector2(pad, pad), size - Vector2(pad, pad) * 2.0)
		if item_id in Art.ICONS:
			draw_texture_rect(Art.ICONS[item_id], inner, false)
			return
		match item_id:
			"moon":
				draw_texture_rect_region(MOON_TEX, inner, Rect2(0, 0, 32, 32), Color("#cbeeff"))
			"moon_link":
				draw_texture_rect(Art.ICONS["moon_edge"], inner, false)
				draw_texture_rect_region(MOON_TEX, Rect2(inner.position + Vector2(inner.size.x * 0.25, 0), inner.size * 0.72), Rect2(0, 0, 32, 32), Color("#fff2b2d8"))
			"small_light":
				draw_texture_rect_region(HOPE_TEX, inner, Rect2(0, 0, 16, 16), Color("#fff5bd"))
			"white_light":
				draw_texture_rect(Art.ICONS["white_jade"], inner, false)
				draw_arc(size * 0.5, size.x * 0.36, 0.0, TAU, 24, Color("#d4fff2"), 1.5, true)
			"white_boar":
				var c := size * 0.5
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, 5), c + Vector2(-4, -6), c + Vector2(2, -7), c + Vector2(8, 2), c + Vector2(1, 7)
				]), Color("#e6dfd0"))
				draw_polyline(PackedVector2Array([c + Vector2(2, 2), c + Vector2(10, -5), c + Vector2(8, 2)]), Color("#fff8e8"), 2.0)
			"fish_scale":
				for row in range(2):
					for col in range(2):
						var p := size * 0.35 + Vector2(col * size.x * 0.26, row * size.y * 0.26)
						draw_arc(p, size.x * 0.18, 0.0, PI, 12, Color("#8cd3e8"), 2.0)
			"wine_set":
				var c := size * 0.5
				draw_circle(c + Vector2(0, 3), size.x * 0.24, Color("#a35f39"))
				draw_circle(c + Vector2(0, -4), size.x * 0.15, Color("#d1844e"))
				draw_rect(Rect2(c + Vector2(-3, -10), Vector2(6, 4)), Color("#f1d89f"))
			"dog_control":
				var c := size * 0.5
				draw_circle(c, size.x * 0.30, Color("#40311d"))
				draw_arc(c, size.x * 0.30, 0.0, TAU, 20, GOLD, 2.0)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-5, 3), c + Vector2(-4, -5), c + Vector2(0, -2), c + Vector2(4, -5), c + Vector2(5, 3), c + Vector2(0, 6)
				]), GOLD)
			"paper_crane":
				var c := size * 0.5
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, 1), c + Vector2(0, -8), c + Vector2(9, -1), c + Vector2(0, 6)
				]), Color("#d6eef8"))
				draw_line(c + Vector2(-9, 1), c + Vector2(9, -1), Color("#6aa0bc"), 1.5)
			"exploding_egg":
				var c := size * 0.5
				draw_circle(c, size.x * 0.28, Color("#993927"))
				draw_circle(c + Vector2(-2, -3), size.x * 0.14, Color("#ec8352"))
				draw_arc(c, size.x * 0.28, 0.0, TAU, 20, Color("#ffbe78"), 1.5)
			"vital_leaf":
				draw_texture_rect(LEAF_TEX, inner, false)
			"reed_boots":
				var c := size * 0.5
				draw_polyline(PackedVector2Array([c + Vector2(-6, -7), c + Vector2(-6, 5), c + Vector2(7, 5)]), Color("#8dcf96"), 3.0)
			"jade_token":
				var c := size * 0.5
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(7, 0), c + Vector2(0, 9), c + Vector2(-7, 0)]), Color("#77c9a6"))
			"essence_pin":
				var c := size * 0.5
				draw_line(c + Vector2(-8, 7), c + Vector2(7, -8), CYAN, 2.5)
				draw_circle(c + Vector2(7, -8), 3.0, GOLD)
			"elite_fang":
				var c := size * 0.5
				draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -8), c + Vector2(6, -6), c + Vector2(-2, 9)]), Color("#efe3c4"))
			"wind_seal":
				var c := size * 0.5
				draw_arc(c, size.x * 0.28, 0.2, PI * 1.6, 16, Color("#9bdce8"), 2.0)
			"pulse_pearl":
				var c := size * 0.5
				draw_circle(c, size.x * 0.24, Color("#d48ea6"))
				draw_arc(c, size.x * 0.30, 0.0, TAU, 20, GOLD, 1.5)
			"iron_hide":
				var c := size * 0.5
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -7), c + Vector2(7, -7), c + Vector2(6, 3), c + Vector2(0, 9), c + Vector2(-6, 3)]), Color("#8e9ba0"))
			"hound_crest":
				var c := size * 0.5
				draw_circle(c, size.x * 0.32, Color("#564021"))
				draw_arc(c, size.x * 0.32, 0.0, TAU, 20, GOLD, 2.0)
			"crane_crest":
				var c := size * 0.5
				draw_circle(c, size.x * 0.32, Color("#1f4556"))
				draw_arc(c, size.x * 0.32, 0.0, TAU, 20, CYAN, 2.0)
			"blast_crest":
				var c := size * 0.5
				draw_circle(c, size.x * 0.32, Color("#5c261c"))
				draw_arc(c, size.x * 0.32, 0.0, TAU, 20, Color("#ffaa6c"), 2.0)
			_:
				draw_circle(size * 0.5, size.x * 0.22, GOLD)


class HpMeterControl extends Control:
	var current := 48
	var maximum := 48
	var preview_loss := 0
	var preview_heal := 0
	var bar_tint := Color("#4cb983")

	func set_values(hp_val: int, max_val: int, loss_val: int = 0, heal_val: int = 0) -> void:
		current = maxi(0, hp_val)
		maximum = maxi(1, max_val)
		preview_loss = clampi(loss_val, 0, current)
		preview_heal = clampi(heal_val, 0, maximum - current)
		queue_redraw()

	func _draw() -> void:
		var box := Rect2(Vector2.ZERO, size)
		draw_rect(box, Color("#0d1513"))
		var fill_ratio := clampf(float(current) / float(maximum), 0.0, 1.0)
		var fill_w := (size.x - 2.0) * fill_ratio
		if fill_w > 0.0:
			draw_rect(Rect2(Vector2(1, 1), Vector2(fill_w, size.y - 2.0)), bar_tint)
		if preview_loss > 0:
			var loss_w := (size.x - 2.0) * (float(preview_loss) / float(maximum))
			var start_x := 1.0 + maxf(0.0, fill_w - loss_w)
			draw_rect(Rect2(Vector2(start_x, 1), Vector2(minf(loss_w, fill_w), size.y - 2.0)), Color("#e36d59"))
		elif preview_heal > 0:
			var heal_w := (size.x - 2.0) * (float(preview_heal) / float(maximum))
			draw_rect(Rect2(Vector2(1.0 + fill_w, 1), Vector2(heal_w, size.y - 2.0)), Color("#8af0b6a8"))
		draw_rect(box, Color("#49685a"), false, 1.0)


class QiOrbsControl extends Control:
	var qi := 4
	var max_qi := 4
	var realm := 1
	var preview_qi := -1
	var radius := 8.0
	var gap := 6.0

	func set_values(cur: int, cap: int, rank: int = 1, after: int = -1) -> void:
		qi = maxi(0, cur)
		max_qi = maxi(1, cap)
		realm = rank
		preview_qi = after
		queue_redraw()

	func _draw() -> void:
		var palette: Dictionary = REALM_COLORS.get(clampi(realm, 1, 4), REALM_COLORS[1])
		var sea: Color = palette.sea
		var foam: Color = palette.foam
		var natural_span := maxf(1.0, float(max_qi) * (radius * 2.0 + gap) - gap)
		var fit := 1.0 if (natural_span + 4.0) <= size.x else maxf(0.45, (size.x - 4.0) / natural_span)
		var draw_r := radius * fit
		var draw_gap := gap * fit
		var step := draw_r * 2.0 + draw_gap
		for index in range(max_qi):
			var center := Vector2(draw_r + 2.0 + index * step, size.y * 0.5)
			var filled := index < qi
			var pending := preview_qi >= 0 and index < preview_qi and not filled
			var spending := preview_qi >= 0 and index >= preview_qi and filled
			draw_circle(center, draw_r, Color("#111b19"))
			if filled and not spending:
				draw_circle(center, draw_r - 1.5, sea)
				draw_circle(center + Vector2(-draw_r * 0.28, -draw_r * 0.28), draw_r * 0.28, foam)
			elif spending:
				draw_circle(center, draw_r - 1.5, Color(sea.r, sea.g, sea.b, 0.35))
				draw_arc(center, draw_r, 0.0, TAU, 16, GOLD, 1.5, true)
			elif pending:
				draw_circle(center, draw_r - 1.5, Color(foam.r, foam.g, foam.b, 0.55))
			draw_arc(center, draw_r, 0.0, TAU, 18, foam if (filled and not spending) else Color("#3e5950"), 1.5, true)
