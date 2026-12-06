extends RefCounted

const Rules = preload("res://battle_rules.gd")
const Awakening = preload("res://awakening_rules.gd")
const Gu = preload("res://gu_catalog.gd")
const Goods = preload("res://waypoint_goods.gd")
const TinRefinement = preload("res://tin_refinement.gd")

const CURRENT_VERSION := 31

const NODE_DEFS := {
	# Chapter I — Thanh Mao Sơn (Rank I)
	"c1_edge": {
		"chapter": 1, "col": 0, "row": 1, "type": "battle", "badge": "Departure",
		"name": "Qing Mao Forest Edge", "desc": "The first Lightning Wolf pack prowls outside the clan village.",
		"enemy": "Lightning Wolf", "hp": 46, "damage": 12, "bite": 8, "heavy": "Feral Pounce", "pace": 1, "tactic": "", "room": 0,
		"rocks": [[3, 12, 30, 34], [4, 10, 27, 36], [2, 13, 25, 37]],
		"stones": 4, "next": ["c1_ravine", "c1_market", "c1_elite"],
	},
	"c1_ravine": {
		"chapter": 1, "col": 1, "row": 0, "type": "battle", "badge": "Battle",
		"name": "Wild Fang Ravine", "desc": "Rock walls block line of sight; use the terrain to counterattack.",
		"enemy": "Lightning Wolf", "hp": 56, "damage": 14, "bite": 9, "heavy": "Ravine Pounce", "pace": 1, "tactic": "ravine", "room": 1,
		"rocks": [[4, 11, 20, 30], [5, 12, 19, 37], [2, 13, 18, 35]],
		"stones": 4, "next": ["c1_boss"],
	},
	"c1_market": {
		"chapter": 1, "col": 1, "row": 1, "type": "camp", "badge": "Clan Village",
		"name": "Village Market", "desc": "Bandage wounds, meditate, and buy Rank 1 Gu worms or Relics.",
		"enemy": "Merchant", "stones": 0, "next": ["c1_boss"],
	},
	"c1_elite": {
		"chapter": 1, "col": 1, "row": 2, "type": "battle", "badge": "Elite",
		"name": "Elite Hunting Trail", "desc": "Lightning Wolf charges across rows. Drops Gu & a Relic.",
		"enemy": "Elite Lightning Wolf", "hp": 64, "damage": 17, "bite": 11, "heavy": "Gorge Pounce", "pace": 2, "tactic": "elite", "room": 1,
		"rocks": [[5, 12, 26, 36], [3, 10, 29, 38], [2, 11, 26, 35]],
		"stones": 6, "next": ["c1_boss"],
	},
	"c1_boss": {
		"chapter": 1, "col": 2, "row": 1, "type": "battle", "badge": "Boss 1",
		"name": "Frenzy Wolf Den", "desc": "Defeat the Frenzy Lightning Wolf to advance to Rank 2!",
		"enemy": "Frenzy Lightning Wolf", "hp": 84, "damage": 22, "bite": 13, "heavy": "Frenzy Thunder Pounce", "pace": 2, "tactic": "king", "room": 2,
		"rocks": [[2, 11, 28, 35], [5, 10, 29, 34], [3, 13, 26, 36]],
		"stones": 6, "breakthrough": 2, "next": ["c2_ridge", "c2_ford"],
	},

	# Chapter II — Suối Sấm & Hẻm Đá (Rank II)
	"c2_ridge": {
		"chapter": 2, "col": 0, "row": 0, "type": "battle", "badge": "Battle",
		"name": "Misty Stone Ridge", "desc": "The wolf fires ranged lightning arcs from behind rocky crags.",
		"enemy": "Arc Lightning Wolf", "hp": 72, "damage": 16, "bite": 10, "heavy": "Lightning Arc", "pace": 1, "tactic": "storm", "room": 1,
		"wolf_cell": 22, "rocks": [[4, 12, 26, 37], [5, 11, 29, 34], [3, 10, 27, 36]],
		"stones": 5, "next": ["c2_hub", "c2_elite_den"],
	},
	"c2_ford": {
		"chapter": 2, "col": 0, "row": 2, "type": "battle", "badge": "Water Battle",
		"name": "Thunder Stream Ford", "desc": "Water conducts purple lightning in cycles. Avoid water on thunder turns.",
		"enemy": "Surge Lightning Wolf", "hp": 78, "damage": 17, "bite": 10, "heavy": "Lightning Arc", "pace": 1, "tactic": "ford", "room": 4,
		"wolf_cell": 22, "rocks": [[5, 11, 28, 35], [4, 12, 27, 38], [3, 13, 29, 34]],
		"water": [[18, 19, 20, 21, 26, 27], [10, 11, 18, 19, 20, 21], [18, 19, 20, 21, 27, 28]],
		"stones": 5, "next": ["c2_hub", "c2_elite_den"],
	},
	"c2_hub": {
		"chapter": 2, "col": 1, "row": 0, "type": "camp", "badge": "Waystation",
		"name": "Mountain Waystation", "desc": "Buy Rank 2 materials, Vitality Leaves, and Relics.",
		"enemy": "Traveler", "stones": 0, "next": ["c2_ambush", "c2_marsh"],
	},
	"c2_elite_den": {
		"chapter": 2, "col": 1, "row": 2, "type": "battle", "badge": "Elite",
		"name": "Alpha Wolf Den", "desc": "A ferocious pack alpha. Slay it to claim the Elite Fang.",
		"enemy": "Alpha Lightning Wolf", "hp": 96, "damage": 21, "bite": 12, "heavy": "Den-Guard Pounce", "pace": 2, "tactic": "den", "room": 1,
		"wolf_cell": 21, "rocks": [[4, 11, 22, 27, 35], [5, 12, 19, 26, 38], [3, 13, 20, 29, 34]],
		"stones": 7, "next": ["c2_ambush", "c2_marsh"],
	},
	"c2_ambush": {
		"chapter": 2, "col": 2, "row": 0, "type": "battle", "badge": "Hazard",
		"name": "Ambush Stone Gorge", "desc": "Cracked tiles trigger falling rocks. Watch the markings on the ground.",
		"enemy": "Ambush Lightning Wolf", "hp": 86, "damage": 17, "bite": 10, "heavy": "Ambush Pounce", "pace": 2, "tactic": "ambush", "room": 5,
		"wolf_cell": 22, "rocks": [[4, 11, 13, 26, 35], [3, 12, 27, 29, 36], [2, 10, 14, 25, 34]],
		"cracks": [[19, 20, 21, 27, 28], [18, 19, 20, 21, 28], [18, 19, 20, 21, 28, 29]],
		"stones": 5, "next": ["c2_boss"],
	},
	"c2_marsh": {
		"chapter": 2, "col": 2, "row": 2, "type": "battle", "badge": "Toxic Marsh",
		"name": "Poison Root Marsh", "desc": "Venomous water drains Primeval Essence when you take a hit.",
		"enemy": "Venom Lightning Wolf", "hp": 94, "damage": 18, "bite": 10, "heavy": "Venom Spray", "pace": 1, "tactic": "marsh", "room": 4,
		"wolf_cell": 21, "rocks": [[4, 12, 26, 37], [3, 13, 27, 36], [5, 11, 28, 35]],
		"water": [[9, 10, 17, 18, 25, 29, 30, 33, 34, 38, 39], [8, 9, 16, 17, 18, 22, 23, 30, 31, 34], [9, 10, 17, 18, 25, 22, 23, 30, 31, 38]],
		"stones": 6, "next": ["c2_boss"],
	},
	"c2_boss": {
		"chapter": 2, "col": 3, "row": 1, "type": "battle", "badge": "Boss 2",
		"name": "Thunder Fang Platform", "desc": "Defeat the Thunder Fang Guardian to ascend to Rank 3 White Silver!",
		"enemy": "Thunder Fang Guardian", "hp": 110, "damage": 20, "bite": 12, "heavy": "Thunder Sweep", "pace": 2, "tactic": "thunder_boss", "room": 2,
		"wolf_cell": 21, "rocks": [[3, 12, 27, 35], [4, 11, 26, 37], [5, 13, 28, 34]],
		"stones": 8, "breakthrough": 3, "next": ["c3_wind", "c3_altar"],
	},

	# Chapter III — Tam Xoa Cổ Trận (Rank III)
	"c3_wind": {
		"chapter": 3, "col": 0, "row": 0, "type": "battle", "badge": "Wind Hazard",
		"name": "Cold Wind Pass", "desc": "Freezing gusts sweep down each row, blocked only on tiles behind rocks.",
		"enemy": "Frost Lightning Wolf", "hp": 116, "damage": 19, "bite": 12, "heavy": "Severing Gale", "pace": 2, "tactic": "wind_pass", "room": 5,
		"wolf_cell": 21, "rocks": [[4, 10, 25, 35, 37], [3, 8, 19, 28, 37], [6, 10, 19, 24, 36]],
		"stones": 6, "next": ["c3_shop", "c3_nodo"],
	},
	"c3_altar": {
		"chapter": 3, "col": 0, "row": 2, "type": "battle", "badge": "Gu Formation",
		"name": "Seal Altar", "desc": "Step onto purple seal tiles to shatter the foe's thick Stone Armor.",
		"enemy": "Stone Armor Wolf", "hp": 120, "damage": 18, "bite": 12, "heavy": "Seal Tremor", "pace": 2, "tactic": "seal_altar", "room": 2,
		"wolf_cell": 21, "rocks": [[4, 11, 27, 35], [3, 13, 25, 35], [5, 10, 26, 36]],
		"runes": [[19, 28], [1, 20], [19, 12]],
		"stones": 6, "next": ["c3_shop", "c3_nodo"],
	},
	"c3_shop": {
		"chapter": 3, "col": 1, "row": 0, "type": "camp", "badge": "Gu Pavilion",
		"name": "San Cha Gu Pavilion", "desc": "Nurture meridians to expand Primeval Essence (+1 cap), buy Relics & Gu.",
		"enemy": "Shopkeeper", "rite": true, "stones": 0, "next": ["c3_boss"],
	},
	"c3_nodo": {
		"chapter": 3, "col": 1, "row": 2, "type": "battle", "badge": "Foe Gu Master",
		"name": "San Cha Mountain Path", "desc": "Face an Enslavement Gu Master and their guarding Hound!",
		"enemy": "Enslavement Gu Master", "hp": 106, "damage": 19, "bite": 10, "heavy": "Hound Pounce", "pace": 2, "tactic": "nodo", "room": 1,
		"wolf_cell": 21, "hound_hp": 40, "hound_cells": [29, 28, 25],
		"rocks": [[4, 11, 26, 35], [3, 14, 27, 37], [5, 10, 19, 34]],
		"stones": 7, "next": ["c3_boss"],
	},
	"c3_boss": {
		"chapter": 3, "col": 2, "row": 1, "type": "battle", "badge": "Boss 3",
		"name": "Pulse Hall", "desc": "Defeat the Stone King to unlock the three pillars of Three Kings Blessed Land!",
		"enemy": "Stone King", "hp": 138, "damage": 19, "bite": 12, "heavy": "Inner Tremor", "pace": 2, "tactic": "pulse_boss", "room": 2,
		"wolf_cell": 21, "rocks": [[4, 10, 27, 35], [3, 12, 26, 37], [5, 11, 28, 34]],
		"stones": 8, "breakthrough": 4, "next": ["c4_kennel_1", "c4_tin_1", "c4_bao_1"],
	},

	# Chapter IV — Three Kings Inheritance (Full Build Kept!)
	"c4_kennel_1": {
		"chapter": 4, "col": 0, "row": 0, "type": "battle", "badge": "King Quan 1",
		"name": "Hundred-Hound Gorge", "desc": "Keep all your Gu & Relics; lead an allied Hound past the Steel Armor Dog.",
		"enemy": "Steel Armor Dog", "hp": 130, "damage": 19, "bite": 12, "heavy": "Armored Ram", "pace": 2, "tactic": "armored_hound", "room": 1,
		"wolf_cell": 21, "ally_hound_hp": 28, "rocks": [[4, 11, 27, 35], [3, 13, 26, 37], [5, 10, 18, 34]],
		"stones": 6, "next": ["c4_kennel_boss"],
	},
	"c4_kennel_boss": {
		"chapter": 4, "col": 1, "row": 0, "type": "battle", "badge": "King Quan",
		"name": "King Quan's Palace", "desc": "Battle King Quan's Dog Emperor with your full Gu loadout and allied Hound.",
		"enemy": "King Quan's Dog Emperor", "hp": 152, "damage": 21, "bite": 13, "heavy": "Dog Emperor Decree", "pace": 2, "tactic": "kennel_boss", "room": 2,
		"wolf_cell": 21, "hound_hp": 44, "hound_cells": [29, 28, 25], "ally_hound_hp": 28,
		"rocks": [[4, 11, 26, 35], [3, 14, 27, 37], [5, 10, 19, 34]],
		"stones": 0, "victory_crest": "hound_crest", "next": [],
	},
	"c4_tin_1": {
		"chapter": 4, "col": 0, "row": 1, "type": "tin", "badge": "King Xin 1",
		"name": "Misty Refinement Platform", "desc": "Compete against a Hairy Man to refine Paper Crane Gu using your true Primeval Essence.",
		"enemy": "Hairy Man", "stones": 6, "next": ["c4_tin_boss"],
	},
	"c4_tin_boss": {
		"chapter": 4, "col": 1, "row": 1, "type": "battle", "badge": "King Xin",
		"name": "King Xin's Palace", "desc": "Wield the King Xin Crest against King Xin's Guardian on the Gu Master arena.",
		"enemy": "King Xin's Guardian", "hp": 150, "damage": 21, "bite": 12, "heavy": "Crane Row Slash", "pace": 2, "tactic": "tin_guardian", "room": 2,
		"wolf_cell": 21, "rocks": [[4, 11, 26, 36], [3, 12, 27, 35], [5, 10, 28, 34]],
		"stones": 0, "victory_crest": "crane_crest", "next": [],
	},
	"c4_bao_1": {
		"chapter": 4, "col": 0, "row": 2, "type": "battle", "badge": "King Bao 1",
		"name": "Volcanic Crag Field", "desc": "Receive Exploding Egg Gu and overcome the Fire Beast amid lava fissures.",
		"enemy": "Bald-Peak Fire Beast", "hp": 136, "damage": 20, "bite": 12, "heavy": "Lava Burst", "pace": 2, "tactic": "bao_volcano", "room": 5,
		"wolf_cell": 22, "rocks": [[9, 12, 18, 28], [5, 13, 25, 36], [4, 11, 26, 35]],
		"cracks": [[19, 20, 21, 27], [17, 18, 19, 28], [18, 20, 27, 29]],
		"stones": 6, "next": ["c4_bao_boss"],
	},
	"c4_bao_boss": {
		"chapter": 4, "col": 1, "row": 2, "type": "battle", "badge": "King Bao",
		"name": "King Bao's Hall", "desc": "Wield the King Bao Crest in a final clash with the Fire Spirit King to claim the Red Inheritance!",
		"enemy": "Fire Spirit King", "hp": 164, "damage": 22, "bite": 13, "heavy": "Inferno Quake", "pace": 2, "tactic": "bao_volcano", "room": 2,
		"wolf_cell": 21, "rocks": [[3, 12, 26, 35], [4, 11, 27, 36], [5, 13, 28, 34]],
		"cracks": [[16, 17, 18, 25, 29], [10, 19, 20, 28, 33], [11, 18, 22, 27, 35]],
		"stones": 0, "victory_crest": "blast_crest", "next": [],
	},
}

