extends Control

signal action_committed
signal battle_finished
signal training_requested
signal gu_book_requested
signal training_setup_requested
signal map_requested

const Rules = preload("res://battle_rules.gd")
const Pack = preload("res://kennel_pack.gd")
const Art = preload("res://combat_art.gd")
const Gu = preload("res://gu_catalog.gd")
const Goods = preload("res://waypoint_goods.gd")
const Arena = preload("res://arena.gd")
const RunData = preload("res://run_state.gd")
const ThemeUI = preload("res://ui_theme.gd")

const PORTRAIT_HERO = preload("res://assets/huyen-bao-selection.png")
const PORTRAIT_REU = preload("res://assets/ao-reu-selection.png")

const GOLD := ThemeUI.GOLD
const IVORY := ThemeUI.PALE
const MUTE := ThemeUI.MUTE
const GREEN := ThemeUI.GREEN
const CYAN := ThemeUI.CYAN
const RED := ThemeUI.DANGER

var state: Rules = Rules.new()
var run: RunData
var room_title := "Rìa rừng Thanh Mao"
var enemy_name := "Điện Lang"
var hero_name := "Cổ sư Huyền bào"
var grade := "Đinh đẳng"
var skin := "huyen-bao"
var room := 0
var training: Dictionary = {}
var field: Arena
var turn_label: Label
var quick_step_label: Label
var hp_label: Label
var qi_label: Label
var wolf_label: Label
var intent_name: Label
var intent_copy: Label
var report_label: Label
var hint_label: Label
var wards_label: Label
var hp_meter: Control
var qi_orbs: Control
var wolf_meter: Control
var lead_target: Button
var hound_target: Button
var aiming_at_hound := false
var pack_choice := 0
var pack_order := ""
var pack_buttons: Array[Button] = []
var reset_button: Button
var training_button: Button
var gu_book_button: Button
var actions := {}
var report: Array[String] = []
var busy := false
var selecting := false
var target_cell := -1
var hp_at_contact := -1


func _ready() -> void:
	build_hud()
	if run == null:
		reset_battle()
	else:
		show_battle()


func configure(current_run: RunData) -> void:
	run = current_run
	state = run.battle
	var floor_data: Dictionary = run.current_stage()
	var known_grade := "%s · Nguyên Hải %d%%" % [run.profile.grade, run.profile.sea_pct]
	var arena_room := int(floor_data.get("room", 0))
	configure_identity(floor_data, arena_room, run.profile.hero, known_grade)


func configure_training(settings: Dictionary) -> void:
	training = settings.duplicate()
	configure_identity(training.stage, training.room, training.hero, training.grade)
	state = training_battle()


func training_battle() -> Rules:
	return RunData.battle_for(training.stage, 0, training.hp, training.qi, training.max_qi, 0, training, training.tactic, true)


func configure_identity(stage: Dictionary, arena_room: int, chosen_skin: String, starting_grade: String) -> void:
	room_title = stage.name
	enemy_name = stage.enemy
	room = arena_room
	skin = chosen_skin
	grade = starting_grade
	hero_name = "Cổ sư Áo rêu" if skin == "ao-reu" else "Cổ sư Huyền bào"


func label(text_value: String, x: float, y: float, w: float, h: float, text_size: int,
		tint: Color = IVORY, serif: bool = false) -> Label:
	return ThemeUI.label(self, text_value, Rect2(x, y, w, h), text_size, tint, serif)


func panel(x: float, y: float, w: float, h: float, tint: Color = ThemeUI.PANEL_BG, border: Color = ThemeUI.BORDER_JADE) -> Panel:
	var box := ThemeUI.styled_panel(self, Rect2(x, y, w, h), tint, border, 4, 1)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box


func button(caption: String, x: float, y: float, w: float, h: float, primary: bool = false) -> Button:
	return ThemeUI.styled_button(self, caption, Rect2(x, y, w, h), Callable(), primary, 16)


func draw_hero_portrait(parent: Control, at: Vector2) -> void:
	var frame := ThemeUI.styled_panel(parent, Rect2(at, Vector2(56, 56)), Color("#0d1715"), ThemeUI.BORDER_GOLD, 4, 1)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := PORTRAIT_REU if skin == "ao-reu" else PORTRAIT_HERO
	var sprite := TextureRect.new()
	var region := AtlasTexture.new()
	region.atlas = tex
	region.region = Rect2(Vector2(tex.get_width() * 0.25, tex.get_height() * 0.20), Vector2(tex.get_width() * 0.50, tex.get_height() * 0.55))
	sprite.texture = region
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.position = Vector2(3, 3)
	sprite.size = Vector2(50, 50)
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(sprite)


