extends Control

const Run = preload("res://run_state.gd")
const Rules = preload("res://battle_rules.gd")
const Gu = preload("res://gu_catalog.gd")
const Goods = preload("res://waypoint_goods.gd")
const Ceremony = preload("res://ceremony.gd")
const Aperture = preload("res://aperture.gd")
const ThemeUI = preload("res://ui_theme.gd")
const BattleScene = preload("res://combat_preview.tscn")

const HUYEN = preload("res://assets/huyen-bao-selection.png")
const REU = preload("res://assets/ao-reu-selection.png")

const GOLD := ThemeUI.GOLD
const GREEN := ThemeUI.GREEN
const CYAN := ThemeUI.CYAN
const PALE := ThemeUI.PALE
const MUTE := ThemeUI.MUTE

const TRAINING_STAGES := [
	Run.NODE_DEFS.c1_edge,
	Run.NODE_DEFS.c1_ravine,
	Run.NODE_DEFS.c1_elite,
	Run.NODE_DEFS.c1_boss,
	Run.NODE_DEFS.c2_ridge,
	Run.NODE_DEFS.c2_ford,
	Run.NODE_DEFS.c2_ambush,
	Run.NODE_DEFS.c2_boss,
	Run.NODE_DEFS.c3_boss,
	Run.NODE_DEFS.c4_kennel_boss,
	Run.NODE_DEFS.c4_tin_boss,
	Run.NODE_DEFS.c4_bao_boss,
]
const TRAINING_GRADES := ["Grade D", "Grade C", "Grade B", "Grade A"]

var save_path := "user://thanh-mao-run-v2.json"
var ceremony_limit := 0
var run: Run
var current: Control
var menu: Control
var status: Label
var save_problem := false
var boss_seal := false
var pulse_seal := false
var selected_node_id := ""
var training_return: Callable
var training_options := {
	"opponent": 0, "grade": 0, "hero": 0, "qi": 4, "hp": Rules.MAX_HP,
	"jade_skin": false, "leaves": 0, "build": 0,
}


func _ready() -> void:
	if FileAccess.file_exists(save_path):
		var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
		run = Run.restore(saved)
		if run != null:
			var seal: Variant = saved.get("boss_seal", false)
			boss_seal = run.realm >= 3 or (seal is bool and seal)
			var pulse: Variant = saved.get("pulse_seal", false)
			pulse_seal = run.realm >= 4 or (pulse is bool and pulse)
	if run == null:
		show_entry()
	else:
		show_run()


func persist() -> void:
	if run == null:
		return
	pulse_seal = pulse_seal or run.realm >= 4
	boss_seal = boss_seal or pulse_seal or run.realm >= 3
	var temp := save_path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		save_problem = true
		return
	var saved := run.snapshot()
	if boss_seal:
		saved.boss_seal = true
	if pulse_seal:
		saved.pulse_seal = true
	file.store_string(JSON.stringify(saved))
	var written := file.get_error() == OK
	file.close()
	save_problem = not written
	if written:
		save_problem = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),
			ProjectSettings.globalize_path(save_path)) != OK


func switch_to(view: Control) -> void:
	if current != null:
		remove_child(current)
		current.queue_free()
	current = view
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(view)


func make_menu(name_str: String = "RunMenu") -> Control:
	var next := Control.new()
	next.name = name_str
	var bg := ColorRect.new()
	bg.color = ThemeUI.BG_DEEP
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	next.add_child(bg)
	return next


func panel(parent: Control, box: Rect2, tint: Color = ThemeUI.PANEL_BG, border: Color = ThemeUI.BORDER_JADE) -> Panel:
	return ThemeUI.styled_panel(parent, box, tint, border, 5, 1)


func text(parent: Control, value: String, box: Rect2, px: int, tint: Color = PALE, serif: bool = false) -> Label:
	return ThemeUI.label(parent, value, box, px, tint, serif)


func button(parent: Control, value: String, box: Rect2, action: Callable, primary: bool = false, font_size: int = 18) -> Button:
	return ThemeUI.styled_button(parent, value, box, action, primary, font_size)


func report_save_problem() -> void:
	if save_problem and is_instance_valid(status):
		status.text = "Could not write save file. You can still play this session."


# ---------------------------------------------------------------------------
# Entry / Hero Selection / Rebirth
# ---------------------------------------------------------------------------

func hero_card(id: String, title: String, subtitle: String, image: Texture2D, x: float) -> void:
	var card := panel(menu, Rect2(x, 250, 304, 300), ThemeUI.PANEL_BG, ThemeUI.BORDER_JADE)
	var p_frame := panel(card, Rect2(94, 22, 116, 116), Color("#0e1715"), ThemeUI.BORDER_GOLD)
	p_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var portrait := TextureRect.new()
	portrait.texture = image
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.position = Vector2(6, 6)
	portrait.size = Vector2(104, 104)
	p_frame.add_child(portrait)
	var caption := text(card, title, Rect2(16, 148, 272, 36), 26, GOLD, true)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var desc := text(card, subtitle, Rect2(20, 186, 264, 46), 14, MUTE)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var choose := button(card, "Enter Ceremony", Rect2(24, 240, 256, 44), func(): show_ceremony(id), true)
	choose.name = id.replace("-", "_")