const ALL_SHOP_ITEMS := [
	"buy_leaf", "buy_small_light", "buy_jade_skin", "buy_brew",
	"buy_stone_veil", "buy_white_boar", "buy_wine_set", "buy_fish_scale", "buy_relic",
]

var profile: Dictionary
var seed: int
var version := CURRENT_VERSION
var realm := 1
var hp := Rules.MAX_HP
var qi := Rules.MAX_QI
var max_qi := Rules.MAX_QI
var stones := 8
var leaves := 1
var moon_bonus := 0
var strike_bonus := 0
var wine_sets := 0
var pulse_rite := false

var node_id := ""
var visited: Array[String] = []
var phase := "map" # map, battle, tin_trial, camp, reward, victory, death
var active_chapter := 1

var owned_gu := {"moon": 1}
var loadout := {"attack": "moon", "defense": "", "support": "", "killer": ""}
var unlocked_killers: Array[String] = []
var relics: Array[String] = []
var gu_receipts: Array[Dictionary] = [{"gu": "moon", "change": 1, "source": "Qing Mao Mountain Start"}]

var shop_bought := {}
var camp_rested := false
var reward_offers: Array[Dictionary] = []
var cleared_crest := ""

var battle: Rules
var tin_refinement: TinRefinement
var battle_log: Array = []
var run_log: Array = []


