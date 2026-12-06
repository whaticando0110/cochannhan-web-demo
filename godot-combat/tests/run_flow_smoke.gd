extends SceneTree

const Scene = preload("res://run_flow.tscn")
const Run = preload("res://run_state.gd")
const Rules = preload("res://battle_rules.gd")
const Gu = preload("res://gu_catalog.gd")
const Goods = preload("res://waypoint_goods.gd")
const Awakening = preload("res://awakening_rules.gd")
const TinRefinement = preload("res://tin_refinement.gd")

var failed := false
var path: String
var flow: Control


func _initialize() -> void:
	call_deferred("exercise")


func check(condition: bool, message: String) -> void:
	if condition:
		return
	failed = true
	push_error(message)


func key(code: Key, pressed: bool = true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	root.push_input(event, true)


func click(point: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)


func click_button(name: String) -> void:
	var button := flow.find_child(name, true, false) as Button
	check(button != null and not button.disabled, "Missing or disabled button %s" % name)
	if button != null:
		click(button.get_global_rect().get_center())
	await process_frame


func wait_until(condition: Callable, message: String, frames: int = 900) -> void:
	for index in range(frames):
		if condition.call():
			return
		await process_frame
	check(false, message)


func shoot(code: Key, target: int = -1) -> void:
	var active: Control = flow.current
	var handle := active.get_instance_id()
	key(code)
	if target >= 0:
		click(active.field.position + active.field.cell_center(target))
	await wait_until(func(): return flow.current.get_instance_id() != handle or not flow.current.busy, "Unfinished exchange")
	await process_frame


func launch() -> void:
	if is_instance_valid(flow):
		root.remove_child(flow)
		flow.queue_free()
	flow = Scene.instantiate()
	flow.save_path = path
	flow.ceremony_limit = 12
	root.add_child(flow)
	await process_frame


func test_awakening_and_owned_aperture() -> void:
	for row in [
		[12, 24, 4, 11, 2],
		[20, 40, 6, 8, 1],
		[30, 60, 8, 5, 1],
		[40, 80, 10, 2, 0],
		[49, 97, 10, 2, 0],
	]:
		var profile := Awakening.profile_for("huyen-bao", row[0])
		check(profile.sea_pct == row[1] and profile.max_qi == row[2] and profile.stones == row[3] and profile.leaves == row[4],
			"Awakening trade-off mismatch for depth %d: %s" % [row[0], str(profile)])

	var r := Run.new(Awakening.profile_for("huyen-bao", 24), 42)
	check(r.owned_gu.get("moon", 0) == 1 and r.owned_gu.get("jade_skin", 0) == 0, "Fresh run must own only Moon Gu initially")
	check(not r.equip_gu("defense", "jade_skin"), "Must reject equipping unowned Gu (no loaned kits)")
	check(not r.equip_gu("attack", "jade_skin"), "Must reject equipping Gu into wrong slot")
	check(r.equip_gu("attack", "moon"), "Must allow equipping owned Attack Gu")

	# Quick-step + Attack + Guard +2 QI + Allied Hound + Exploding Egg
	var b := Rules.new({
		"attack_gu": "exploding_egg",
		"defense_gu": "white_jade",
		"support_gu": "dog_control",
		"killer_gu": "",
		"relics": ["essence_pin", "blast_crest", "crane_crest"],
		"qi": 3, "max_qi": 6, "wolf_hp": 80, "hound_cell": 22, "hound_hp": 30,
	})
	check(b.qi == 4, "essence_pin must add +1 starting PE")
	check(b.attack_range_bonus() == 1, "crane_crest must grant +1 range")
	var qs := b.take_turn("move", 18)
	check(qs.quick_step and b.turn == 1 and b.step_used and b.hero == 18, "1-tile Quick-Step must preserve turn 1")
	check(not b.can_quick_step(10), "Only one Quick-Step per turn allowed")

	var summon := b.take_turn("dog_control")
	check(b.turn == 2 and not b.step_used and b.live_ally_hound() >= 0 and b.ally_hound_hp == Gu.ALLY_HOUND_HP,
		"Dog Enslavement Gu must summon an allied Hound and resolve turn")
	check(not summon.ally_events.is_empty(), "Allied Hound should act cleanly after summoning")

	var boom := b.take_turn("exploding_egg", b.wolf)
	check(boom.wolf_damage >= Gu.EGG_CENTER_DAMAGE + Goods.BLAST_CREST_BONUS and boom.hound_damage >= Gu.EGG_SPLASH_DAMAGE,
		"Exploding Egg + Blast Crest + splash failed: %s" % str(boom))

	# Guard +2 PE
	var g := Rules.new({"qi": 0, "max_qi": 4})
	g.take_turn("guard")
	check(g.qi == 2, "Guard must restore +2 PE")

	# All 4 refinements & both killers in Owned-Gu Run
	r.change_owned_gu("small_light", 3, "test")
	r.change_owned_gu("jade_skin", 1, "test")
	r.change_owned_gu("white_boar", 1, "test")
	r.change_owned_gu("brew", 1, "test")
	r.wine_sets += 1
	r.change_owned_gu("stone_veil", 1, "test")
	r.change_owned_gu("fish_scale", 1, "test")
	r.stones += 30
	check(r.refine_gu("moon_edge") and r.loadout.attack == "moon_edge", "Moonglow Gu refine & auto-equip failed")
	check(r.refine_gu("white_jade") and r.loadout.defense == "white_jade", "White Jade refine failed")
	check(r.refine_gu("four_flavors") and r.loadout.support == "four_flavors", "Four Flavors refine failed")
	check(r.refine_gu("scale_veil"), "Stealth Scales Gu refine failed")
	check(r.unlock_killer("moon_link") and "moon_link" in r.unlocked_killers, "Moon Link killer unlock failed")
	check(r.unlock_killer("white_light") and r.equip_gu("killer", "white_light"), "White Light unlock/equip failed")


func finish_battle_fast(run_obj: Run) -> void:
	run_obj.battle.wolf_hp = 1
	run_obj.battle.hound_hp = 0
	var ex := run_obj.perform("moon" if run_obj.battle.has_gu("moon") and run_obj.battle.qi >= 2 else "guard")
	if run_obj.phase == "battle":
		# Guarantee lethal if wolf survived turn 1
		run_obj.battle.wolf_hp = 1
		run_obj.battle.hero = run_obj.battle.wolf - 1 if run_obj.battle.wolf % 8 > 0 else run_obj.battle.wolf + 1
		if run_obj.battle.hero in run_obj.battle.rocks:
			run_obj.battle.rocks = []
		ex = run_obj.perform("strike")
		check(not ex.has("error"), "Fast finish strike failed: %s" % str(ex))


func test_all_tam_vuong_routes() -> void:
	for route_head in ["c4_kennel_1", "c4_tin_1", "c4_bao_1"]:
		var r := Run.new(Awakening.profile_for("ao-reu", 40), 77)
		r.change_owned_gu("small_light", 2, "test")
		r.change_owned_gu("jade_skin", 1, "test")
		r.change_owned_gu("white_boar", 1, "test")
		r.stones = 25
		r.refine_gu("moon_edge")
		r.refine_gu("white_jade")
		r.unlock_killer("moon_link")
		r.add_relic("elite_fang")
		r.add_relic("essence_pin")

		# Walk main spine Chapter I -> Chapter III Boss
		var path_nodes := ["c1_edge", "c1_elite", "c1_boss", "c2_ford", "c2_hub", "c2_marsh", "c2_boss", "c3_altar", "c3_nodo", "c3_boss"]
		for nid in path_nodes:
			if r.phase == "battle":
				finish_battle_fast(r)
			if r.phase == "reward":
				r.claim_reward(str(r.reward_offers[0].id))
			if r.phase == "camp":
				r.leave_camp()
			if nid != r.node_id and r.phase == "map":
				check(r.enter_node(nid), "Could not advance to node %s from %s" % [nid, r.node_id])

		if r.phase == "battle":
			finish_battle_fast(r)
		if r.phase == "reward":
			r.claim_reward(str(r.reward_offers[0].id))

		check(r.realm == 4 and r.phase == "map", "Must reach Three Kings gate at Realm 4 (got realm=%d phase=%s)" % [r.realm, r.phase])
		check(route_head in r.available_nodes(), "Three Kings branch %s missing from available nodes" % route_head)
		check(r.enter_node(route_head), "Could not enter Three Kings route %s" % route_head)

		if route_head == "c4_tin_1":
			check(r.phase == "tin_trial" and r.tin_refinement.max_qi >= 8, "Tin trial must use real max_qi")
			r.act_tin_refinement(TinRefinement.STABILIZE)
			r.act_tin_refinement(TinRefinement.STABILIZE)
			r.act_tin_refinement(TinRefinement.STABILIZE)
			check(r.phase == "map" and "crane_crest" in r.relics and r.owned_gu.get("paper_crane", 0) >= 1,
				"Tin trial completion must award paper_crane & crane_crest")
			r.enter_node("c4_tin_boss")
			check(r.battle.has_gu("moon_edge") and r.battle.has_gu("white_jade") and r.battle.has_relic("crane_crest"),
				"King Xin boss must keep full player loadout & crane_crest!")
			finish_battle_fast(r)
		elif route_head == "c4_kennel_1":
			check(r.battle.has_gu("moon_edge") and r.battle.has_gu("white_jade") and r.battle.live_ally_hound() >= 0,
				"King Quan must keep full Gu loadout + allied hound!")
			finish_battle_fast(r)
			r.claim_reward(str(r.reward_offers[0].id))
			r.enter_node("c4_kennel_boss")
			finish_battle_fast(r)
			check("hound_crest" in r.relics, "King Quan boss must award hound_crest")
		else:
			check(r.owned_gu.get("exploding_egg", 0) >= 1 and r.battle.has_gu("white_jade"),
				"King Bao must grant Exploding Egg Gu & keep full defense/relics")
			finish_battle_fast(r)
			r.claim_reward(str(r.reward_offers[0].id))
			r.enter_node("c4_bao_boss")
			finish_battle_fast(r)
			check("blast_crest" in r.relics, "King Bao boss must award blast_crest")

		check(r.phase == "victory", "Route %s did not reach victory" % route_head)

	# Verify save / restore roundtrip on mid-map + mid-battle
	var s_run := Run.new(Awakening.profile_for("huyen-bao", 24), 99)
	s_run.perform("move", 18) # Quick-Step
	var snap := s_run.snapshot()
	var restored := Run.restore(snap)
	check(restored != null and restored.phase == "battle" and restored.battle.hero == 18 and restored.battle.step_used,
		"Snapshot/restore did not preserve mid-battle Quick-Step state")


func exercise() -> void:
	var data := ProjectSettings.globalize_path("res://build")
	DirAccess.make_dir_recursive_absolute(data)
	path = data.path_join("run-flow-v2-%d.json" % Time.get_ticks_usec())

	test_awakening_and_owned_aperture()
	test_all_tam_vuong_routes()

	# End-to-end UI test: Entry -> Ceremony -> First Battle -> Quick-Step dodge + Moon kill -> Reward -> Map -> Aperture -> Camp -> Save reload
	await launch()
	await click_button("huyen_bao")
	check(flow.current.name == "Ceremony", "Hero button did not open Ceremony")
	key(KEY_D)
	await wait_until(func(): return flow.current.result_confirm != null, "Ceremony never reached Awakening modal")
	key(KEY_D, false)
	var confirm: Button = flow.current.result_confirm
	click(confirm.get_global_rect().get_center())
	await process_frame
	check(flow.run != null and flow.run.phase == "battle" and flow.run.node_id == "c1_edge", "Awakening did not start c1_edge")

	# Quick-step 1 tile right (keeps turn 1!) -> then step to a clear safe tile -> cast Moon twice to win
	await shoot(KEY_1, 18)
	check(flow.run.battle.turn == 1 and flow.run.battle.hero == 18, "Quick-step in live run did not preserve turn 1")
	var safe_cell := -1
	for candidate in [10, 26]:
		if candidate in flow.run.battle.move_targets() and candidate not in flow.run.battle.intent.get("cells", []):
			safe_cell = candidate
			break
	check(safe_cell >= 0, "Expected an unblocked dodge tile after quick-step in c1_edge")
	await shoot(KEY_1, safe_cell)
	check(flow.run.battle.turn == 2 and flow.run.battle.hero == safe_cell, "Second move did not end turn 1 cleanly")
	await shoot(KEY_3)
	check(flow.run.battle.wolf_hp == 20, "Moon hit failed after quick-step")
	await shoot(KEY_3)
	check(flow.run.phase == "reward" and flow.current.name == "RewardScreen", "Victory did not open RewardScreen")

	await click_button("reward_gu_jade_skin")
	check(flow.run.phase == "map" and flow.current.name == "MapScreen", "Claiming reward did not return to MapScreen")
	check(flow.run.owned_gu.get("jade_skin", 0) == 1 and flow.run.loadout.defense == "jade_skin",
		"Jade Skin reward did not auto-equip cleanly")

	# Open Aperture modal & verify UI buttons exist
	await click_button("open_gu_book")
	check(flow.find_child("ApertureDrawer", true, false) != null, "Aperture modal did not open from MapScreen")
	await click_button("close_aperture")

	# Enter Market Camp -> Rest & Buy -> Leave Camp -> Reload Save
	await click_button("node_c1_market")
	await click_button("enter_selected_node")
	check(flow.run.phase == "camp" and flow.current.name == "CampScreen", "Did not enter c1_market CampScreen")
	await click_button("buy_small_light")
	check(flow.run.owned_gu.get("small_light", 0) == 2, "Shop purchase did not add small_light to owned_gu")
	await click_button("leave_camp")
	check(flow.run.phase == "map" and "c1_boss" in flow.run.available_nodes(), "Leaving camp did not open c1_boss")

	# Persist & reload test
	await launch()
	check(flow.run != null and flow.run.phase == "map" and "c1_boss" in flow.run.available_nodes() and flow.run.owned_gu.get("small_light", 0) == 2,
		"Reloading run save did not preserve map progress and owned_gu")

	# Test death + Rebirth UI
	flow.run.enter_node("c1_boss")
	flow.run.battle.hp = 1
	flow.show_run()
	await shoot(KEY_4)
	check(flow.run.phase == "death", "Boss defeat did not enter death phase")
	await click_button("rebirth")
	await click_button("skip_ceremony")
	check(flow.run.phase == "battle" and flow.run.node_id == "c1_edge" and flow.run.profile.hero == "huyen-bao",
		"Skip ceremony on rebirth did not restart cleanly")

	DirAccess.remove_absolute(path)
	if not failed:
		print("Godot roguelike v2 passed: Awakening trade-offs, owned-Gu 4-slot aperture, quick-step, +2 PE guard, all 4 refinements, both killers, 4-chapter map, camp/shop, save/reload, and all 3 Three Kings routes!")
	quit(1 if failed else 0)