func build_hud() -> void:
	draw_backdrop()
	var area := "NAM CƯƠNG · BÁCH XOA SƠN"
	if state.tactic in ["kennel", "kennel_pack", "kennel_boss", "tin_guardian", "bao_volcano"]:
		area = "PHÚC ĐỊA TAM VƯƠNG"
	elif run != null:
		area = "CHƯƠNG %d · %s" % [state.realm, ThemeUI.realm_colors(state.realm).name.to_upper()]
	elif state.tactic in ["", "ravine", "elite", "king"]:
		area = "THANH MAO SƠN"
	label("CỔ CHÂN NHÂN  /  " + area, 36, 18, 640, 26, 15, GREEN)
	label(room_title, 34, 44, 790, 52, 42, GOLD, true)

	var mode := "Chiến đấu theo lượt"
	if state is Pack:
		mode = "Khuyển Vương · Vòng %d" % (state as Pack).round_number
	elif run != null:
		var node: Dictionary = run.current_node()
		mode = str(node.get("badge", "Trận chiến"))
	elif not training.is_empty():
		mode = "Luyện trận"
	label("%s  ·  %s" % [mode, enemy_name], 38, 104, 520, 26, 18, MUTE)

	turn_label = label("", 660, 102, 178, 30, 19, GOLD, true)
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	reset_button = button("Chơi lại trận", 1006, 36, 160, 44)
	reset_button.visible = run == null
	reset_button.pressed.connect(reset_battle)
	if run != null:
		gu_book_button = button("Không Khiếu", 856, 36, 140, 44, true)
		gu_book_button.name = "open_gu_book"
		gu_book_button.pressed.connect(func(): gu_book_requested.emit())
		training_button = button("Bản đồ", 1006, 36, 160, 44)
		training_button.name = "open_map"
		training_button.pressed.connect(func(): map_requested.emit())
	elif not training.is_empty():
		training_button = button("Đổi thiết lập", 836, 36, 160, 44)
		training_button.pressed.connect(func(): training_setup_requested.emit())

	panel(33, 146, 806, 482, ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
	field = Arena.new()
	field.room = room
	field.skin = skin
	field.position = Vector2(34, 148)
	field.size = Vector2(803, 477)
	add_child(field)
	field.cell_selected.connect(select_cell)
	field.cell_focused.connect(inspect_cell)
	field.exchange_cue.connect(show_exchange)

	# Hero status card
	var hero_card := panel(860, 146, 306, 182, ThemeUI.PANEL_BG, ThemeUI.BORDER_JADE)
	draw_hero_portrait(hero_card, Vector2(14, 12))
	label(hero_name, 940, 154, 214, 28, 22, GOLD, true)
	label(grade, 940, 182, 214, 20, 13, MUTE)
	quick_step_label = label("Bước nhẹ 1 ô: Sẵn sàng", 940, 201, 214, 20, 13, CYAN)

	label("Sinh lực", 874, 220, 120, 24, 15, IVORY)
	hp_label = label("", 1044, 220, 108, 24, 15, GREEN)
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_meter = ThemeUI.make_hp_meter(hero_card, Rect2(14, 99, 278, 10), Color("#46b57e"))

	label("Chân nguyên", 874, 255, 140, 24, 15, IVORY)
	qi_label = label("", 1044, 255, 108, 24, 15, ThemeUI.realm_colors(state.realm).foam)
	qi_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	qi_orbs = ThemeUI.make_qi_orbs(hero_card, Vector2(14, 130), 6.8, 4.5)

	# Relics badges strip inside hero card
	if not state.relics.is_empty():
		var rx := 14.0
		for rid in state.relics.slice(0, 6):
			var info: Array = Goods.RELICS.get(str(rid), [str(rid), ""])
			ThemeUI.make_badge(hero_card, str(rid), Vector2(rx, 152), 22.0, "%s: %s" % [info[0], info[1]])
			rx += 26.0

	# Enemy status & intent card
	var enemy_border := Color("#916254")
	panel(860, 334, 306, 148, Color("#241e1d"), enemy_border)
	if state.tactic not in ["nodo", "kennel_boss"] and not state is Pack:
		label(enemy_name, 874, 342, 198, 26, 20, GOLD, true)
	wolf_label = label("", 1054, 346, 98, 22, 15, RED)
	wolf_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	wolf_meter = ThemeUI.make_hp_meter(self, Rect2(874, 372, 278, 10), Color("#cf6553"))

	if state is Pack:
		wolf_label.hide()
		wolf_meter.hide()
		for index in range(2):
			var selector := button("", 874 + index * 142, 342, 134, 42)
			selector.name = "select_pack_dog_%d" % index
			selector.add_theme_font_size_override("font_size", 14)
			selector.pressed.connect(select_pack_dog.bind(index))
			pack_buttons.append(selector)
	elif state.tactic in ["nodo", "kennel_boss"] and state.live_hound() >= 0:
		wolf_label.hide()
		wolf_meter.hide()
		lead_target = button("", 874, 342, 134, 42)
		lead_target.name = "target_controller"
		lead_target.pressed.connect(aim_enemy.bind(false))
		hound_target = button("", 1016, 342, 134, 42)
		hound_target.name = "target_hound"
		hound_target.pressed.connect(aim_enemy.bind(true))

	intent_name = label("", 874, 390, 278, 24, 19, RED, true)
	intent_copy = label("", 874, 416, 278, 58, 14, IVORY)

	# Battle log & active effects card
	panel(860, 488, 306, 140, ThemeUI.PANEL_BG, ThemeUI.BORDER_JADE)
	label("Diễn biến", 874, 496, 120, 26, 21, GOLD, true)
	wards_label = label("", 874, 524, 278, 22, 13, GREEN)
	report_label = label("", 874, 548, 278, 76, 14, MUTE)
	report_label.max_lines_visible = 4
	report_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	# Build dynamic action deck from actually equipped slots
	var descriptions: Array = [
		["move", "1  Di chuyển\n1 ô giữ lượt · %d ô" % state.movement_range()],
	]
	if state is Pack:
		descriptions.append_array([
			["dog_move", "2  Điều chó\nTối đa %d ô" % Pack.DOG_STEPS],
			["bind_hound", "3  Ngự Khuyển\nTầm %d · −%d CN" % [Rules.BIND_RANGE, Rules.BIND_COST]],
			["dog_bite", "5  Lệnh táp\nÁp sát và cắn"],
		])
		if (state as Pack).round_number >= 6:
			descriptions.append(["dog_cover", "7  Yểm hộ\nĐổi chỗ"])
	elif state.tactic == "kennel":
		descriptions.append(["bind_hound", "3  Ngự Khuyển Cổ\nTầm %d · −%d CN" % [Rules.BIND_RANGE, Rules.BIND_COST]])
	else:
		descriptions.append(["strike", "2  Tay không\n%d ST · +1 CN" % (Rules.STRIKE_DAMAGE + state.strike_bonus)])

	# Slot 3: Equipped Attack Gu (if any)
	var atk := state.attack_gu
	if atk == "moon":
		descriptions.append(["moon", "3  Nguyệt Quang\nTầm %d · −%d CN" % [Rules.MOON_RANGE + state.attack_range_bonus(), Rules.MOON_COST]])
	elif atk == "moon_edge":
		descriptions.append(["moon_edge", "3  Nguyệt Mang\nTầm %d · −%d CN" % [Gu.MOON_EDGE_RANGE + state.attack_range_bonus(), Gu.MOON_EDGE_COST]])
	elif atk == "exploding_egg":
		descriptions.append(["exploding_egg", "3  Bạo Trứng Cổ\nNổ lan · −%d CN" % Gu.EGG_COST])

	descriptions.append(["guard", "4  Thủ thế\nGiảm %d%% · +%d CN" % [roundi(Rules.GUARD_REDUCTION * 100), Rules.GUARD_QI]])

	# Slot 5: Equipped Defense Gu (if any)
	var def_gu := state.defense_gu
	if def_gu == "jade_skin":
		descriptions.append(["jade_skin", "5  Ngọc Bì Cổ\nChặn %d · −%d CN" % [Rules.JADE_ABSORB, Rules.JADE_COST]])
	elif def_gu == "white_jade":
		descriptions.append(["white_jade", "5  Bạch Ngọc Cổ\nChặn %d · −%d CN" % [state.white_jade_absorb(), state.white_jade_cost()]])

	if state.leaves > 0:
		descriptions.append(["vital_leaf", "6  Sinh Cơ Diệp\nHồi %d SL" % Rules.LEAF_HEAL])

	# Slot 7: Equipped Support / Utility Gu
	var sup := state.support_gu
	match sup:
		"brew":
			descriptions.append(["brew", "7  Tửu Trùng\n+%d CN · 0 CN" % Gu.BREW_QI])
		"four_flavors":
			descriptions.append(["four_flavors", "7  Tứ Vị Tửu\nĐấm +%d · −%d CN" % [Gu.BREW_STRIKE_BONUS, Gu.FOUR_FLAVORS_COST]])
		"stone_veil":
			descriptions.append(["stone_veil", "7  Ẩn Thạch Cổ\n+1 bước · −%d CN" % Gu.STONE_VEIL_COST])
		"scale_veil":
			descriptions.append(["scale_veil", "7  Ẩn Lân Cổ\nNé đòn · −%d CN" % state.scale_veil_cost()])
		"dog_control":
			if state.tactic != "kennel":
				descriptions.append(["dog_control", "7  Ngự Khuyển\nKhuyển thú · −%d CN" % Gu.DOG_CONTROL_COST])

	# Slot 8: Equipped Killer Move
	if state.moon_link_equipped:
		descriptions.append(["moon_link", "8  Liên Nguyệt\n42 ST · −%d CN" % Gu.MOON_LINK_COST])
	elif state.white_light_equipped:
		descriptions.append(["white_light", "8  Bạch Quang\nChặn 9×2 · −%d CN" % Gu.WHITE_LIGHT_COST])

	var width := (1132.0 - 10.0 * (descriptions.size() - 1)) / descriptions.size()
	var compact := descriptions.size() >= 7
	for index in range(descriptions.size()):
		var row: Array = descriptions[index]
		var action: String = row[0]
		var node := button(row[1], 34 + index * (width + 10), 642, width, 66)
		if Art.ICONS.has(action):
			node.icon = Art.ICONS[action]
			node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			node.add_theme_constant_override("icon_max_width", 16 if compact else 20)
		if compact:
			node.add_theme_font_size_override("font_size", 12)
		elif descriptions.size() > 5:
			node.add_theme_font_size_override("font_size", 14)
		node.pressed.connect(func(): choose(action))
		node.mouse_entered.connect(inspect_action.bind(action))
		node.focus_entered.connect(inspect_action.bind(action))
		node.mouse_exited.connect(show_hint)
		node.focus_exited.connect(show_hint)
		actions[action] = node

	hint_label = label("", 36, 720, 1126, 26, 15, GOLD)


func draw_backdrop() -> void:
	var bg := ColorRect.new()
	bg.color = ThemeUI.BG_DEEP
	bg.size = Vector2(1200, 760)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)