func _init(awakened: Dictionary, run_seed: int, save_version: int = CURRENT_VERSION) -> void:
	profile = awakened.duplicate(true)
	seed = run_seed
	version = save_version
	max_qi = int(profile.get("max_qi", 4))
	qi = max_qi
	hp = Rules.MAX_HP
	stones = int(profile.get("stones", 8))
	leaves = int(profile.get("leaves", 1))
	phase = "map"
	node_id = ""
	enter_node("c1_edge")


func current_node() -> Dictionary:
	return NODE_DEFS.get(node_id, NODE_DEFS.c1_edge)


func current_stage() -> Dictionary:
	return current_node()


func available_nodes() -> Array[String]:
	if node_id.is_empty():
		return ["c1_edge"]
	if node_id in visited:
		var next: Array[String] = []
		for nxt: String in current_node().get("next", []):
			if nxt not in visited:
				next.append(nxt)
		return next
	return [node_id]


func can_enter_node(id: String) -> bool:
	if phase != "map":
		return false
	return id in available_nodes()


func enter_node(id: String) -> bool:
	if id not in NODE_DEFS:
		return false
	if not visited.is_empty() and id not in available_nodes():
		return false
	node_id = id
	var node := current_node()
	active_chapter = int(node.chapter)
	shop_bought.clear()
	camp_rested = false
	run_log.append(["enter", id])
	if node.type == "camp":
		phase = "camp"
		return true
	if node.type == "tin":
		phase = "tin_trial"
		tin_refinement = TinRefinement.new(seed % TinRefinement.RECIPES.size(), qi, max_qi)
		return true
	# Setup tactical combat on real battle_rules
	if id == "c4_kennel_1" and owned_gu.get("dog_control", 0) <= 0:
		change_owned_gu("dog_control", 1, "King Quan Inheritance")
		if str(loadout.support).is_empty():
			loadout.support = "dog_control"
	elif id == "c4_bao_1" and owned_gu.get("exploding_egg", 0) <= 0:
		change_owned_gu("exploding_egg", 1, "King Bao Inheritance")
		if owned_gu.get("moon_edge", 0) <= 0:
			loadout.attack = "exploding_egg"
	battle = build_battle_for_node(node)
	battle_log.clear()
	phase = "battle"
	return true