func show_entry() -> void:
	menu = make_menu("EntryMenu")
	switch_to(menu)
	text(menu, "REVEREND INSANITY    /    SOUTHERN BORDER ROGUELIKE", Rect2(94, 44, 780, 32), 18, GREEN)
	var train := button(menu, "Training", Rect2(936, 42, 170, 44), open_training.bind(show_entry))
	train.name = "training_entry"
	var reborn := run != null and run.phase == "death"
	text(menu, "Rebirth · Start a New Life" if reborn else "Conquer Qing Mao Mountain", Rect2(92, 86, 1000, 74), 52, GOLD, true)
	var lead := "Cross Moon Orchid Cave for the Awakening Ceremony, collect Gu, refine killer moves, and claim the Three Kings Inheritance."
	if reborn:
		lead = "Repeat the Awakening Ceremony or keep your past aptitude for a new run."
	text(menu, lead, Rect2(94, 166, 1012, 60), 19, PALE)

	hero_card("huyen-bao", "Black Robe", "Cold black-robed disciple skilled in Moonlight Gu and agility.", HUYEN, 140 if reborn else 274)
	hero_card("ao-reu", "Moss Robe", "Calm rogue cultivator skilled in Guard and counterattacks.", REU, 464 if reborn else 618)

	if reborn:
		var card := panel(menu, Rect2(788, 250, 316, 300), Color("#212c24"), ThemeUI.BORDER_GOLD)
		text(card, "Keep Past Aptitude", Rect2(22, 24, 272, 42), 26, GOLD, true)
		var hero_name := "Moss Robe" if run.profile.hero == "ao-reu" else "Black Robe"
		text(card, "%s · %s\nPrimeval Sea %d%% · %d PE\nCarry %d Stones · %d Leaves" % [
			hero_name, run.profile.grade, run.profile.sea_pct, run.profile.max_qi,
			int(run.profile.get("stones", 8)), int(run.profile.get("leaves", 1))
		], Rect2(22, 82, 272, 118), 17, PALE)
		var skip := button(card, "Skip Ceremony", Rect2(24, 240, 268, 44), skip_ceremony, true)
		skip.name = "skip_ceremony"

	var footer_panel := panel(menu, Rect2(94, 584, 1010, 92), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
	text(footer_panel, "NEW RULES · NO LOANED KITS", Rect2(20, 12, 340, 22), 14, GOLD)
	text(footer_panel, "All Gu are looted, bought, and refined inside your 4-slot Aperture. 1-tile Quick Step costs no turn · Guard restores +2 PE.",
		Rect2(20, 38, 970, 44), 15, MUTE)
	status = text(menu, "", Rect2(96, 686, 1008, 36), 16, ThemeUI.DANGER)
	report_save_problem()


func show_ceremony(id: String) -> void:
	var next := Ceremony.new()
	next.name = "Ceremony"
	next.hero_id = id
	next.fixed_limit = ceremony_limit
	next.awakened.connect(start_new_run)
	next.back_requested.connect(show_entry)
	switch_to(next)


func start_new_run(profile: Dictionary) -> void:
	run = Run.new(profile, randi())
	persist()
	show_run()


func skip_ceremony() -> void:
	if run != null and run.phase == "death":
		start_new_run(run.profile)


# ---------------------------------------------------------------------------
# Main Run Dispatcher
# ---------------------------------------------------------------------------

func show_run() -> void:
	if run.phase == "battle":
		var next := BattleScene.instantiate()
		next.configure(run)
		next.action_committed.connect(persist)
		next.battle_finished.connect(on_battle_finished)
		next.training_requested.connect(open_training.bind(show_run))
		next.gu_book_requested.connect(open_aperture.bind(true))
		next.map_requested.connect(show_map_view)
		switch_to(next)
		if save_problem:
			next.hint_label.text = "Could not write save file. Run continues."
		return
	show_result()


func on_battle_finished() -> void:
	persist()
	show_result()


func show_map_view() -> void:
	if run != null:
		show_result(true)


func show_result(force_map_preview: bool = false) -> void:
	if run == null:
		show_entry()
		return
	if force_map_preview:
		draw_map_screen(true)
		return
	match run.phase:
		"map":
			draw_map_screen(false)
		"reward":
			draw_reward_screen()
		"camp":
			draw_camp_screen()
		"tin_trial":
			draw_tin_trial_screen()
		"victory":
			draw_ending_screen(true)
		"death":
			draw_ending_screen(false)
		_:
			draw_map_screen(false)


# ---------------------------------------------------------------------------
# Persistent Top Header Bar for Non-Battle Screens
# ---------------------------------------------------------------------------

func draw_run_header(title_text: String, subtitle_text: String, allow_aperture: bool = true) -> void:
	var bar := panel(menu, Rect2(34, 24, 1132, 92), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD)
	var realm_info := ThemeUI.realm_colors(run.realm)
	text(bar, "%s  ·  %s" % [subtitle_text, realm_info.name.to_upper()], Rect2(20, 12, 660, 22), 14, GREEN)
	text(bar, title_text, Rect2(20, 36, 660, 44), 34, GOLD, true)

	# Compact Vitals on right side of header
	var vit := "HP %d/%d   ·   PE %d/%d   ·   %d Stones   ·   %d Leaves" % [
		run.hp, Rules.MAX_HP, run.qi, run.max_qi, run.stones, run.leaves
	]
	text(bar, vit, Rect2(640, 12, 472, 24), 15, PALE).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	if allow_aperture:
		var ap_btn := button(bar, "Aperture & Refinement", Rect2(676, 40, 248, 40), open_aperture.bind(run.phase == "battle"), true, 16)
		ap_btn.name = "open_gu_book"
	var train_btn := button(bar, "Training", Rect2(940, 40, 172, 40), open_training.bind(show_result.bind(false)), false, 16)
	train_btn.name = "open_training"


# ---------------------------------------------------------------------------
# Branching 4-Chapter Mountain Node Map (`MapScreen`)
# ---------------------------------------------------------------------------

func draw_map_screen(readonly_preview: bool) -> void:
	menu = make_menu("MapScreen")
	switch_to(menu)
	var chapter := run.active_chapter
	if selected_node_id.is_empty() or int(Run.NODE_DEFS.get(selected_node_id, {}).get("chapter", 0)) != chapter:
		var reach_list := run.available_nodes()
		selected_node_id = reach_list[0] if not reach_list.is_empty() else run.node_id

	draw_run_header("Journey Map · Chapter %d" % chapter, "CHOOSE YOUR PATH", not readonly_preview)

	# Chapter selector tabs
	var chap_names := {
		1: "1 · Qing Mao",
		2: "2 · Thunder Spring",
		3: "3 · Gu Formation",
		4: "4 · Three Kings",
	}
	for ch in range(1, 5):
		var active_tab := ch == chapter
		var tab := button(menu, chap_names[ch], Rect2(34 + (ch - 1) * 192, 130, 182, 38), func():
			run.active_chapter = ch
			for nid: String in Run.NODE_DEFS:
				if int(Run.NODE_DEFS[nid].chapter) == ch:
					selected_node_id = nid
					break
			draw_map_screen(readonly_preview), active_tab, 15)
		tab.name = "chapter_tab_%d" % ch

	if readonly_preview:
		var back := button(menu, "Back to Battle", Rect2(986, 130, 180, 38), show_run, true, 16)
		back.name = "back_to_battle"

	# Left Panel: Graph Canvas
	var graph_panel := panel(menu, Rect2(34, 180, 756, 546), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
	var graph := MapGraphControl.new()
	graph.position = Vector2.ZERO
	graph.size = graph_panel.size
	graph.chapter = chapter
	graph.run = run
	graph.selected_id = selected_node_id
	graph_panel.add_child(graph)

	var reach_ids := run.available_nodes()
	for nid: String in Run.NODE_DEFS:
		var node: Dictionary = Run.NODE_DEFS[nid]
		if int(node.chapter) != chapter:
			continue
		var pos := graph.node_pos(node)
		var is_visited := nid in run.visited
		var is_avail := (not readonly_preview) and nid in reach_ids
		var is_sel := nid == selected_node_id
		var border_col := GOLD if is_sel else (GREEN if is_avail else (Color("#5a7667") if is_visited else Color("#34473f")))
		var bg_col := Color("#233a30") if is_avail else (Color("#172420") if is_visited else Color("#121d1a"))
		if nid.begins_with("c4_kennel"):
			border_col = GOLD if is_avail or is_sel else Color("#7d6941")
		elif nid.begins_with("c4_tin"):
			border_col = CYAN if is_avail or is_sel else Color("#4a6e7e")
		elif nid.begins_with("c4_bao"):
			border_col = Color("#ea8d72") if is_avail or is_sel else Color("#794b40")

		var card := panel(graph, Rect2(pos - Vector2(77, 45), Vector2(154, 90)), bg_col, border_col)
		var tag_col := GOLD if node.badge.contains("Boss") or node.badge.contains("King") else (CYAN if node.type == "camp" else GREEN)
		text(card, str(node.badge), Rect2(10, 6, 134, 18), 12, tag_col)
		text(card, str(node.name), Rect2(10, 24, 134, 40), 13, PALE if not is_visited else MUTE)
		var status_str := "Cleared" if is_visited else ("Available" if is_avail else "Locked")
		text(card, status_str, Rect2(10, 68, 134, 18), 11, GREEN if is_avail else MUTE)

		var hit := Button.new()
		hit.flat = true
		hit.position = Vector2.ZERO
		hit.size = card.size
		hit.name = "node_" + nid
		hit.pressed.connect(func():
			selected_node_id = nid
			draw_map_screen(readonly_preview))
		card.add_child(hit)

	# Right Panel: Node Inspector & Loadout Quick Summary
	var info_panel := panel(menu, Rect2(806, 180, 360, 546), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD)
	var sel: Dictionary = Run.NODE_DEFS.get(selected_node_id, run.current_node())
	text(info_panel, str(sel.badge).to_upper(), Rect2(20, 18, 320, 22), 14, GREEN)
	text(info_panel, str(sel.name), Rect2(20, 42, 320, 58), 28, GOLD, true)
	text(info_panel, str(sel.desc), Rect2(20, 102, 320, 74), 16, PALE)

	if sel.type == "battle":
		var info_box := panel(info_panel, Rect2(20, 184, 320, 82), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
		text(info_box, "Enemy: %s" % sel.enemy, Rect2(14, 10, 292, 24), 17, GOLD)
		text(info_box, "HP %d · Heavy %d DMG · +%d Stones" % [
			int(sel.hp), int(sel.damage), int(sel.get("stones", 0))
		], Rect2(14, 42, 292, 26), 15, MUTE)
	elif sel.type == "tin":
		var info_box := panel(info_panel, Rect2(20, 184, 320, 82), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
		text(info_box, "Refinement Trial · King Xin", Rect2(14, 10, 292, 24), 17, CYAN)
		text(info_box, "Spend your PE to guide flames and win Paper Crane Gu & King Xin Crest.", Rect2(14, 40, 292, 34), 14, MUTE)
	else:
		var info_box := panel(info_panel, Rect2(20, 184, 320, 82), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
		text(info_box, "Rest Stop & Market", Rect2(14, 10, 292, 24), 17, GREEN)
		text(info_box, "Restore HP / PE and buy real Gu with primeval stones.", Rect2(14, 40, 292, 34), 14, MUTE)

	# Current Loadout preview inside Inspector
	text(info_panel, "CURRENT LOADOUT", Rect2(20, 286, 320, 22), 14, GOLD)
	var slot_y := 314.0
	for slot_key in ["attack", "defense", "support", "killer"]:
		var gid := str(run.loadout.get(slot_key, ""))
		if not gid.is_empty():
			ThemeUI.make_badge(info_panel, gid, Vector2(20, slot_y), 28.0)
		else:
			panel(info_panel, Rect2(20, slot_y, 28, 28), ThemeUI.PANEL_DARK, Color("#2f423a"))
		var gname := Gu.gu_name(gid) if not gid.is_empty() else "(Empty)"
		text(info_panel, "%s: %s" % [Gu.SLOTS[slot_key], gname], Rect2(56, slot_y + 3, 284, 24), 15, PALE if not gid.is_empty() else MUTE)
		slot_y += 34.0

	if not run.relics.is_empty():
		text(info_panel, "Relics (%d): %s" % [run.relics.size(), ", ".join(run.relics.map(func(r): return str(Goods.RELICS[r][0])))],
			Rect2(20, 446, 320, 38), 13, CYAN)

	var can_go := (not readonly_preview) and run.can_enter_node(selected_node_id)
	var go_btn := button(info_panel, "Enter This Node" if can_go else "Cannot reach this node yet",
		Rect2(20, 490, 320, 42), func():
			if run.enter_node(selected_node_id):
				persist()
				show_run(), can_go, 17)
	go_btn.name = "enter_selected_node"
	go_btn.disabled = not can_go
	if can_go:
		go_btn.grab_focus()


# ---------------------------------------------------------------------------
# Reward Screen (`RewardScreen`)
# ---------------------------------------------------------------------------

func draw_reward_screen() -> void:
	menu = make_menu("RewardScreen")
	switch_to(menu)
	draw_run_header("Victory · %s" % run.current_node().name, "CLAIM YOUR SPOILS", true)

	var banner := "Defeated %s!" % run.current_node().enemy
	var gained := int(run.current_node().get("stones", 0))
	if gained > 0:
		banner += "  +%d primeval stones." % gained
	if run.current_node().has("breakthrough"):
		banner += "  Breakthrough: %s · Max PE +1!" % ThemeUI.realm_colors(run.realm).name
	text(menu, banner, Rect2(38, 134, 1124, 34), 21, GREEN)

	var offers := run.reward_offers
	var w := (1040.0 - 20.0 * maxi(0, offers.size() - 1)) / maxi(1, offers.size())
	w = minf(w, 360.0)
	var total_w := w * offers.size() + 20.0 * maxi(0, offers.size() - 1)
	var start_x := (1200.0 - total_w) * 0.5
	for i in range(offers.size()):
		var offer: Dictionary = offers[i]
		var card := panel(menu, Rect2(start_x + i * (w + 20.0), 192, w, 396), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD)
		ThemeUI.make_badge(card, str(offer.icon), Vector2(w * 0.5 - 32.0, 28), 64.0)
		var title_lbl := text(card, str(offer.title), Rect2(20, 112, w - 40.0, 56), 24, GOLD, true)
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var desc_lbl := text(card, str(offer.desc), Rect2(20, 180, w - 40.0, 128), 16, PALE)
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var pick := button(card, "Claim & Open Map", Rect2(20, 330, w - 40.0, 46), func():
			if run.claim_reward(str(offer.id)):
				persist()
				show_result(), true, 17)
		pick.name = "reward_" + str(offer.id)
		if i == 0:
			pick.grab_focus()


# ---------------------------------------------------------------------------
# Camp & Merchant (`CampScreen`)
# ---------------------------------------------------------------------------

func draw_camp_screen() -> void:
	menu = make_menu("CampScreen")
	switch_to(menu)
	var node := run.current_node()
	draw_run_header(str(node.name), "WAYPOINT & GU MASTER MARKET", true)

	# Left Column: Rest Actions
	var rest_card := panel(menu, Rect2(34, 134, 332, 586), ThemeUI.PANEL_BG, ThemeUI.BORDER_JADE)
	text(rest_card, "Rest & Cultivate", Rect2(20, 18, 292, 34), 24, GOLD, true)
	text(rest_card, "Choose one free rest action per camp visit.", Rect2(20, 56, 292, 46), 15, MUTE)

	var heal_btn := button(rest_card, "Bandage (+14 HP)", Rect2(20, 118, 292, 48), func():
		if run.camp_rest("heal"):
			persist()
			show_result(), false, 16)
	heal_btn.name = "camp_heal"
	heal_btn.disabled = run.camp_rested or run.hp >= Rules.MAX_HP

	var qi_btn := button(rest_card, "Meditate (Restore Full PE)", Rect2(20, 180, 292, 48), func():
		if run.camp_rest("qi"):
			persist()
			show_result(), false, 16)
	qi_btn.name = "camp_qi"
	qi_btn.disabled = run.camp_rested or run.qi >= run.max_qi

	if node.get("rite", false):
		var rite_btn := button(rest_card, "Pulse Rite (+1 Max PE · 8 Stones)", Rect2(20, 244, 292, 52), func():
			if run.camp_rest("pulse_rite"):
				persist()
				show_result(), true, 15)
		rite_btn.name = "pulse_rite"
		rite_btn.disabled = run.pulse_rite or run.stones < 8

	text(rest_card, "Tip: Click 'Aperture & Refinement' in the top bar to refine Rank 2 Gu right here at camp!", Rect2(20, 326, 292, 82), 14, CYAN)

	var leave_btn := button(rest_card, "Leave Camp", Rect2(20, 514, 292, 52), func():
		if run.leave_camp():
			persist()
			show_result(), true, 18)
	leave_btn.name = "leave_camp"
	leave_btn.grab_focus()

	# Right Grid: Shop Catalog (3x3)
	var catalog := run.shop_catalog()
	for i in range(catalog.size()):
		var item: Dictionary = catalog[i]
		var iid := str(item.id)
		var col := i % 3
		var row := floori(float(i) / 3.0)
		var cx := 386.0 + col * 264.0
		var cy := 134.0 + row * 198.0
		var sold := run.shop_bought.has(iid)
		var owned_rel := iid == "buy_relic" and str(item.get("relic", "")) in run.relics
		var can_buy := not sold and not owned_rel and run.stones >= int(item.price)
		var scard := panel(menu, Rect2(cx, cy, 252, 186), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD if can_buy else Color("#3b4c45"))
		ThemeUI.make_badge(scard, str(item.icon), Vector2(14, 14), 38.0)
		text(scard, str(item.name), Rect2(60, 12, 180, 42), 17, GOLD, true)
		text(scard, str(item.desc), Rect2(14, 62, 224, 68), 13, PALE)
		var label_btn := "Purchased" if sold else ("Owned" if owned_rel else "Buy · %d Stones" % int(item.price))
		var buy_btn := button(scard, label_btn, Rect2(14, 134, 224, 38), func():
			if run.buy_shop_item(iid):
				persist()
				show_result(), can_buy, 15)
		buy_btn.name = iid
		buy_btn.disabled = not can_buy


# ---------------------------------------------------------------------------
# Tín Vương Essence Forge Trial (`TinTrialScreen`)
# ---------------------------------------------------------------------------

func draw_tin_trial_screen() -> void:
	menu = make_menu("TinTrialScreen")
	switch_to(menu)
	draw_run_header("Misty Refinement Platform", "KING XIN INHERITANCE · GU REFINEMENT DUEL", false)

	var trial := run.tin_refinement
	var bench := panel(menu, Rect2(96, 154, 648, 360), ThemeUI.PANEL_BG, CYAN)
	text(bench, "Paper Crane Gu Refining Recipe", Rect2(20, 16, 608, 40), 26, GOLD, true)
	for index in range(Run.TinRefinement.STAGES.size()):
		var y := 76 + index * 64
		var done := index < trial.progress
		var active := index == trial.progress
		var stage: String = Run.TinRefinement.STAGES[index]
		var required: String = Run.TinRefinement.HEAT_NAMES[trial.recipe[index]]
		var tint := GREEN if done else GOLD if active else MUTE
		text(bench, "%d. %s  ·  Needs %s heat" % [index + 1, stage, required.to_lower()], Rect2(24, y, 420, 40), 21, tint)
		text(bench, "Done" if done else ("Current" if active else "Pending"), Rect2(450, y, 174, 40), 17, tint)
	text(bench, trial.report, Rect2(24, 286, 600, 56), 16, CYAN)

	var status_card := panel(menu, Rect2(764, 154, 340, 360), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD)
	text(status_card, "Furnace Status", Rect2(20, 16, 300, 28), 18, MUTE)
	text(status_card, "Heat: " + Run.TinRefinement.HEAT_NAMES[trial.heat], Rect2(20, 50, 300, 52), 34, GOLD, true)
	text(status_card, "Hairy Man: %d / %d stages" % [trial.opponent_progress(), Run.TinRefinement.STAGES.size()],
		Rect2(20, 126, 300, 30), 18, CYAN)
	text(status_card, "Turns left: %d" % [Run.TinRefinement.TURN_LIMIT - trial.turns], Rect2(20, 164, 300, 30), 20, GREEN)
	text(status_card, "Primeval Essence: %d / %d" % [trial.qi, trial.max_qi], Rect2(20, 214, 300, 26), 17, PALE)
	var qi_bar := ThemeUI.make_qi_orbs(status_card, Vector2(20, 246), 8.0, 5.0, 300.0)
	qi_bar.set_values(trial.qi, trial.max_qi, run.realm)

	var acts := [
		[Run.TinRefinement.HEAT_DOWN, "Lower Heat (+1 PE)"],
		[Run.TinRefinement.HEAT_UP, "Raise Heat (+1 PE)"],
		[Run.TinRefinement.REFINE, "Refine Stage"],
		[Run.TinRefinement.STABILIZE, "Stabilize (−2 PE · +1 Stage)"],
	]
	for idx in range(acts.size()):
		var act: Array = acts[idx]
		var reason := trial.unavailable(act[0])
		var btn := button(menu, act[1], Rect2(96 + idx * 256, 546, 242, 54), func():
			if run.act_tin_refinement(act[0]):
				persist()
				show_result(), idx == 2 or idx == 3, 15)
		btn.name = act[0]
		btn.disabled = not reason.is_empty()
		btn.tooltip_text = reason


# ---------------------------------------------------------------------------
# Aperture & Refinement Modal (`ApertureDrawer`)
# ---------------------------------------------------------------------------

func open_aperture(readonly_equip: bool = false) -> void:
	var overlay := menu if is_instance_valid(menu) and menu.is_inside_tree() else current
	var prev := overlay.find_child("ApertureDrawer", true, false)
	if prev != null:
		prev.queue_free()

	var drawer := Control.new()
	drawer.name = "ApertureDrawer"
	drawer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color("#08100ee0")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drawer.add_child(shade)

	var modal := panel(drawer, Rect2(44, 34, 1112, 692), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD)
	text(modal, "APERTURE · GU POUCH & REFINEMENT", Rect2(26, 18, 700, 38), 28, GOLD, true)
	var close := button(modal, "Close", Rect2(962, 16, 126, 40), func():
		drawer.queue_free(), true, 16)
	close.name = "close_aperture"

	# Left Column: Living Aperture + Stacked Relics
	var left := panel(modal, Rect2(26, 72, 260, 594), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
	var ap := Aperture.new()
	ap.position = Vector2(35, 16)
	ap.size = Vector2(190, 190)
	ap.target = float(run.profile.sea_pct) / 100.0
	ap.realm = run.realm
	left.add_child(ap)
	text(left, "%s · %d%%" % [run.profile.grade, run.profile.sea_pct], Rect2(16, 206, 228, 26), 17, CYAN).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text(left, ThemeUI.realm_colors(run.realm).name, Rect2(16, 232, 228, 22), 14, GOLD).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text(left, "HP: %d / %d\nPrimeval Essence: %d / %d\nPrimeval Stones: %d\nVitality Leaf: %d\nFour Flavors Wine: %d" % [
		run.hp, Rules.MAX_HP, run.qi, run.max_qi, run.stones, run.leaves, run.wine_sets
	], Rect2(18, 268, 224, 130), 15, PALE)

	text(left, "RELICS (%d)" % run.relics.size(), Rect2(18, 412, 224, 22), 14, GOLD)
	if run.relics.is_empty():
		text(left, "No relics yet.", Rect2(18, 438, 224, 30), 14, MUTE)
	else:
		var ry := 438.0
		for rid in run.relics.slice(0, 4):
			var info: Array = Goods.RELICS.get(str(rid), [str(rid), ""])
			ThemeUI.make_badge(left, str(rid), Vector2(18, ry), 26.0, str(info[1]))
			text(left, str(info[0]), Rect2(50, ry + 3, 196, 24), 14, PALE)
			ry += 34.0

	# Middle Column: 4 Equipped Slots + Owned Gu Click-to-Equip
	var mid := panel(modal, Rect2(302, 72, 418, 594), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
	text(mid, "4 APERTURE SLOTS" + (" (In Battle)" if readonly_equip else " · Click Gu to swap"), Rect2(18, 14, 382, 26), 16, GOLD)
	var sy := 46.0
	for slot_key in ["attack", "defense", "support", "killer"]:
		var gid := str(run.loadout.get(slot_key, ""))
		var sbox := panel(mid, Rect2(18, sy, 382, 56), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD if not gid.is_empty() else Color("#35473f"))
		if not gid.is_empty():
			ThemeUI.make_badge(sbox, gid, Vector2(10, 10), 36.0)
		text(sbox, Gu.SLOTS[slot_key] + ": " + (Gu.gu_name(gid) if not gid.is_empty() else "Empty slot"),
			Rect2(54, 4, 320, 20), 14, GOLD if not gid.is_empty() else MUTE)
		text(sbox, Gu.equip_description(gid) if not gid.is_empty() else "No Gu equipped in this slot.",
			Rect2(54, 24, 320, 28), 11, PALE if not gid.is_empty() else MUTE)
		sy += 61.0

	text(mid, "OWNED GU STORAGE", Rect2(18, 302, 382, 24), 16, GOLD)
	var gy := 330.0
	var gx := 18.0
	for gid in Gu.BOOK_ORDER:
		var qty: int = int(run.owned_gu.get(gid, 0))
		var killer_owned: bool = gid in run.unlocked_killers
		if qty <= 0 and not killer_owned:
			continue
		var slot_cat: String = Gu.slot_of(gid)
		var equipped: bool = slot_cat in run.loadout and str(run.loadout[slot_cat]) == gid
		var equippable: bool = (not readonly_equip) and slot_cat in ["attack", "defense", "support", "killer"]
		var label_text := "%s ×%d" % [Gu.gu_name(gid), qty] if not killer_owned else Gu.gu_name(gid)
		if equipped:
			label_text = "✓ " + label_text
		var gbtn := button(mid, label_text, Rect2(gx, gy, 186, 38), func():
			if equippable and run.equip_gu(slot_cat, gid):
				persist()
				open_aperture(readonly_equip), equipped, 13)
		gbtn.name = "equip_" + gid
		gbtn.disabled = not equippable
		gbtn.tooltip_text = Gu.equip_description(gid)
		if gx < 100.0:
			gx = 214.0
		else:
			gx = 18.0
			gy += 44.0

	# Right Column: Rank II Refinements & Killer Move Deduction
	var right := panel(modal, Rect2(736, 72, 350, 594), ThemeUI.PANEL_DARK, ThemeUI.BORDER_JADE)
	text(right, "REFINEMENT & KILLER MOVES", Rect2(16, 14, 318, 26), 16, GOLD)
	var ry2 := 44.0
	for recipe_id in Gu.RECIPES:
		var spec: Dictionary = Gu.REFINEMENTS[recipe_id]
		var reason := run.refine_unavailable(recipe_id)
		var rcard := panel(right, Rect2(16, ry2, 318, 78), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD if reason.is_empty() else Color("#35473f"))
		ThemeUI.make_badge(rcard, recipe_id, Vector2(8, 8), 32.0)
		text(rcard, str(spec.title), Rect2(46, 4, 264, 20), 13, GOLD)
		text(rcard, str(spec.desc), Rect2(46, 22, 264, 28), 11, PALE)
		var btn_txt := "Refine · %d Stones" % int(spec.stones) if reason.is_empty() else reason
		var rbtn := button(rcard, btn_txt, Rect2(8, 51, 302, 22), func():
			if not readonly_equip and run.refine_gu(recipe_id):
				persist()
				open_aperture(readonly_equip), reason.is_empty() and not readonly_equip, 12)
		rbtn.name = "refine_" + recipe_id
		rbtn.disabled = readonly_equip or not reason.is_empty()
		ry2 += 84.0

	for kid in Gu.KILLER_POOL:
		var kspec: Dictionary = Gu.KILLER_UNLOCKS[kid]
		var kreason := run.killer_unavailable(kid)
		var kcard := panel(right, Rect2(16, ry2, 318, 78), ThemeUI.PANEL_BG, CYAN if kreason.is_empty() else Color("#35473f"))
		ThemeUI.make_badge(kcard, kid, Vector2(8, 8), 32.0)
		text(kcard, str(kspec.title), Rect2(46, 4, 264, 20), 13, CYAN)
		text(kcard, str(kspec.desc), Rect2(46, 22, 264, 28), 11, PALE)
		var kbtn_txt := "Deduce · %d Stones" % int(kspec.stones) if kreason.is_empty() else kreason
		var kbtn := button(kcard, kbtn_txt, Rect2(8, 51, 302, 22), func():
			if not readonly_equip and run.unlock_killer(kid):
				persist()
				open_aperture(readonly_equip), kreason.is_empty() and not readonly_equip, 12)
		kbtn.name = "unlock_" + kid
		kbtn.disabled = readonly_equip or not kreason.is_empty()
		ry2 += 84.0

	overlay.add_child(drawer)


# ---------------------------------------------------------------------------
# Ending Screens (Victory / Death)
# ---------------------------------------------------------------------------

func draw_ending_screen(won: bool) -> void:
	menu = make_menu("EndingScreen")
	switch_to(menu)
	text(menu, "SOUTHERN BORDER · FINALE", Rect2(96, 56, 900, 32), 18, GREEN if won else ThemeUI.DANGER)
	text(menu, "Three Kings Inheritance Claimed!" if won else "Fallen on the Path", Rect2(94, 92, 1000, 68), 50, GOLD, true)

	var card := panel(menu, Rect2(96, 186, 1008, 376), ThemeUI.PANEL_BG, ThemeUI.BORDER_GOLD if won else Color("#8a4b3f"))
	if won and not run.cleared_crest.is_empty():
		var cinfo: Array = Goods.RELICS.get(run.cleared_crest, [run.cleared_crest, ""])
		ThemeUI.make_badge(card, run.cleared_crest, Vector2(36, 36), 72.0)
		text(card, "Inheritance Crest: " + str(cinfo[0]), Rect2(130, 36, 840, 42), 28, GOLD, true)
		text(card, str(cinfo[1]), Rect2(130, 82, 840, 40), 18, CYAN)
	else:
		text(card, "Fallen at: %s (%s)" % [run.current_node().name, run.current_node().enemy],
			Rect2(36, 36, 936, 44), 26, GOLD, true)

	text(card, "Realm: %s  ·  Aptitude: %s (%d%%)\nCleared %d nodes on the journey  ·  Relics owned: %d" % [
		ThemeUI.realm_colors(run.realm).name, run.profile.grade, run.profile.sea_pct, run.visited.size(), run.relics.size()
	], Rect2(36, 146, 936, 88), 19, PALE)

	var b_x := 36.0
	for slot_key in ["attack", "defense", "support", "killer"]:
		var gid := str(run.loadout.get(slot_key, ""))
		if not gid.is_empty():
			ThemeUI.make_badge(card, gid, Vector2(b_x, 260), 46.0, Gu.gu_name(gid))
			b_x += 58.0
	for rid in run.relics:
		ThemeUI.make_badge(card, rid, Vector2(b_x, 260), 46.0, str(Goods.RELICS.get(rid, [rid])[0]))
		b_x += 58.0

	var act_btn := button(menu, "Start a New Life" if won else "Rebirth", Rect2(96, 600, 320, 56), func():
		if not won:
			show_entry()
		else:
			start_new_run(run.profile), true, 20)
	act_btn.name = "new_run" if won else "rebirth"
	button(menu, "Back to Menu", Rect2(440, 600, 240, 56), show_entry, false, 18)


# ---------------------------------------------------------------------------
# Practice / Training Mode (`TrainingSetup`)
# ---------------------------------------------------------------------------

func open_training(return_to: Callable) -> void:
	training_return = return_to
	show_training_setup()


func dropdown(parent: Control, id: String, title: String, items: Array, selected: int, bounds: Rect2) -> OptionButton:
	text(parent, title, Rect2(bounds.position, Vector2(bounds.size.x, 30)), 17, GOLD)
	var select := OptionButton.new()
	select.name = id
	select.position = bounds.position + Vector2(0, 36)
	select.size = bounds.size
	select.add_theme_font_size_override("font_size", 18)
	ThemeUI.styled_option(select)
	for item in items:
		select.add_item(item)
	select.select(clampi(selected, 0, maxi(0, items.size() - 1)))
	parent.add_child(select)
	return select


func training_builds() -> Array:
	return [
		["Rank 1 · Moonlight Gu", "moon", "", "", ""],
		["Rank 2 · Moon Path (Moon Link)", "moon_edge", "white_jade", "brew", "moon_link"],
		["Rank 2 · Ward (White Light Ward)", "moon", "white_jade", "stone_veil", "white_light"],
		["Rank 3 · Liquor Fist", "moon_edge", "jade_skin", "four_flavors", ""],
		["Rank 3 · Stealth", "moon_edge", "white_jade", "scale_veil", ""],
		["Inheritance · Exploding Egg & Dog Enslavement", "exploding_egg", "white_jade", "dog_control", ""],
	]


func show_training_setup() -> void:
	menu = make_menu("TrainingSetup")
	switch_to(menu)
	text(menu, "Training · Test Gu Builds", Rect2(94, 58, 990, 64), 46, GOLD, true)
	text(menu, "Pick any opponent (including the Three Kings) and a 4-slot Gu loadout to practice.", Rect2(96, 130, 1006, 36), 19, PALE)
	var card := panel(menu, Rect2(96, 190, 1008, 396), ThemeUI.PANEL_BG, ThemeUI.BORDER_JADE)

	var opponent_items: Array = []
	for stage in TRAINING_STAGES:
		opponent_items.append("%s · %s (%d HP)" % [stage.enemy, stage.name, int(stage.hp)])
	var opponent := dropdown(card, "training_opponent", "Opponent", opponent_items, training_options.opponent, Rect2(28, 24, 460, 44))
	var hero := dropdown(card, "training_hero", "Hero", ["Black Robe", "Moss Robe"], training_options.hero, Rect2(520, 24, 460, 44))
	var grades := dropdown(card, "training_grade", "Aptitude", TRAINING_GRADES, training_options.grade, Rect2(28, 134, 460, 44))

	text(card, "Starting PE", Rect2(520, 134, 220, 30), 17, GOLD)
	var qi := SpinBox.new()
	qi.name = "training_qi"
	qi.position = Vector2(520, 170)
	qi.size = Vector2(210, 44)
	qi.min_value = 0
	qi.max_value = 4 + training_options.grade * 2
	qi.value = mini(int(training_options.qi), int(qi.max_value))
	grades.item_selected.connect(func(idx: int):
		qi.max_value = 4 + idx * 2
		qi.value = mini(int(qi.value), int(qi.max_value)))
	card.add_child(qi)

	text(card, "Starting HP", Rect2(760, 134, 220, 30), 17, GOLD)
	var hp_box := SpinBox.new()
	hp_box.name = "training_hp"
	hp_box.position = Vector2(760, 170)
	hp_box.size = Vector2(220, 44)
	hp_box.min_value = 1
	hp_box.max_value = Rules.MAX_HP
	hp_box.value = training_options.hp
	card.add_child(hp_box)

	var build_labels: Array = []
	for setup in training_builds():
		build_labels.append(setup[0])
	var build := dropdown(card, "training_build", "4-Slot Gu Build", build_labels, training_options.build, Rect2(28, 246, 460, 44))

	var leaf := CheckBox.new()
	leaf.name = "training_leaf"
	leaf.text = "Carry 2 Vitality Leaves"
	leaf.position = Vector2(520, 286)
	leaf.button_pressed = training_options.leaves > 0
	card.add_child(leaf)

	var back := button(menu, "Back", Rect2(96, 622, 220, 52), training_return, false, 18)
	back.name = "training_back"
	var begin := button(menu, "Start Training", Rect2(806, 622, 298, 52), func():
		training_options = {
			"opponent": opponent.selected, "grade": grades.selected, "hero": hero.selected,
			"qi": int(qi.value), "hp": int(hp_box.value), "leaves": 2 if leaf.button_pressed else 0,
			"build": build.selected,
		}
		show_training_battle(), true, 18)
	begin.name = "training_begin"


func show_training_battle() -> void:
	var stage: Dictionary = TRAINING_STAGES[training_options.opponent]
	var build_row: Array = training_builds()[training_options.build]
	var next := BattleScene.instantiate()
	next.configure_training({
		"stage": stage,
		"room": int(stage.get("room", 0)),
		"tactic": str(stage.get("tactic", "")),
		"hero": "ao-reu" if training_options.hero == 1 else "huyen-bao",
		"grade": TRAINING_GRADES[training_options.grade],
		"hp": training_options.hp,
		"qi": mini(training_options.qi, 4 + training_options.grade * 2),
		"max_qi": 4 + training_options.grade * 2,
		"leaves": training_options.leaves,
		"attack_gu": build_row[1],
		"defense_gu": build_row[2],
		"support_gu": build_row[3],
		"killer_gu": build_row[4],
		"realm": mini(4, 1 + training_options.build),
		"small_light_owned": true,
	})
	next.training_setup_requested.connect(show_training_setup)
	switch_to(next)


# ---------------------------------------------------------------------------
# Map Connections Drawer
# ---------------------------------------------------------------------------

class MapGraphControl extends Control:
	var chapter := 1
	var run: Run
	var selected_id := ""

	func node_pos(node: Dictionary) -> Vector2:
		var cols := 3 if chapter in [1, 3] else (4 if chapter == 2 else 2)
		var x := 0.0
		if cols == 2:
			x = lerpf(190.0, size.x - 190.0, float(int(node.col)))
		else:
			x = lerpf(92.0, size.x - 92.0, float(int(node.col)) / float(cols - 1))
		var y := 92.0 + float(int(node.row)) * 180.0
		return Vector2(x, y)

	func _draw() -> void:
		for nid: String in Run.NODE_DEFS:
			var from_node: Dictionary = Run.NODE_DEFS[nid]
			if int(from_node.chapter) != chapter:
				continue
			var p1 := node_pos(from_node)
			for nxt: String in from_node.get("next", []):
				var to_node: Dictionary = Run.NODE_DEFS.get(nxt, {})
				if to_node.is_empty():
					continue
				if int(to_node.chapter) == chapter:
					var p2 := node_pos(to_node)
					var active := nid in run.visited and nxt in run.available_nodes()
					var col := GOLD if active else (Color("#557566") if nid in run.visited else Color("#2f423a"))
					draw_line(p1, p2, col, 3.0 if active else 2.0, true)
				else:
					draw_dashed_line(p1, p1 + Vector2(96, 0), Color("#7a9989"), 2.0, 6.0, true)