func update_hero_hp(value: int) -> void:
	hp_label.text = "%d / %d" % [value, Rules.MAX_HP]
	hp_meter.set_values(value, Rules.MAX_HP)


func update_player_contact() -> void:
	qi_label.text = "%d / %d" % [state.qi, state.max_qi]
	qi_orbs.set_values(state.qi, state.max_qi, state.realm)
	wolf_label.text = "%d / %d" % [state.wolf_hp, state.wolf_max]
	wolf_meter.set_values(state.wolf_hp, state.wolf_max)
	if lead_target != null:
		lead_target.text = "%s\n%d/%d" % [enemy_name.left(12), state.wolf_hp, state.wolf_max]
		hound_target.text = "Khuyển · %s\n%d/%d" % [Rules.cell_name(state.hound_cell), state.hound_hp, state.hound_max]


func aim_enemy(hound: bool) -> void:
	if busy or not state.result.is_empty() or (hound and state.live_hound() < 0):
		return
	aiming_at_hound = hound
	update_hud()
	show_hint()


func attack_target(action: String) -> int:
	if aiming_at_hound and action in ["strike", "moon", "moon_edge", "moon_link", "exploding_egg"]:
		return state.live_hound()
	return -1


func update_hud() -> void:
	update_hero_hp(state.hp)
	update_player_contact()
	if state.step_used:
		quick_step_label.text = "Bước nhẹ 1 ô: Đã dùng"
		quick_step_label.add_theme_color_override("font_color", MUTE)
	else:
		quick_step_label.text = "Bước nhẹ 1 ô: Sẵn sàng"
		quick_step_label.add_theme_color_override("font_color", CYAN)

	if state is Pack:
		update_pack_hud(state as Pack)
		return
	if lead_target != null:
		aiming_at_hound = aiming_at_hound and state.live_hound() >= 0
		lead_target.modulate = Color.WHITE if aiming_at_hound else GOLD
		hound_target.modulate = GOLD if aiming_at_hound else Color.WHITE
		lead_target.disabled = busy or not state.result.is_empty()
		hound_target.disabled = lead_target.disabled or state.live_hound() < 0
		field.set_aim(state.attack_cell(attack_target("strike")))

	var supplies: PackedStringArray = []
	if state.white_light_hits > 0:
		supplies.append("Bạch Quang %d×%d" % [state.white_light_hits, state.jade_turns])
	elif state.jade_turns > 0:
		supplies.append("Ngọc %d (%dL)" % [state.ward_strength, state.jade_turns])
	if state.moon_mark:
		supplies.append("Nguyệt Ấn")
	if state.counter_ready:
		supplies.append("Phản +%d" % state.counter_bonus())
	if state.brew_ready:
		supplies.append("Ủ Tửu")
	if state.strong_strikes > 0:
		supplies.append("Cường lực ×%d" % state.strong_strikes)
	if state.veil_turns > 0:
		supplies.append("Ẩn Lân (%dL)" % state.veil_turns)
	if state.live_ally_hound() >= 0:
		supplies.append("Khuyển đồng hành %d/%d" % [state.ally_hound_hp, state.ally_hound_max])
	if state.tactic == "seal_altar":
		supplies.append("Vỡ giáp (%dL)" % state.seal_turns if state.seal_turns > 0 else "Thạch Giáp")
	elif state.tactic == "armored_hound":
		supplies.append("Thiết Giáp %s" % ("Tây" if state.hound_facing < 0 else "Đông"))
	wards_label.text = " · ".join(supplies) if not supplies.is_empty() else "Trạng thái bình ổn"

	turn_label.text = "Lượt %02d" % state.turn
	match state.result:
		Rules.VICTORY:
			intent_name.text = "Thắng trận"
			intent_copy.text = "Chó hoang đã theo lệnh bạn." if state.tactic == "kennel" else "Bạn đã hạ %s." % enemy_name
		Rules.DEFEAT:
			intent_name.text = "Bạn đã gục"
			intent_copy.text = "Chọn Chơi lại trận hoặc nhấn R." if run == null else "Lượt chơi đã kết thúc."
		_:
			intent_name.text = state.intent.name
			if state.enraged_phase():
				intent_name.text += " · Cuồng nộ"
			if state.intent.get("pattern") == "row":
				intent_copy.text = "Hàng %d · %d ST. Rời hàng để né." % [int(state.intent.row) + 1, state.intent.damage]
			elif state.intent.kind == "nodo_command":
				intent_copy.text = "Khuyển chờ lệnh. Đánh trúng chủ tướng để ngắt."
			elif state.intent.kind == "nodo_hound_advance":
				intent_copy.text = "Khuyển áp sát về %s." % Rules.cell_name(state.intent.destination)
			elif state.intent.kind == "nodo_hound":
				intent_copy.text = "Khuyển vồ %s · %d ST. Né khỏi ô đó." % [Rules.cell_name(state.ordered_cell), state.intent.damage]
			elif state.intent.get("pattern") == "hound_rush":
				intent_copy.text = "Húc về %s · %d ST. Né sang hàng khác." % [
					"Tây" if state.hound_facing < 0 else "Đông", state.intent.damage]
			elif state.intent.kind == "shot":
				intent_copy.text = "Đánh xa khóa %s · %d ST." % [Rules.cell_name(state.intent.cells[0]), state.intent.damage]
			elif state.intent.kind == "flood":
				intent_copy.text = "Nước nhiễm điện %d ST. Lên ô khô." % state.intent.damage
			elif state.intent.kind == "fall":
				intent_copy.text = "Đá / hỏa thạch giáng ô sáng · %d ST." % state.intent.damage
			elif state.intent.kind == "ambush":
				intent_copy.text = "Tấn công vùng quanh bạn · %d ST." % state.intent.damage
			elif state.intent.kind == "poison":
				intent_copy.text = "Độc đầm %d ST · −1 CN nếu mất SL." % state.intent.damage
			elif state.intent.kind == "wind":
				var direction := "Tây → Đông" if state.intent.direction > 0 else "Đông → Tây"
				intent_copy.text = "%s · %d ST. Nấp sau đá." % [direction, state.intent.damage]
			elif state.intent.kind == "seal_burst":
				intent_copy.text = "Chấn 3×3 quanh bạn · %d ST." % state.intent.damage
			elif state.intent.kind == "core_wave":
				var distance_text := "≤" if state.intent.inner else ">"
				intent_copy.text = "Cách boss %s %d ô · %d ST." % [distance_text, state.intent.radius, state.intent.damage]
			elif state.intent.kind == "thunder":
				intent_copy.text = "%s · %d ST. Rời vùng sấm." % ["Chữ thập" if state.intent.cross else "Cùng hàng", state.intent.damage]
			elif state.intent.kind == "recover":
				intent_copy.text = "Đối thủ hở thế · Thời cơ phản kích!"
			elif state.intent.damage > 0:
				intent_copy.text = "Gây %d sát thương tại vùng báo đỏ." % state.intent.damage
			else:
				intent_copy.text = "%s sẽ áp sát vị trí của bạn." % enemy_name

	report_label.text = "\n".join(report.slice(0, 3))
	actions.move.text = "1  Di chuyển\n" + ("Hết Bước nhẹ" if state.step_used else "1 ô giữ lượt")
	if actions.has("brew"):
		actions.brew.text = "7  Tửu Trùng\n+%d CN · còn %d" % [Gu.BREW_QI, state.brew_left]
	if actions.has("white_jade"):
		var block := state.white_jade_absorb() + (Gu.WHITE_JADE_BONUS if state.can_upgrade_ward() else 0)
		actions.white_jade.text = "5  Bạch Ngọc\nChặn %d · −%d CN" % [block, state.white_jade_cost()]
	if actions.has("scale_veil"):
		actions.scale_veil.text = "7  Ẩn Lân Cổ\nNé đòn · −%d CN" % state.scale_veil_cost()
	if actions.has("vital_leaf"):
		actions.vital_leaf.text = "6  Sinh Cơ\nHồi %d · còn %d" % [Rules.LEAF_HEAL, state.leaves]
	for action in actions:
		var control: Button = actions[action]
		var reason := state.unavailable(action, attack_target(action))
		control.disabled = busy or not reason.is_empty()
		control.tooltip_text = reason
	actions.move.modulate = CYAN if selecting else Color.WHITE