func build_battle_for_node(node: Dictionary) -> Rules:
	var variant := floori(seed / pow(3.0, mini(visited.size(), 8))) % 3
	var rocks_arr: Array = node.rocks[variant % node.rocks.size()]
	var water_arr: Array = node.water[variant % node.water.size()] if node.has("water") else []
	var cracks_arr: Array = node.cracks[variant % node.cracks.size()] if node.has("cracks") else []
	var runes_arr: Array = node.runes[variant % node.runes.size()] if node.has("runes") else []
	var h_cells: Array = node.get("hound_cells", [])
	var h_cell := int(h_cells[variant % h_cells.size()]) if not h_cells.is_empty() else -1

	var ars := {
		"attack_gu": loadout.attack,
		"defense_gu": loadout.defense,
		"support_gu": loadout.support,
		"killer_gu": loadout.killer,
		"relics": relics.duplicate(),
		"realm": realm,
		"leaves": leaves,
		"strike_bonus": strike_bonus,
		"small_light_owned": owned_gu.get("small_light", 0) > 0,
		"ally_hound_hp": node.get("ally_hound_hp", 0),
	}
	return battle_for(node, variant, hp, qi, max_qi, moon_bonus, ars, str(node.get("tactic", "")), true, rocks_arr, water_arr, cracks_arr, runes_arr, h_cell)


static func battle_for(stage: Dictionary, variant: int, hero_hp: int, hero_qi: int, hero_max_qi: int, bonus: int = 0,
		arsenal: Dictionary = {}, tactic_override: String = "", revised_ward: bool = true,
		rocks_opt: Array = [], water_opt: Array = [], cracks_opt: Array = [], runes_opt: Array = [], h_cell_opt: int = -1) -> Rules:
	var rocks_use: Array = rocks_opt if not rocks_opt.is_empty() else (stage.rocks[variant % stage.rocks.size()] if stage.has("rocks") else (stage.rooms[variant % stage.rooms.size()] if stage.has("rooms") else Rules.ROCKS))
	var water_use: Array = water_opt if not water_opt.is_empty() else (stage.water[variant % stage.water.size()] if stage.has("water") else [])
	var cracks_use: Array = cracks_opt if not cracks_opt.is_empty() else (stage.cracks[variant % stage.cracks.size()] if stage.has("cracks") else [])
	var runes_use: Array = runes_opt if not runes_opt.is_empty() else (stage.runes[variant % stage.runes.size()] if stage.has("runes") else [])
	var h_cell := h_cell_opt
	if h_cell < 0 and stage.has("hound_cells"):
		h_cell = int(stage.hound_cells[variant % stage.hound_cells.size()])
	var opts := {
		"hp": hero_hp,
		"qi": hero_qi,
		"max_qi": hero_max_qi,
		"wolf_hp": stage.hp,
		"rocks": rocks_use,
		"water": water_use,
		"cracks": cracks_use,
		"runes": runes_use,
		"heavy": stage.heavy,
		"damage": stage.damage,
		"bite": stage.bite,
		"pace": stage.pace,
		"hound_cell": h_cell,
		"hound_hp": stage.get("hound_hp", 0),
		"moon_bonus": bonus,
		"tactic": tactic_override if not tactic_override.is_empty() else stage.get("tactic", ""),
		"wolf_cell": stage.get("wolf_cell", 21),
		"revised_ward": revised_ward,
	}
	opts.merge(arsenal, true)
	return Rules.new(opts)


