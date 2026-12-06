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
		"chapter": 1, "col": 0, "row": 1, "type": "battle", "badge": "Khởi hành",
		"name": "Rìa rừng Thanh Mao", "desc": "Bầy Điện Lang đầu tiên rình rập ngoài sơn trại.",
		"enemy": "Điện Lang", "hp": 46, "damage": 12, "bite": 8, "heavy": "Vồ mồi", "pace": 1, "tactic": "", "room": 0,
		"rocks": [[3, 12, 30, 34], [4, 10, 27, 36], [2, 13, 25, 37]],
		"stones": 4, "next": ["c1_ravine", "c1_market", "c1_elite"],
	},
	"c1_ravine": {
		"chapter": 1, "col": 1, "row": 0, "type": "battle", "badge": "Chiến đấu",
		"name": "Khe đá Hoang Nha", "desc": "Vách đá che chắn tầm nhìn; tận dụng địa hình để phản kích.",
		"enemy": "Điện Lang", "hp": 56, "damage": 14, "bite": 9, "heavy": "Vồ qua khe", "pace": 1, "tactic": "ravine", "room": 1,
		"rocks": [[4, 11, 20, 30], [5, 12, 19, 37], [2, 13, 18, 35]],
		"stones": 4, "next": ["c1_boss"],
	},
	"c1_market": {
		"chapter": 1, "col": 1, "row": 1, "type": "camp", "badge": "Sơn Trại",
		"name": "Chợ Sơn Trại", "desc": "Băng bó, tĩnh tọa và mua Cổ trùng Nhất chuyển hoặc bảo vật.",
		"enemy": "Thương nhân", "stones": 0, "next": ["c1_boss"],
	},
	"c1_elite": {
		"chapter": 1, "col": 1, "row": 2, "type": "battle", "badge": "Tinh anh",
		"name": "Lối săn tinh anh", "desc": "Điện Lang lao xuyên hàng dọc. Thưởng Cổ & Bảo vật.",
		"enemy": "Điện Lang tinh anh", "hp": 64, "damage": 17, "bite": 11, "heavy": "Vồ xuyên khe", "pace": 2, "tactic": "elite", "room": 1,
		"rocks": [[5, 12, 26, 36], [3, 10, 29, 38], [2, 11, 26, 35]],
		"stones": 6, "next": ["c1_boss"],
	},
	"c1_boss": {
		"chapter": 1, "col": 2, "row": 1, "type": "battle", "badge": "Thủ lĩnh I",
		"name": "Hang Cuồng Điện Lang", "desc": "Vượt qua Cuồng Điện Lang để đột phá lên Nhị chuyển!",
		"enemy": "Cuồng Điện Lang", "hp": 84, "damage": 22, "bite": 13, "heavy": "Cuồng lôi vồ", "pace": 2, "tactic": "king", "room": 2,
		"rocks": [[2, 11, 28, 35], [5, 10, 29, 34], [3, 13, 26, 36]],
		"stones": 6, "breakthrough": 2, "next": ["c2_ridge", "c2_ford"],
	},

	# Chapter II — Suối Sấm & Hẻm Đá (Rank II)
	"c2_ridge": {
		"chapter": 2, "col": 0, "row": 0, "type": "battle", "badge": "Chiến đấu",
		"name": "Sườn đá Mù Sương", "desc": "Sói phóng hồ quang tầm xa từ phía sau mỏm đá.",
		"enemy": "Điện Lang phóng lôi", "hp": 72, "damage": 16, "bite": 10, "heavy": "Hồ quang", "pace": 1, "tactic": "storm", "room": 1,
		"wolf_cell": 22, "rocks": [[4, 12, 26, 37], [5, 11, 29, 34], [3, 10, 27, 36]],
		"stones": 5, "next": ["c2_hub", "c2_elite_den"],
	},
	"c2_ford": {
		"chapter": 2, "col": 0, "row": 2, "type": "battle", "badge": "Thủy chiến",
		"name": "Bãi Đá Suối Sấm", "desc": "Mặt nước dẫn điện sáng tím theo chu kỳ. Tránh nước khi báo sấm.",
		"enemy": "Điện Lang dẫn lôi", "hp": 78, "damage": 17, "bite": 10, "heavy": "Hồ quang", "pace": 1, "tactic": "ford", "room": 4,
		"wolf_cell": 22, "rocks": [[5, 11, 28, 35], [4, 12, 27, 38], [3, 13, 29, 34]],
		"water": [[18, 19, 20, 21, 26, 27], [10, 11, 18, 19, 20, 21], [18, 19, 20, 21, 27, 28]],
		"stones": 5, "next": ["c2_hub", "c2_elite_den"],
	},
	"c2_hub": {
		"chapter": 2, "col": 1, "row": 0, "type": "camp", "badge": "Trạm Dừng",
		"name": "Trạm Dừng Sơn Đạo", "desc": "Mua nguyên liệu Nhị chuyển, Sinh Cơ Diệp và Bảo vật.",
		"enemy": "Lữ khách", "stones": 0, "next": ["c2_ambush", "c2_marsh"],
	},
	"c2_elite_den": {
		"chapter": 2, "col": 1, "row": 2, "type": "battle", "badge": "Tinh anh",
		"name": "Ổ Điện Lang Đầu Đàn", "desc": "Đầu đàn hung hãn. Hạ gục để đoạt Nanh Tinh Anh.",
		"enemy": "Điện Lang đầu đàn", "hp": 96, "damage": 21, "bite": 12, "heavy": "Vồ giữ ổ", "pace": 2, "tactic": "den", "room": 1,
		"wolf_cell": 21, "rocks": [[4, 11, 22, 27, 35], [5, 12, 19, 26, 38], [3, 13, 20, 29, 34]],
		"stones": 7, "next": ["c2_ambush", "c2_marsh"],
	},
	"c2_ambush": {
		"chapter": 2, "col": 2, "row": 0, "type": "battle", "badge": "Hiểm địa",
		"name": "Hẻm Đá Phục Kích", "desc": "Ô nứt giáng đá rơi. Quan sát dấu hiệu trên mặt đất.",
		"enemy": "Điện Lang phục kích", "hp": 86, "damage": 17, "bite": 10, "heavy": "Vồ phục kích", "pace": 2, "tactic": "ambush", "room": 5,
		"wolf_cell": 22, "rocks": [[4, 11, 13, 26, 35], [3, 12, 27, 29, 36], [2, 10, 14, 25, 34]],
		"cracks": [[19, 20, 21, 27, 28], [18, 19, 20, 21, 28], [18, 19, 20, 21, 28, 29]],
		"stones": 5, "next": ["c2_boss"],
	},
	"c2_marsh": {
		"chapter": 2, "col": 2, "row": 2, "type": "battle", "badge": "Đầm Độc",
		"name": "Đầm Rễ Độc", "desc": "Nước độc rút chân nguyên khi bị trúng đòn.",
		"enemy": "Điện Lang nhiễm độc", "hp": 94, "damage": 18, "bite": 10, "heavy": "Phun độc", "pace": 1, "tactic": "marsh", "room": 4,
		"wolf_cell": 21, "rocks": [[4, 12, 26, 37], [3, 13, 27, 36], [5, 11, 28, 35]],
		"water": [[9, 10, 17, 18, 25, 29, 30, 33, 34, 38, 39], [8, 9, 16, 17, 18, 22, 23, 30, 31, 34], [9, 10, 17, 18, 25, 22, 23, 30, 31, 38]],
		"stones": 6, "next": ["c2_boss"],
	},
	"c2_boss": {
		"chapter": 2, "col": 3, "row": 1, "type": "battle", "badge": "Thủ lĩnh II",
		"name": "Lôi Nha Đài", "desc": "Chiến thắng Lôi Nha Trấn Ải để bước vào Tam chuyển Bạch Ngân!",
		"enemy": "Lôi Nha Trấn Ải", "hp": 110, "damage": 20, "bite": 12, "heavy": "Lôi quét ngang", "pace": 2, "tactic": "thunder_boss", "room": 2,
		"wolf_cell": 21, "rocks": [[3, 12, 27, 35], [4, 11, 26, 37], [5, 13, 28, 34]],
		"stones": 8, "breakthrough": 3, "next": ["c3_wind", "c3_altar"],
	},

	# Chapter III — Tam Xoa Cổ Trận (Rank III)
	"c3_wind": {
		"chapter": 3, "col": 0, "row": 0, "type": "battle", "badge": "Phong Ấn",
		"name": "Hẻm Hàn Phong", "desc": "Gió rét quét dọc từng hàng trừ ô khuất sau tảng đá.",
		"enemy": "Điện Lang Hàn Phong", "hp": 116, "damage": 19, "bite": 12, "heavy": "Gió cắt", "pace": 2, "tactic": "wind_pass", "room": 5,
		"wolf_cell": 21, "rocks": [[4, 10, 25, 35, 37], [3, 8, 19, 28, 37], [6, 10, 19, 24, 36]],
		"stones": 6, "next": ["c3_shop", "c3_nodo"],
	},
	"c3_altar": {
		"chapter": 3, "col": 0, "row": 2, "type": "battle", "badge": "Cổ Trận",
		"name": "Đài Trấn Ấn", "desc": "Bước lên ô ấn tím để phá lớp Thạch Giáp dày của địch.",
		"enemy": "Thạch Giáp Lang", "hp": 120, "damage": 18, "bite": 12, "heavy": "Chấn Ấn", "pace": 2, "tactic": "seal_altar", "room": 2,
		"wolf_cell": 21, "rocks": [[4, 11, 27, 35], [3, 13, 25, 35], [5, 10, 26, 36]],
		"runes": [[19, 28], [1, 20], [19, 12]],
		"stones": 6, "next": ["c3_shop", "c3_nodo"],
	},
	"c3_shop": {
		"chapter": 3, "col": 1, "row": 0, "type": "camp", "badge": "Cổ Các",
		"name": "Cổ Các Tam Xoa", "desc": "Dưỡng mạch mở rộng Chân nguyên (+1 trần), mua Bảo vật & Cổ.",
		"enemy": "Chưởng quỹ", "rite": true, "stones": 0, "next": ["c3_boss"],
	},
	"c3_nodo": {
		"chapter": 3, "col": 1, "row": 2, "type": "battle", "badge": "Cổ sư Địch",
		"name": "Đường Núi Tam Xoa", "desc": "Đối đầu Cổ sư Nô đạo cùng Khuyển thú hộ vệ!",
		"enemy": "Cổ sư Nô đạo", "hp": 106, "damage": 19, "bite": 10, "heavy": "Khuyển thú vồ", "pace": 2, "tactic": "nodo", "room": 1,
		"wolf_cell": 21, "hound_hp": 40, "hound_cells": [29, 28, 25],
		"rocks": [[4, 11, 26, 35], [3, 14, 27, 37], [5, 10, 19, 34]],
		"stones": 7, "next": ["c3_boss"],
	},
	"c3_boss": {
		"chapter": 3, "col": 2, "row": 1, "type": "battle", "badge": "Thủ lĩnh III",
		"name": "Điện Trấn Mạch", "desc": "Đánh bại Thạch Vương để mở ba cột sáng Phúc Địa Tam Vương!",
		"enemy": "Thạch Vương", "hp": 138, "damage": 19, "bite": 12, "heavy": "Nội Chấn", "pace": 2, "tactic": "pulse_boss", "room": 2,
		"wolf_cell": 21, "rocks": [[4, 10, 27, 35], [3, 12, 26, 37], [5, 11, 28, 34]],
		"stones": 8, "breakthrough": 4, "next": ["c4_kennel_1", "c4_tin_1", "c4_bao_1"],
	},

	# Chapter IV — Truyền Thừa Tam Vương (Full Build Kept!)
	"c4_kennel_1": {
		"chapter": 4, "col": 0, "row": 0, "type": "battle", "badge": "Khuyển Vương I",
		"name": "Hẻm Bách Khuyển", "desc": "Giữ toàn bộ Cổ & Bảo vật, dẫn Khuyển thú đồng hành phá ải Chó Thiết Giáp.",
		"enemy": "Chó Thiết Giáp", "hp": 130, "damage": 19, "bite": 12, "heavy": "Húc giáp", "pace": 2, "tactic": "armored_hound", "room": 1,
		"wolf_cell": 21, "ally_hound_hp": 28, "rocks": [[4, 11, 27, 35], [3, 13, 26, 37], [5, 10, 18, 34]],
		"stones": 6, "next": ["c4_kennel_boss"],
	},
	"c4_kennel_boss": {
		"chapter": 4, "col": 1, "row": 0, "type": "battle", "badge": "Khuyển Vương",
		"name": "Khuyển Vương Bảo Điện", "desc": "Đại chiến Khuyển Vương Thú Hoàng với toàn bộ bộ Cổ và Khuyển thú của bạn.",
		"enemy": "Khuyển Vương Thú Hoàng", "hp": 152, "damage": 21, "bite": 13, "heavy": "Vương Khuyển Lệnh", "pace": 2, "tactic": "kennel_boss", "room": 2,
		"wolf_cell": 21, "hound_hp": 44, "hound_cells": [29, 28, 25], "ally_hound_hp": 28,
		"rocks": [[4, 11, 26, 35], [3, 14, 27, 37], [5, 10, 19, 34]],
		"stones": 0, "victory_crest": "hound_crest", "next": [],
	},
	"c4_tin_1": {
		"chapter": 4, "col": 0, "row": 1, "type": "tin", "badge": "Tín Vương I",
		"name": "Đài Luyện Trong Sương", "desc": "So tài luyện Hạc Giấy Cổ với Người Lông bằng Chân nguyên thật của bạn.",
		"enemy": "Người Lông", "stones": 6, "next": ["c4_tin_boss"],
	},
	"c4_tin_boss": {
		"chapter": 4, "col": 1, "row": 1, "type": "battle", "badge": "Tín Vương",
		"name": "Cung Tín Vương", "desc": "Mang Ấn Tín Vương đối đầu Hộ Pháp Tín Vương trên chiến trường Cổ sư.",
		"enemy": "Hộ Pháp Tín Vương", "hp": 150, "damage": 21, "bite": 12, "heavy": "Tín Hạc Trảm Hàng", "pace": 2, "tactic": "tin_guardian", "room": 2,
		"wolf_cell": 21, "rocks": [[4, 11, 26, 36], [3, 12, 27, 35], [5, 10, 28, 34]],
		"stones": 0, "victory_crest": "crane_crest", "next": [],
	},
	"c4_bao_1": {
		"chapter": 4, "col": 0, "row": 2, "type": "battle", "badge": "Bạo Vương I",
		"name": "Bãi Đá Núi Lửa", "desc": "Nhận Bạo Trứng Cổ và vượt qua Thú Lửa giữa khe dung nham.",
		"enemy": "Thú Lửa Núi Trọc", "hp": 136, "damage": 20, "bite": 12, "heavy": "Nham Bạo", "pace": 2, "tactic": "bao_volcano", "room": 5,
		"wolf_cell": 22, "rocks": [[9, 12, 18, 28], [5, 13, 25, 36], [4, 11, 26, 35]],
		"cracks": [[19, 20, 21, 27], [17, 18, 19, 28], [18, 20, 27, 29]],
		"stones": 6, "next": ["c4_bao_boss"],
	},
	"c4_bao_boss": {
		"chapter": 4, "col": 1, "row": 2, "type": "battle", "badge": "Bạo Vương",
		"name": "Điện Bạo Vương", "desc": "Mang Ấn Bạo Vương quyết chiến Hỏa Linh Vương để đoạt Truyền Thừa Đỏ!",
		"enemy": "Hỏa Linh Vương", "hp": 164, "damage": 22, "bite": 13, "heavy": "Hỏa Ngục Chấn", "pace": 2, "tactic": "bao_volcano", "room": 2,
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
var gu_receipts: Array[Dictionary] = [{"gu": "moon", "change": 1, "source": "Khởi đầu Thanh Mao Sơn"}]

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
		change_owned_gu("dog_control", 1, "Truyền thừa Khuyển Vương")
		if str(loadout.support).is_empty():
			loadout.support = "dog_control"
	elif id == "c4_bao_1" and owned_gu.get("exploding_egg", 0) <= 0:
		change_owned_gu("exploding_egg", 1, "Truyền thừa Bạo Vương")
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
		return {"error": "Trận đã kết thúc."}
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
				{"id": "gu_jade_skin", "title": "Ngọc Bì Cổ", "desc": Gu.equip_description("jade_skin"), "icon": "jade_skin"},
				{"id": "gu_brew", "title": "Tửu Trùng", "desc": Gu.equip_description("brew"), "icon": "brew"},
				{"id": "gu_stone_veil", "title": "Ẩn Thạch Cổ", "desc": Gu.equip_description("stone_veil"), "icon": "stone_veil"},
			]
		"c1_ravine":
			return [
				{"id": "loot_small_light_leaf", "title": "Tiểu Quang ×2 & Diệp", "desc": "Nhận 2 Tiểu Quang Cổ và 1 Sinh Cơ Diệp.", "icon": "small_light"},
				{"id": "perk_moon_boost", "title": "Ngộ Nguyệt Đạo", "desc": "Tăng vĩnh viễn +7 sát thương Nguyệt Quang Cổ.", "icon": "moon"},
				{"id": "rest_full", "title": "Điều tức trị thương", "desc": "Hồi tối đa 16 Sinh lực và đầy Chân nguyên.", "icon": "vital_leaf"},
			]
		"c1_elite":
			var rel := "jade_token" if (seed % 2 == 0) else "reed_boots"
			return [
				{"id": "loot_boar_relic", "title": "Bạch Thỉ & " + str(Goods.RELICS[rel][0]), "desc": "Nhận Bạch Thỉ Cổ + Bảo vật %s." % Goods.RELICS[rel][0], "icon": rel, "relic": rel},
				{"id": "loot_small_light_stones", "title": "Tiểu Quang ×2 & +4 Thạch", "desc": "Nhận 2 Tiểu Quang Cổ và 4 Nguyên thạch.", "icon": "small_light"},
			]
		"c1_boss":
			return [
				{"id": "boss_lunar_pack", "title": "Nhất bộ Nguyệt Mang", "desc": "Nhận 2 Tiểu Quang Cổ + 1 Sinh Cơ Diệp để hợp luyện Nguyệt Mang.", "icon": "moon_edge"},
				{"id": "boss_ward_pack", "title": "Nguyên liệu Bạch Ngọc", "desc": "Nhận 1 Bạch Thỉ Cổ + 1 Ngọc Bì Cổ + 2 Nguyên thạch.", "icon": "white_jade"},
				{"id": "boss_brew_veil", "title": "Bộ Rượu & Vảy Cá", "desc": "Nhận 1 Bộ Rượu Tứ Vị + 1 Ngư Lân Cổ + 3 Nguyên thạch.", "icon": "wine_set"},
			]
		"c2_ridge", "c2_ford":
			return [
				{"id": "c2_small_light", "title": "Tiểu Quang ×2", "desc": "Tích lũy Tiểu Quang để kích Nguyệt Ấn hoặc suy diễn Sát chiêu.", "icon": "small_light"},
				{"id": "c2_boar_scale", "title": "Bạch Thỉ & Ngư Lân", "desc": "Nhận 1 Bạch Thỉ Cổ và 1 Ngư Lân Cổ.", "icon": "fish_scale"},
				{"id": "c2_leaf_heal", "title": "Dược thảo & Nghỉ", "desc": "Nhận 2 Sinh Cơ Diệp và hồi 14 Sinh lực.", "icon": "vital_leaf"},
			]
		"c2_elite_den":
			return [
				{"id": "relic_elite_fang", "title": "Nanh Tinh Anh", "desc": Goods.RELICS.elite_fang[1], "icon": "elite_fang"},
				{"id": "hunter_pouch", "title": "Túi Dược Thợ Săn", "desc": "Hồi đầy Sinh lực và nhận 2 Sinh Cơ Diệp.", "icon": "vital_leaf"},
			]
		"c2_ambush", "c2_marsh":
			return [
				{"id": "c2_wine_pack", "title": "Bộ Rượu & Tửu Trùng", "desc": "Nhận 1 Tửu Trùng + 1 Bộ Rượu Tứ Vị.", "icon": "four_flavors"},
				{"id": "c2_qi_dew", "title": "Tinh Lộ Tịnh Mạch", "desc": "+1 Sức chứa Chân nguyên và hồi đầy Chân nguyên.", "icon": "essence_pin"},
			]
		"c2_boss":
			return [
				{"id": "relic_essence_pin", "title": "Trâm Tụ Nguyên", "desc": Goods.RELICS.essence_pin[1], "icon": "essence_pin"},
				{"id": "c2_boss_killer_kit", "title": "Đạo ngộ Sát Chiêu", "desc": "Nhận 2 Tiểu Quang Cổ và +4 Nguyên thạch.", "icon": "moon_link"},
				{"id": "perk_moon_boost", "title": "Ngộ Nguyệt Đạo", "desc": "Tăng +7 sát thương Nguyệt Quang & hồi đầy Sinh lực.", "icon": "moon"},
			]
		"c3_wind":
			return [
				{"id": "relic_wind_seal", "title": "Ấn Dẫn Phong", "desc": Goods.RELICS.wind_seal[1], "icon": "wind_seal"},
				{"id": "c2_leaf_heal", "title": "Túi Hàn Dược", "desc": "Hồi 18 Sinh lực và nhận 2 Sinh Cơ Diệp.", "icon": "vital_leaf"},
			]
		"c3_altar":
			return [
				{"id": "stone_marrow", "title": "Thạch Tủy Luyện Thể", "desc": "Tay không vĩnh viễn +4 sát thương mọi trận.", "icon": "iron_hide"},
				{"id": "altar_cache", "title": "Hộp Tiếp Tế Cổ Trận", "desc": "Nhận 6 Nguyên thạch và 1 Sinh Cơ Diệp.", "icon": "jade_token"},
			]
		"c3_nodo":
			return [
				{"id": "nodo_loot", "title": "Ngự Khuyển & Thiết Giáp", "desc": "Nhận Ngự Khuyển Cổ và Bảo vật Giáp Da Thiết Giáp.", "icon": "dog_control"},
			]
		"c3_boss":
			return [
				{"id": "relic_pulse_pearl", "title": "Châu Hoàn Nguyên", "desc": Goods.RELICS.pulse_pearl[1] + " (Mở Tam Vương!)", "icon": "pulse_pearl"},
			]
		"c4_kennel_1":
			return [
				{"id": "c4_kennel_prep", "title": "Tề Chỉnh Bầy Khuyển", "desc": "Hồi đầy Sinh lực và Chân nguyên trước trận cuối.", "icon": "hound_crest"},
			]
		"c4_bao_1":
			return [
				{"id": "relic_blast_crest", "title": "Ấn Bạo Vương", "desc": Goods.RELICS.blast_crest[1] + " + Hồi đầy Chân nguyên.", "icon": "blast_crest"},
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
			change_owned_gu(gu_id, 1, "Thưởng · " + str(current_node().name))
			var slot := Gu.slot_of(gu_id)
			if not slot.is_empty() and str(loadout.get(slot, "")).is_empty():
				loadout[slot] = gu_id
		"loot_small_light_leaf":
			change_owned_gu("small_light", 2, "Chiến lợi phẩm")
			leaves += 1
		"perk_moon_boost":
			moon_bonus += 7
			if node_id == "c2_boss":
				hp = Rules.MAX_HP
		"rest_full":
			hp = mini(Rules.MAX_HP, hp + 16)
			qi = max_qi
		"loot_boar_relic":
			change_owned_gu("white_boar", 1, "Thưởng Tinh anh")
			add_relic(str(chosen.get("relic", "jade_token")))
		"loot_small_light_stones":
			change_owned_gu("small_light", 2, "Thưởng Tinh anh")
			stones += 4
		"boss_lunar_pack":
			change_owned_gu("small_light", 2, "Kho báu Cuồng Lang")
			leaves += 1
		"boss_ward_pack":
			change_owned_gu("white_boar", 1, "Kho báu Cuồng Lang")
			change_owned_gu("jade_skin", 1, "Kho báu Cuồng Lang")
			stones += 2
		"boss_brew_veil":
			wine_sets += 1
			change_owned_gu("fish_scale", 1, "Kho báu Cuồng Lang")
			stones += 3
		"c2_small_light":
			change_owned_gu("small_light", 2, "Chiến lợi phẩm")
		"c2_boar_scale":
			change_owned_gu("white_boar", 1, "Chiến lợi phẩm")
			change_owned_gu("fish_scale", 1, "Chiến lợi phẩm")
		"c2_leaf_heal":
			leaves += 2
			hp = mini(Rules.MAX_HP, hp + 16)
		"relic_elite_fang":
			add_relic("elite_fang")
		"hunter_pouch":
			hp = Rules.MAX_HP
			leaves += 2
		"c2_wine_pack":
			change_owned_gu("brew", 1, "Đầm Độc")
			wine_sets += 1
		"c2_qi_dew":
			max_qi += 1
			qi = max_qi
		"relic_essence_pin":
			add_relic("essence_pin")
		"c2_boss_killer_kit":
			change_owned_gu("small_light", 2, "Lôi Nha Đài")
			stones += 4
		"relic_wind_seal":
			add_relic("wind_seal")
		"stone_marrow":
			strike_bonus += 4
		"altar_cache":
			stones += 6
			leaves += 1
		"nodo_loot":
			change_owned_gu("dog_control", 1, "Cổ sư Nô đạo")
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
		change_owned_gu("paper_crane", 1, "Thắng Đài luyện Tín Vương")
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
		{"id": "buy_leaf", "name": "Sinh Cơ Diệp", "desc": "Hồi %d SL trong trận." % Rules.LEAF_HEAL, "price": Goods.LEAF_PRICE, "icon": "vital_leaf"},
		{"id": "buy_small_light", "name": "Tiểu Quang Cổ ×2", "desc": Gu.equip_description("small_light"), "price": 3, "icon": "small_light"},
		{"id": "buy_jade_skin", "name": "Ngọc Bì Cổ", "desc": Gu.equip_description("jade_skin"), "price": 3, "icon": "jade_skin"},
		{"id": "buy_brew", "name": "Tửu Trùng", "desc": Gu.equip_description("brew"), "price": 3, "icon": "brew"},
		{"id": "buy_stone_veil", "name": "Ẩn Thạch Cổ", "desc": Gu.equip_description("stone_veil"), "price": 3, "icon": "stone_veil"},
		{"id": "buy_white_boar", "name": "Bạch Thỉ Cổ", "desc": Gu.equip_description("white_boar"), "price": 3, "icon": "white_boar"},
		{"id": "buy_wine_set", "name": "Bộ Rượu Tứ Vị", "desc": "Nguyên liệu hợp luyện Tứ Vị Tửu Trùng.", "price": 2, "icon": "wine_set"},
		{"id": "buy_fish_scale", "name": "Ngư Lân Cổ", "desc": Gu.equip_description("fish_scale"), "price": 2, "icon": "fish_scale"},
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
		return "Không có bí phương này."
	var recipe: Dictionary = Gu.REFINEMENTS[recipe_id]
	var needs: Dictionary = recipe.needs
	for ing: String in needs:
		if owned_gu.get(ing, 0) < int(needs[ing]):
			return "Thiếu %s (%d/%d)." % [Gu.gu_name(ing), owned_gu.get(ing, 0), int(needs[ing])]
	if int(recipe.get("wine", 0)) > wine_sets:
		return "Cần Bộ Rượu Tứ Vị (0/1)."
	var cost := int(recipe.get("stones", 0))
	if stones < cost:
		return "Cần %d nguyên thạch." % cost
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
		return "Đã suy diễn."
	if not Gu.KILLER_UNLOCKS.has(killer_id):
		return "Không có sát chiêu này."
	var spec: Dictionary = Gu.KILLER_UNLOCKS[killer_id]
	var needs: Dictionary = spec.needs
	for ing: String in needs:
		if owned_gu.get(ing, 0) < int(needs[ing]):
			return "Cần %s trong Không Khiếu." % Gu.gu_name(ing)
	var cost := int(spec.get("stones", 0))
	if stones < cost:
		return "Cần %d nguyên thạch." % cost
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