func update_pack_hud(pack: Pack) -> void:
	var my_dogs := pack.living_dogs(true)
	if pack_dog_id() not in my_dogs and not my_dogs.is_empty():
		pack_choice = 0 if my_dogs[0] == 0 else 1
	for index in range(pack_buttons.size()):
		var id := 0 if index == 0 else pack.bound_id
		var caption := "A · Chó vòng đầu" if index == 0 else "B · Chó mới"
		var status := "Chưa thu phục"
		if id >= 0:
			var dog: Dictionary = pack.dogs[id]
			status = "%d/%d · %s" % [dog.hp, dog.max_hp, Rules.cell_name(dog.cell)] if dog.hp > 0 else "Đã gục"
		pack_buttons[index].text = "%s\n%s" % [caption, status]
		pack_buttons[index].disabled = busy or id not in my_dogs or not state.result.is_empty()
		pack_buttons[index].modulate = GOLD if index == pack_choice and id in my_dogs else Color.WHITE
	field.set_aim(pack.actor_cell(pack_dog_id()) if pack_dog_id() in my_dogs else -1)
	turn_label.text = "Lượt %02d" % state.turn
	wards_label.text = "Ngự Khuyển Cổ ×%d" % pack.gu_left
	intent_name.text = state.intent.get("name", "Vòng đã kết thúc")
	var wild_count := pack.living_dogs(false).size()
	intent_copy.text = "Còn %d chó hoang trên sân." % wild_count
	report_label.text = "\n".join(report.slice(0, 3))
	for action: String in actions:
		var reason := pack.unavailable(pack_action(action))
		actions[action].disabled = busy or not reason.is_empty()
		actions[action].tooltip_text = reason
		actions[action].modulate = GREEN if selecting and pack_order == pack_action(action) else Color.WHITE