func perform(action: String, target: int = -1) -> Dictionary:
	if phase != "battle":
		return {"error": "Battle has already ended."}
	var exchange: Dictionary = battle.take_turn(action, target)
	if exchange.has("error"):
		return exchange
	battle_log.append([action, target])
	if battle.result == Rules.DEFEAT:
		hp = 0
		phase = "death"
	elif battle.result == Rules.VICTORY:
		on_battle_victory()
	return exchange


func on_battle_victory() -> void:
	hp = mini(Rules.MAX_HP, maxi(1, battle.hp))
	qi = mini(max_qi, battle.qi + 1)
	leaves = battle.leaves
	var node := current_node()
	if node_id not in visited:
		visited.append(node_id)
	stones += int(node.get("stones", 0))

	if node.has("breakthrough"):
		var next_realm := int(node.breakthrough)
		if next_realm > realm:
			realm = next_realm
			if next_realm <= 3:
				max_qi += 1
				qi = max_qi
				hp = mini(Rules.MAX_HP, hp + 14)
			else:
				hp = Rules.MAX_HP
				qi = max_qi

	if node.has("victory_crest"):
		var crest := str(node.victory_crest)
		add_relic(crest)
		cleared_crest = crest
		phase = "victory"
		return

	reward_offers = build_rewards_for(node_id)
	if reward_offers.is_empty():
		phase = "map"
	else:
		phase = "reward"


func build_rewards_for(id: String) -> Array[Dictionary]:
	match id:
		"c1_edge":
			return [
				{"id": "gu_jade_skin", "title": "Jade Skin Gu", "desc": Gu.equip_description("jade_skin"), "icon": "jade_skin"},
				{"id": "gu_brew", "title": "Liquor Worm", "desc": Gu.equip_description("brew"), "icon": "brew"},
				{"id": "gu_stone_veil", "title": "Stealth Rock Gu", "desc": Gu.equip_description("stone_veil"), "icon": "stone_veil"},
			]
		"c1_ravine":
			return [
				{"id": "loot_small_light_leaf", "title": "Little Light ×2 & Leaf", "desc": "Receive 2 Little Light Gu and 1 Vitality Leaf.", "icon": "small_light"},
				{"id": "perk_moon_boost", "title": "Moon Path Insight", "desc": "Permanently gain +7 DMG with Moonlight Gu.", "icon": "moon"},
				{"id": "rest_full", "title": "Breathing & Recovery", "desc": "Restore up to 16 HP and full Primeval Essence.", "icon": "vital_leaf"},
			]
		"c1_elite":
			var rel := "jade_token" if (seed % 2 == 0) else "reed_boots"
			return [
				{"id": "loot_boar_relic", "title": "White Boar & " + str(Goods.RELICS[rel][0]), "desc": "Receive White Boar Gu + Relic: %s." % Goods.RELICS[rel][0], "icon": rel, "relic": rel},
				{"id": "loot_small_light_stones", "title": "Little Light ×2 & +4 Stones", "desc": "Receive 2 Little Light Gu and 4 primeval stones.", "icon": "small_light"},
			]
		"c1_boss":
			return [
				{"id": "boss_lunar_pack", "title": "Path to Moonglow Gu", "desc": "Receive 2 Little Light Gu + 1 Vitality Leaf to refine Moonglow Gu.", "icon": "moon_edge"},
				{"id": "boss_ward_pack", "title": "White Jade Materials", "desc": "Receive 1 White Boar Gu + 1 Jade Skin Gu + 2 primeval stones.", "icon": "white_jade"},
				{"id": "boss_brew_veil", "title": "Wine Set & Fish Scale", "desc": "Receive 1 Four Flavors Wine Set + 1 Fish Scale Gu + 3 primeval stones.", "icon": "wine_set"},
			]
		"c2_ridge", "c2_ford":
			return [
				{"id": "c2_small_light", "title": "Little Light ×2", "desc": "Stock up Little Light Gu to trigger Moon Mark or deduce a Killer Move.", "icon": "small_light"},
				{"id": "c2_boar_scale", "title": "White Boar & Fish Scale", "desc": "Receive 1 White Boar Gu and 1 Fish Scale Gu.", "icon": "fish_scale"},
				{"id": "c2_leaf_heal", "title": "Herbs & Rest", "desc": "Receive 2 Vitality Leaves and restore 14 HP.", "icon": "vital_leaf"},
			]
		"c2_elite_den":
			return [
				{"id": "relic_elite_fang", "title": "Elite Fang", "desc": Goods.RELICS.elite_fang[1], "icon": "elite_fang"},
				{"id": "hunter_pouch", "title": "Hunter's Remedy Pouch", "desc": "Restore full HP and receive 2 Vitality Leaves.", "icon": "vital_leaf"},
			]
		"c2_ambush", "c2_marsh":
			return [
				{"id": "c2_wine_pack", "title": "Wine Set & Liquor Worm", "desc": "Receive 1 Liquor Worm + 1 Four Flavors Wine Set.", "icon": "four_flavors"},
				{"id": "c2_qi_dew", "title": "Meridian Spirit Dew", "desc": "+1 Primeval Essence capacity and restore full Primeval Essence.", "icon": "essence_pin"},
			]
		"c2_boss":
			return [
				{"id": "relic_essence_pin", "title": "Essence Hairpin", "desc": Goods.RELICS.essence_pin[1], "icon": "essence_pin"},
				{"id": "c2_boss_killer_kit", "title": "Killer Move Insight", "desc": "Receive 2 Little Light Gu and +4 primeval stones.", "icon": "moon_link"},
				{"id": "perk_moon_boost", "title": "Moon Path Insight", "desc": "Gain +7 Moonlight Gu DMG & restore full HP.", "icon": "moon"},
			]
		"c3_wind":
			return [
				{"id": "relic_wind_seal", "title": "Wind Guide Seal", "desc": Goods.RELICS.wind_seal[1], "icon": "wind_seal"},
				{"id": "c2_leaf_heal", "title": "Frost-Ward Remedy", "desc": "Restore 18 HP and receive 2 Vitality Leaves.", "icon": "vital_leaf"},
			]
		"c3_altar":
			return [
				{"id": "stone_marrow", "title": "Stone Marrow Tempering", "desc": "Strike permanently deals +4 DMG in all battles.", "icon": "iron_hide"},
				{"id": "altar_cache", "title": "Altar Supply Coffer", "desc": "Receive 6 primeval stones and 1 Vitality Leaf.", "icon": "jade_token"},
			]
		"c3_nodo":
			return [
				{"id": "nodo_loot", "title": "Dog Enslavement & Ironhide", "desc": "Receive Dog Enslavement Gu and the Ironhide Armor Relic.", "icon": "dog_control"},
			]
		"c3_boss":
			return [
				{"id": "relic_pulse_pearl", "title": "Essence Return Pearl", "desc": Goods.RELICS.pulse_pearl[1] + " (Unlocks Three Kings!)", "icon": "pulse_pearl"},
			]
		"c4_kennel_1":
			return [
				{"id": "c4_kennel_prep", "title": "Rally the Hound Pack", "desc": "Restore full HP and Primeval Essence before the final battle.", "icon": "hound_crest"},
			]
		"c4_bao_1":
			return [
				{"id": "relic_blast_crest", "title": "King Bao Crest", "desc": Goods.RELICS.blast_crest[1] + " + Restore full Primeval Essence.", "icon": "blast_crest"},
			]
	return []


func claim_reward(reward_id: String) -> bool:
	if phase != "reward":
		return false
	var chosen := {}
	for offer in reward_offers:
		if str(offer.id) == reward_id:
			chosen = offer
			break
	if chosen.is_empty():
		return false
	match reward_id:
		"gu_jade_skin", "gu_brew", "gu_stone_veil":
			var gu_id := reward_id.replace("gu_", "")
			change_owned_gu(gu_id, 1, "Reward · " + str(current_node().name))
			var slot := Gu.slot_of(gu_id)
			if not slot.is_empty() and str(loadout.get(slot, "")).is_empty():
				loadout[slot] = gu_id
		"loot_small_light_leaf":
			change_owned_gu("small_light", 2, "Battle Spoils")
			leaves += 1
		"perk_moon_boost":
			moon_bonus += 7
			if node_id == "c2_boss":
				hp = Rules.MAX_HP
		"rest_full":
			hp = mini(Rules.MAX_HP, hp + 16)
			qi = max_qi
		"loot_boar_relic":
			change_owned_gu("white_boar", 1, "Elite Reward")
			add_relic(str(chosen.get("relic", "jade_token")))
		"loot_small_light_stones":
			change_owned_gu("small_light", 2, "Elite Reward")
			stones += 4
		"boss_lunar_pack":
			change_owned_gu("small_light", 2, "Frenzy Wolf Hoard")
			leaves += 1
		"boss_ward_pack":
			change_owned_gu("white_boar", 1, "Frenzy Wolf Hoard")
			change_owned_gu("jade_skin", 1, "Frenzy Wolf Hoard")
			stones += 2
		"boss_brew_veil":
			wine_sets += 1
			change_owned_gu("fish_scale", 1, "Frenzy Wolf Hoard")
			stones += 3
		"c2_small_light":
			change_owned_gu("small_light", 2, "Battle Spoils")
		"c2_boar_scale":
			change_owned_gu("white_boar", 1, "Battle Spoils")
			change_owned_gu("fish_scale", 1, "Battle Spoils")
		"c2_leaf_heal":
			leaves += 2
			hp = mini(Rules.MAX_HP, hp + 16)
		"relic_elite_fang":
			add_relic("elite_fang")
		"hunter_pouch":
			hp = Rules.MAX_HP
			leaves += 2
		"c2_wine_pack":
			change_owned_gu("brew", 1, "Toxic Marsh")
			wine_sets += 1
		"c2_qi_dew":
			max_qi += 1
			qi = max_qi
		"relic_essence_pin":
			add_relic("essence_pin")
		"c2_boss_killer_kit":
			change_owned_gu("small_light", 2, "Thunder Fang Platform")
			stones += 4
		"relic_wind_seal":
			add_relic("wind_seal")
		"stone_marrow":
			strike_bonus += 4
		"altar_cache":
			stones += 6
			leaves += 1
		"nodo_loot":
			change_owned_gu("dog_control", 1, "Enslavement Gu Master")
			add_relic("iron_hide")
			if str(loadout.support).is_empty():
				loadout.support = "dog_control"
		"relic_pulse_pearl":
			add_relic("pulse_pearl")
		"c4_kennel_prep":
			hp = Rules.MAX_HP
			qi = max_qi
		"relic_blast_crest":
			add_relic("blast_crest")
			qi = max_qi
	reward_offers.clear()
	phase = "map"
	run_log.append(["reward", reward_id])
	return true


func act_tin_refinement(action: String) -> bool:
	if phase != "tin_trial" or tin_refinement == null:
		return false
	if not tin_refinement.apply(action):
		return false
	run_log.append(["tin", action])
	qi = tin_refinement.qi
	if tin_refinement.won:
		if node_id not in visited:
			visited.append(node_id)
		stones += int(current_node().get("stones", 6))
		change_owned_gu("paper_crane", 1, "King Xin Refinement Trial Win")
		add_relic("crane_crest")
		qi = max_qi
		phase = "map"
	elif tin_refinement.lost:
		phase = "death"
	return true


func leave_camp() -> bool:
	if phase != "camp":
		return false
	if node_id not in visited:
		visited.append(node_id)
	phase = "map"
	run_log.append(["leave_camp"])
	return true