func pack_dog_id() -> int:
	return 0 if pack_choice == 0 else (state as Pack).bound_id


func pack_action(action: String) -> String:
	match action:
		"dog_move":
			return Pack.LEAD_MOVE if pack_choice == 0 else Pack.BOUND_MOVE
		"dog_bite":
			return Pack.LEAD_BITE if pack_choice == 0 else Pack.BOUND_BITE
		"dog_cover":
			return Pack.LEAD_COVER if pack_choice == 0 else Pack.BOUND_COVER
	return action


func select_pack_dog(choice: int) -> void:
	if busy or not state.result.is_empty() or pack_buttons[choice].disabled:
		return
	pack_choice = choice
	selecting = false
	field.set_selecting(false)
	update_hud()
	show_hint()


func choose_pack(action: String) -> void:
	var pack := state as Pack
	var command := pack_action(action)
	var reason := pack.unavailable(command)
	if not reason.is_empty():
		hint_label.text = reason
		return
	if action == "guard":
		resolve(command)
		return
	selecting = not selecting or pack_order != command
	pack_order = command
	field.available = pack.targets_for(command) if selecting else []
	field.set_selecting(selecting)
	target_cell = pack.actor_cell(pack.command_actor(command))
	if selecting:
		field.grab_focus()
	else:
		field.release_focus()
	update_hud()
	show_hint()