func camp_rest(kind: String) -> bool:
	if phase != "camp":
		return false
	if kind == "heal":
		if camp_rested:
			return false
		hp = mini(Rules.MAX_HP, hp + 14)
		camp_rested = true
		run_log.append(["rest", "heal"])
		return true
	if kind == "qi":
		if camp_rested:
			return false
		qi = max_qi
		camp_rested = true
		run_log.append(["rest", "qi"])
		return true
	if kind == "pulse_rite":
		if pulse_rite or stones < 8:
			return false
		stones -= 8
		pulse_rite = true
		max_qi += 1
		qi = max_qi
		hp = mini(Rules.MAX_HP, hp + 8)
		run_log.append(["rest", "pulse_rite"])
		return true
	return false


func shop_catalog() -> Array[Dictionary]:
	var rel: String = Goods.RELIC_ORDER[(seed + active_chapter) % 3]
	if active_chapter >= 2:
		rel = Goods.RELIC_ORDER[(seed + active_chapter) % 5]
	if rel in relics:
		for candidate in Goods.RELIC_ORDER.slice(0, 7):
			if candidate not in relics:
				rel = candidate
				break
	var rel_info: Array = Goods.RELICS.get(rel, [rel, ""])
	return [
		{"id": "buy_leaf", "name": "Vitality Leaf", "desc": "Restore %d HP in battle." % Rules.LEAF_HEAL, "price": Goods.LEAF_PRICE, "icon": "vital_leaf"},
		{"id": "buy_small_light", "name": "Little Light Gu ×2", "desc": Gu.equip_description("small_light"), "price": 3, "icon": "small_light"},
		{"id": "buy_jade_skin", "name": "Jade Skin Gu", "desc": Gu.equip_description("jade_skin"), "price": 3, "icon": "jade_skin"},
		{"id": "buy_brew", "name": "Liquor Worm", "desc": Gu.equip_description("brew"), "price": 3, "icon": "brew"},
		{"id": "buy_stone_veil", "name": "Stealth Rock Gu", "desc": Gu.equip_description("stone_veil"), "price": 3, "icon": "stone_veil"},
		{"id": "buy_white_boar", "name": "White Boar Gu", "desc": Gu.equip_description("white_boar"), "price": 3, "icon": "white_boar"},
		{"id": "buy_wine_set", "name": "Four Flavors Wine Set", "desc": "Material to refine Four Flavors Liquor Worm.", "price": 2, "icon": "wine_set"},
		{"id": "buy_fish_scale", "name": "Fish Scale Gu", "desc": Gu.equip_description("fish_scale"), "price": 2, "icon": "fish_scale"},
		{"id": "buy_relic", "name": str(rel_info[0]), "desc": str(rel_info[1]), "price": Goods.RELIC_PRICE, "icon": rel, "relic": rel},
	]


func buy_shop_item(id: String) -> bool:
	if phase != "camp" or shop_bought.has(id):
		return false
	for item in shop_catalog():
		if str(item.id) != id:
			continue
		var price := int(item.price)
		if stones < price:
			return false
		if id == "buy_relic" and str(item.get("relic", "")) in relics:
			return false
		stones -= price
		shop_bought[id] = true
		var shop_src := str(current_node().name)
		match id:
			"buy_leaf":
				leaves += 1
			"buy_small_light":
				change_owned_gu("small_light", 2, shop_src)
			"buy_jade_skin":
				change_owned_gu("jade_skin", 1, shop_src)
				if str(loadout.defense).is_empty():
					loadout.defense = "jade_skin"
			"buy_brew":
				change_owned_gu("brew", 1, shop_src)
				if str(loadout.support).is_empty():
					loadout.support = "brew"
			"buy_stone_veil":
				change_owned_gu("stone_veil", 1, shop_src)
				if str(loadout.support).is_empty():
					loadout.support = "stone_veil"
			"buy_white_boar":
				change_owned_gu("white_boar", 1, shop_src)
			"buy_wine_set":
				wine_sets += 1
			"buy_fish_scale":
				change_owned_gu("fish_scale", 1, shop_src)
			"buy_relic":
				add_relic(str(item.relic))
		run_log.append(["buy", id])
		return true
	return false


func equip_gu(slot: String, gu_id: String) -> bool:
	if slot not in loadout:
		return false
	if gu_id.is_empty():
		loadout[slot] = ""
		run_log.append(["equip", slot, ""])
		return true
	if slot == "killer":
		if gu_id not in unlocked_killers:
			return false
		loadout.killer = gu_id
		run_log.append(["equip", slot, gu_id])
		return true
	if owned_gu.get(gu_id, 0) <= 0:
		return false
	if Gu.slot_of(gu_id) != slot:
		return false
	loadout[slot] = gu_id
	run_log.append(["equip", slot, gu_id])
	return true


func refine_unavailable(recipe_id: String) -> String:
	if not Gu.REFINEMENTS.has(recipe_id):
		return "Recipe not found."
	var recipe: Dictionary = Gu.REFINEMENTS[recipe_id]
	var needs: Dictionary = recipe.needs
	for ing: String in needs:
		if owned_gu.get(ing, 0) < int(needs[ing]):
			return "Need %s (%d/%d)." % [Gu.gu_name(ing), owned_gu.get(ing, 0), int(needs[ing])]
	if int(recipe.get("wine", 0)) > wine_sets:
		return "Need Four Flavors Wine Set (0/1)."
	var cost := int(recipe.get("stones", 0))
	if stones < cost:
		return "Need %d primeval stones." % cost
	return ""


func refine_gu(recipe_id: String) -> bool:
	if not refine_unavailable(recipe_id).is_empty():
		return false
	var recipe: Dictionary = Gu.REFINEMENTS[recipe_id]
	var src := str(recipe.title)
	var needs: Dictionary = recipe.needs
	var replaced_equipped := ""
	for ing: String in needs:
		var qty := int(needs[ing])
		change_owned_gu(ing, -qty, src)
		for s: String in loadout:
			if loadout[s] == ing and owned_gu.get(ing, 0) <= 0:
				replaced_equipped = s
	if int(recipe.get("wine", 0)) > 0:
		wine_sets -= int(recipe.wine)
	stones -= int(recipe.get("stones", 0))
	change_owned_gu(recipe_id, 1, src)
	var target_slot := Gu.slot_of(recipe_id)
	if not target_slot.is_empty() and (replaced_equipped == target_slot or str(loadout[target_slot]).is_empty() or target_slot in ["attack", "defense"]):
		loadout[target_slot] = recipe_id
	run_log.append(["refine", recipe_id])
	return true


func killer_unavailable(killer_id: String) -> String:
	if killer_id in unlocked_killers:
		return "Already deduced."
	if not Gu.KILLER_UNLOCKS.has(killer_id):
		return "Killer Move not found."
	var spec: Dictionary = Gu.KILLER_UNLOCKS[killer_id]
	var needs: Dictionary = spec.needs
	for ing: String in needs:
		if owned_gu.get(ing, 0) < int(needs[ing]):
			return "Need %s in Aperture." % Gu.gu_name(ing)
	var cost := int(spec.get("stones", 0))
	if stones < cost:
		return "Need %d primeval stones." % cost
	return ""


func unlock_killer(killer_id: String) -> bool:
	if not killer_unavailable(killer_id).is_empty():
		return false
	var spec: Dictionary = Gu.KILLER_UNLOCKS[killer_id]
	stones -= int(spec.get("stones", 0))
	unlocked_killers.append(killer_id)
	loadout.killer = killer_id
	run_log.append(["unlock_killer", killer_id])
	return true


func add_relic(id: String) -> void:
	if not id.is_empty() and id not in relics and Goods.RELICS.has(id):
		relics.append(id)


func change_owned_gu(id: String, quantity: int, source: String) -> void:
	owned_gu[id] = maxi(0, int(owned_gu.get(id, 0)) + quantity)
	gu_receipts.append({"gu": id, "change": quantity, "source": source})


func snapshot() -> Dictionary:
	return {
		"version": CURRENT_VERSION,
		"profile": profile,
		"seed": seed,
		"realm": realm,
		"hp": hp,
		"qi": qi,
		"max_qi": max_qi,
		"stones": stones,
		"leaves": leaves,
		"moon_bonus": moon_bonus,
		"strike_bonus": strike_bonus,
		"wine_sets": wine_sets,
		"pulse_rite": pulse_rite,
		"node_id": node_id,
		"visited": visited.duplicate(),
		"phase": phase,
		"active_chapter": active_chapter,
		"owned_gu": owned_gu.duplicate(),
		"loadout": loadout.duplicate(),
		"unlocked_killers": unlocked_killers.duplicate(),
		"relics": relics.duplicate(),
		"gu_receipts": gu_receipts.duplicate(true),
		"shop_bought": shop_bought.duplicate(),
		"camp_rested": camp_rested,
		"reward_offers": reward_offers.duplicate(true),
		"cleared_crest": cleared_crest,
		"battle_log": battle_log.duplicate(true),
	}


static func restore(saved: Variant) -> RefCounted:
	if not saved is Dictionary:
		return null
	if int(saved.get("version", 0)) != CURRENT_VERSION:
		return null
	var prof: Variant = saved.get("profile", {})
	if not prof is Dictionary or str(prof.get("hero", "")) not in ["huyen-bao", "ao-reu"]:
		return null
	var run = load("res://run_state.gd").new(prof, int(saved.get("seed", 1)))
	run.realm = int(saved.get("realm", 1))
	run.hp = int(saved.get("hp", Rules.MAX_HP))
	run.qi = int(saved.get("qi", 4))
	run.max_qi = int(saved.get("max_qi", 4))
	run.stones = int(saved.get("stones", 0))
	run.leaves = int(saved.get("leaves", 0))
	run.moon_bonus = int(saved.get("moon_bonus", 0))
	run.strike_bonus = int(saved.get("strike_bonus", 0))
	run.wine_sets = int(saved.get("wine_sets", 0))
	run.pulse_rite = bool(saved.get("pulse_rite", false))
	run.node_id = str(saved.get("node_id", "c1_edge"))
	run.visited.assign(saved.get("visited", []))
	run.phase = str(saved.get("phase", "map"))
	run.active_chapter = int(saved.get("active_chapter", 1))
	run.owned_gu = saved.get("owned_gu", {"moon": 1}).duplicate()
	run.loadout = saved.get("loadout", {"attack": "moon", "defense": "", "support": "", "killer": ""}).duplicate()
	run.unlocked_killers.assign(saved.get("unlocked_killers", []))
	run.relics.assign(saved.get("relics", []))
	run.gu_receipts.assign(saved.get("gu_receipts", []))
	run.shop_bought = saved.get("shop_bought", {}).duplicate()
	run.camp_rested = bool(saved.get("camp_rested", false))
	run.reward_offers.assign(saved.get("reward_offers", []))
	run.cleared_crest = str(saved.get("cleared_crest", ""))
	run.battle_log = saved.get("battle_log", []).duplicate(true)
	if run.phase == "battle":
		run.battle = run.build_battle_for_node(run.current_node())
		for cmd in run.battle_log:
			if cmd is Array and cmd.size() == 2:
				run.battle.take_turn(str(cmd[0]), int(cmd[1]))
	elif run.phase == "tin_trial":
		run.tin_refinement = TinRefinement.new(run.seed % TinRefinement.RECIPES.size(), run.qi, run.max_qi)
	return run