func reset_battle() -> void:
	if busy or run != null:
		return
	if training.is_empty():
		state = Rules.new()
	else:
		state = training_battle()
	show_battle()


func show_battle() -> void:
	selecting = false
	target_cell = -1
	field.clear_effects()
	field.set_selecting(false)
	field.set_state(state)
	report.assign(["%s đang chuẩn bị hành động." % enemy_name])
	update_hud()
	show_hint()
	reset_button.release_focus()


func show_hint() -> void:
	field.show_cover_ray(0)
	if is_instance_valid(hp_meter):
		hp_meter.set_values(state.hp, Rules.MAX_HP)
	if is_instance_valid(wolf_meter):
		wolf_meter.set_values(state.wolf_hp, state.wolf_max)
	if is_instance_valid(qi_orbs):
		qi_orbs.set_values(state.qi, state.max_qi, state.realm)
	if busy or not state.result.is_empty():
		return
	if selecting:
		hint_label.text = "Ô lam (1 bước): Bước nhẹ giữ lượt! Ô lục (2+ bước): Chạy nhanh qua lượt."
		return
	if state.tactic == "ford":
		hint_label.text = "Nước dẫn điện khi báo tím. Bước nhẹ 1 ô để né rồi tung đòn ngay!"
	elif state.tactic == "kennel":
		hint_label.text = "Áp sát hoặc Thủ thế (+2 CN), dùng Ngự Khuyển Cổ khi chó hoang vào tầm 2 ô."
	else:
		hint_label.text = "Mẹo: Bước nhẹ 1 ô (phím 1) KHÔNG mất lượt — né đòn xong vẫn có thể đánh ngay!"


func show_exchange(cue: String) -> void:
	match cue:
		"player":
			hint_label.text = "Bạn đang ra chiêu…"
		"player_contact":
			update_player_contact()
			update_hero_hp(hp_at_contact)
		"enemy":
			hint_label.text = "%s đang đáp trả…" % enemy_name
		"enemy_contact":
			update_hero_hp(state.hp)


func inspect_action(action: String) -> void:
	if busy or not state.result.is_empty():
		return
	if state is Pack:
		var reason := state.unavailable(pack_action(action))
		hint_label.text = reason if not reason.is_empty() else "Chọn ô hợp lệ trên sân."
		return
	field.show_cover_ray(shot_range(action), state.attack_cell(attack_target(action)))
	if action == "move":
		hint_label.text = "Đi 1 ô: Bước nhẹ (giữ lượt)." if not state.step_used else "Di chuyển tối đa %d ô (qua lượt)." % state.movement_range()
		return
	var res := state.preview_action(action, attack_target(action))
	if res.has("error"):
		hint_label.text = res.error
		return
	if is_instance_valid(hp_meter):
		hp_meter.set_values(state.hp, Rules.MAX_HP, int(res.receives), int(res.healed))
	if is_instance_valid(wolf_meter) and not res.hits_hound:
		wolf_meter.set_values(state.wolf_hp, state.wolf_max, int(res.dealt))
	if is_instance_valid(qi_orbs):
		qi_orbs.set_values(state.qi, state.max_qi, state.realm, int(res.qi))
	var pieces: PackedStringArray = []
	if res.dealt > 0:
		pieces.append("Gây %d ST" % res.dealt)
	if res.get("splash_dealt", 0) > 0:
		pieces.append("Nổ lan +%d ST" % res.splash_dealt)
	if res.healed > 0:
		pieces.append("Hồi %d SL" % res.healed)
	if res.absorbed > 0:
		pieces.append("Ngọc chặn %d" % res.absorbed)
	if res.receives > 0:
		pieces.append("Chịu %d ST" % res.receives)
	elif res.dealt >= state.wolf_hp and not res.hits_hound:
		pieces.append("Kết liễu đối thủ!")
	else:
		pieces.append("An toàn lượt này")
	pieces.append("CN còn %d/%d" % [res.qi, state.max_qi])
	hint_label.text = "  ·  ".join(pieces)


func inspect_cell(cell: int) -> void:
	if not selecting or busy:
		return
	if cell < 0:
		show_hint()
		return
	target_cell = cell
	if state is Pack:
		var p_pack := state.preview_action(pack_order, cell)
		hint_label.text = "%s · %s" % [Rules.cell_name(cell), p_pack.error] if p_pack.has("error") else Rules.cell_name(cell)
		return
	var preview := state.preview_action("move", cell)
	var cname := Rules.cell_name(cell)
	if preview.has("error"):
		hint_label.text = "%s · Không thể đi vào ô này." % cname
		return
	if is_instance_valid(hp_meter):
		hp_meter.set_values(state.hp, Rules.MAX_HP, int(preview.receives), 0)
	if is_instance_valid(qi_orbs):
		qi_orbs.set_values(state.qi, state.max_qi, state.realm, int(preview.qi))
	if preview.get("quick_step", false):
		var warn := " · Ô đang bị nhắm đòn (nhớ né tiếp hoặc Thủ thế)" if cell in state.intent.cells else " · Né được đòn"
		hint_label.text = "%s · Bước nhẹ 1 ô (GIỮ LƯỢT)%s" % [cname, warn if not state.intent.cells.is_empty() else ""]
		return
	var outcome := "Né được đòn" if (cell not in state.intent.cells and not state.intent.cells.is_empty()) else (
		"Chịu %d sát thương" % preview.receives if preview.receives > 0 else "Giữ nguyên sinh lực")
	hint_label.text = "%s · %d bước · %s" % [cname, preview.steps, outcome]


func choose(action: String) -> void:
	if busy:
		return
	if state is Pack:
		choose_pack(action)
		return
	var reason := state.unavailable(action, attack_target(action))
	if not reason.is_empty():
		field.show_cover_ray(shot_range(action), state.attack_cell(attack_target(action)))
		hint_label.text = reason
		return
	if action == "move":
		selecting = not selecting
		field.set_selecting(selecting)
		target_cell = state.hero if selecting else -1
		if selecting:
			field.grab_focus()
		else:
			field.release_focus()
		show_hint()
		update_hud()
		return
	resolve(action, attack_target(action))


func shot_range(action: String) -> int:
	var bonus := state.attack_range_bonus()
	if action == "moon_link":
		return Gu.MOON_LINK_RANGE + bonus
	if action == "bind_hound":
		return Rules.BIND_RANGE
	if action == "moon_edge":
		return Gu.MOON_EDGE_RANGE + bonus
	if action == "exploding_egg":
		return Gu.EGG_RANGE + bonus
	return Rules.MOON_RANGE + bonus if action == "moon" else 0


func select_cell(cell: int) -> void:
	if selecting and not busy:
		resolve(pack_order if state is Pack else "move", cell)
	elif state is Pack:
		var pack := state as Pack
		var actor := pack.actor_at(cell)
		if actor >= 0 and pack.dogs[actor].allied:
			select_pack_dog(0 if actor == 0 else 1)
	elif lead_target != null and (cell == state.wolf or cell == state.live_hound()):
		aim_enemy(cell == state.live_hound())


func resolve(action: String, cell: int = -1) -> void:
	var exchange: Dictionary = state.take_turn(action, cell) if run == null else run.perform(action, cell)
	if exchange.has("error"):
		hint_label.text = exchange.error
		return
	hp_at_contact = state.hp + int(exchange.hero_damage)
	field.show_cover_ray(0)
	busy = true
	action_committed.emit()
	selecting = false
	field.set_selecting(false)
	for control in actions.values():
		control.disabled = true
	reset_button.disabled = true
	if lead_target != null:
		lead_target.disabled = true
		hound_target.disabled = true
	for selector in pack_buttons:
		selector.disabled = true
	if is_instance_valid(training_button):
		training_button.disabled = true
	if gu_book_button != null:
		gu_book_button.disabled = true
	await field.play_exchange(exchange)
	busy = false
	reset_button.disabled = false
	if is_instance_valid(training_button):
		training_button.disabled = false
	if gu_book_button != null:
		gu_book_button.disabled = false
	for note in exchange.notes:
		report.push_front(note)
	report = report.slice(0, 4)
	update_hud()
	if state.result.is_empty():
		show_hint()
	elif run == null:
		hint_label.text = "Nhấn R hoặc chọn Chơi lại trận."
	else:
		battle_finished.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if state is Pack:
		var orders := {KEY_1: "move", KEY_2: "dog_move", KEY_3: "bind_hound", KEY_4: "guard", KEY_5: "dog_bite"}
		if orders.has(event.keycode):
			choose(orders[event.keycode])
		elif event.keycode == KEY_6:
			select_pack_dog(1 - pack_choice)
		elif event.keycode == KEY_7 and actions.has("dog_cover"):
			choose("dog_cover")
		else:
			return
		get_viewport().set_input_as_handled()
		return

	var key_map := {
		KEY_1: "move",
		KEY_2: "bind_hound" if state.tactic == "kennel" and not actions.has("strike") else "strike",
		KEY_3: "bind_hound" if state.tactic == "kennel" and actions.has("bind_hound") else state.attack_gu,
		KEY_4: "guard",
		KEY_5: state.defense_gu,
		KEY_6: "vital_leaf",
		KEY_7: state.support_gu,
		KEY_8: state.killer_gu,
	}
	if key_map.has(event.keycode):
		var act := str(key_map[event.keycode])
		if not act.is_empty() and actions.has(act):
			choose(act)
			get_viewport().set_input_as_handled()
			return
	elif event.keycode == KEY_R and run == null:
		reset_battle()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if selecting and not busy and event is InputEventKey and event.pressed and not event.echo:
		if navigate_selection(event.keycode):
			get_viewport().set_input_as_handled()


func navigate_selection(code: Key) -> bool:
	var arrows := {KEY_LEFT: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT, KEY_UP: Vector2i.UP, KEY_DOWN: Vector2i.DOWN}
	if code == KEY_ENTER or code == KEY_KP_ENTER:
		select_cell(target_cell)
	elif arrows.has(code):
		var point: Vector2i = Rules.grid(target_cell) + arrows[code]
		if Rect2i(0, 0, Rules.COLUMNS, Rules.ROWS).has_point(point):
			field.point_to(point.y * Rules.COLUMNS + point.x)
	else:
		return false
	return true
