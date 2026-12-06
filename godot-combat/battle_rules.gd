extends RefCounted

const Gu = preload("res://gu_catalog.gd")
const Goods = preload("res://waypoint_goods.gd")

const COLUMNS := 8
const ROWS := 5
const ROCKS := [3, 12, 30, 34]
const MAX_HP := 48
const MAX_QI := 4
const VICTORY := "win"
const DEFEAT := "loss"
const MOVE_RANGE := 2
const MOON_RANGE := 4
const MOON_COST := 2
const STRIKE_DAMAGE := 14
const GUARD_REDUCTION := .7
const GUARD_QI := 2
const JADE_COST := 1
const JADE_ABSORB := 5
const JADE_TURNS := 2
const LEAF_HEAL := 12
const THUNDER_CROSS_BONUS := 4
const THUNDER_OPEN_BONUS := 5
const MARSH_LUNGE_DAMAGE := 16
const MARSH_JAW_BONUS := 6
const ALTAR_ARMOR := 8
const ALTAR_BREAK_TURNS := 5
const ALTAR_OPEN_STRIKE := 4
const PULSE_ENRAGE_DAMAGE := 3
const PULSE_OPEN_BONUS := 5
const HOUND_FRONT_ARMOR := 7
const HOUND_FLANK_STRIKE := 4
const NODO_HOUND_RANGE := 5
const BIND_COST := 1
const BIND_RANGE := 2

var turn := 1
var hero := 17
var wolf := 21
var hp := MAX_HP
var wolf_hp := MAX_HP
var qi := MAX_QI
var intent := {}
var result := ""
var rocks: Array = ROCKS
var max_qi := MAX_QI
var wolf_max := MAX_HP
var heavy_name := "Vồ mồi"
var heavy_damage := 12
var bite_damage := 8
var pace := 1
var moon_damage := 26
var jade_skin := false
var jade_turns := 0
var leaves := 0
var tactic := ""
var heavy_count := 0
var recovering := false
var moon_equipped := true
var refined_gu := ""
var moon_link_equipped := false
var moon_link_used := false
var white_light_equipped := false
var white_light_used := false
var white_light_hits := 0
var build_family := ""
var moon_mark := false
var ward_strength := 0
var counter_ready := false
var starter_gu := ""
var revised_ward := false
var water: Array = []
var brew_left := 0
var brew_ready := false
var strong_strikes := 0
var cracks: Array = []
var steps_bonus := 0
var veil_turns := 0
var relic := ""
var relic_ready := false
var relics: Array = []
var relic_ready_map: Dictionary = {}
var attack_gu := ""
var defense_gu := ""
var support_gu := ""
var killer_gu := ""
var realm := 1
var allow_quick_step := true
var step_used := false
var strike_bonus := 0
var runes: Array = []
var seal_turns := 0
var pulse_open := false
var hound_facing := -1
var hound_cell := -1
var hound_hp := 0
var hound_max := 0
var hound_mark := false
var ordered_cell := -1
var ally_hound_cell := -1
var ally_hound_hp := 0
var ally_hound_max := Gu.ALLY_HOUND_HP


func _init(options: Dictionary = {}) -> void:
	rocks = options.get("rocks", ROCKS)
	hp = options.get("hp", MAX_HP)
	qi = options.get("qi", MAX_QI)
	max_qi = options.get("max_qi", MAX_QI)
	wolf_max = options.get("wolf_hp", MAX_HP)
	wolf_hp = wolf_max
	heavy_name = options.get("heavy", heavy_name)
	heavy_damage = options.get("damage", heavy_damage)
	bite_damage = options.get("bite", bite_damage)
	pace = options.get("pace", pace)
	moon_damage += int(options.get("moon_bonus", 0))
	leaves = options.get("leaves", 0)
	tactic = options.get("tactic", "")
	wolf = options.get("wolf_cell", wolf)
	hound_cell = options.get("hound_cell", -1)
	hound_max = options.get("hound_hp", 0)
	hound_hp = hound_max
	realm = options.get("realm", 1)
	allow_quick_step = options.get("allow_quick_step", true)

	# Normalize legacy + new 4-slot loadout fields cleanly
	var raw_refined: String = options.get("refined_gu", "")
	var raw_starter: String = options.get("starter_gu", "")
	var raw_moon: bool = options.get("moon_equipped", true)
	var raw_jade: bool = options.get("jade_skin", false)
	var raw_moon_link: bool = options.get("moon_link", false)
	var raw_white_light: bool = options.get("white_light", false)

	attack_gu = options.get("attack_gu", "")
	if attack_gu.is_empty():
		if raw_refined in Gu.ATTACK_POOL:
			attack_gu = raw_refined
		elif raw_moon:
			attack_gu = "moon"

	defense_gu = options.get("defense_gu", "")
	if defense_gu.is_empty():
		if raw_refined in Gu.DEFENSE_POOL:
			defense_gu = raw_refined
		elif raw_jade:
			defense_gu = "jade_skin"

	support_gu = options.get("support_gu", "")
	if support_gu.is_empty():
		if raw_refined in Gu.SUPPORT_POOL:
			support_gu = raw_refined
		elif raw_starter in Gu.SUPPORT_POOL:
			support_gu = raw_starter

	killer_gu = options.get("killer_gu", "")
	if killer_gu.is_empty():
		if raw_moon_link or raw_refined == "moon_link":
			killer_gu = "moon_link"
		elif raw_white_light or raw_refined == "white_light":
			killer_gu = "white_light"

	# Legacy mirrors for compatibility with tests and animations
	moon_equipped = attack_gu == "moon"
	jade_skin = defense_gu == "jade_skin"
	refined_gu = raw_refined
	if refined_gu.is_empty():
		for candidate in [attack_gu, defense_gu, support_gu]:
			if candidate in ["moon_edge", "white_jade", "four_flavors", "scale_veil", "exploding_egg"]:
				refined_gu = candidate
				break
	starter_gu = raw_starter
	if starter_gu.is_empty():
		if support_gu in ["brew", "stone_veil"]:
			starter_gu = support_gu
		elif moon_equipped:
			starter_gu = "moon"
		elif jade_skin:
			starter_gu = "jade_skin"

	moon_link_equipped = killer_gu == "moon_link" and attack_gu == "moon_edge"
	white_light_equipped = killer_gu == "white_light" and defense_gu == "white_jade"

	if attack_gu == "moon_edge" and options.get("small_light_owned", false):
		moon_mark = true
	if Gu.build_family(refined_gu, starter_gu) != "":
		build_family = Gu.build_family(refined_gu, starter_gu)
	elif not attack_gu.is_empty() and attack_gu == "moon_edge":
		build_family = "lunar"
	elif defense_gu == "white_jade":
		build_family = "ward"
	elif support_gu in ["brew", "four_flavors"]:
		build_family = "brew"
	elif support_gu in ["stone_veil", "scale_veil"]:
		build_family = "veil"

	revised_ward = options.get("revised_ward", true)
	water = options.get("water", [])
	cracks = options.get("cracks", [])
	runes = options.get("runes", [])
	strike_bonus = options.get("strike_bonus", 0)
	brew_left = Gu.BREW_CHARGES if support_gu == "brew" or starter_gu == "brew" else 0

	relic = options.get("relic", "")
	var raw_relics: Array = options.get("relics", [])
	for entry in raw_relics:
		var r := str(entry)
		if not r.is_empty() and r not in relics:
			relics.append(r)
	if not relic.is_empty() and relic not in relics:
		relics.append(relic)
	elif not relics.is_empty():
		relic = relics[0]

	for r in relics:
		if r in ["reed_boots", "jade_token", "elite_fang", "wind_seal", "pulse_pearl", "iron_hide", "crane_crest", "blast_crest"]:
			relic_ready_map[r] = true
	relic_ready = has_ready_relic(relic) if not relic.is_empty() else not relic_ready_map.is_empty()
	if has_relic("essence_pin"):
		qi = mini(max_qi, qi + 1)

	var start_ally_hp := int(options.get("ally_hound_hp", 0))
	if start_ally_hp <= 0 and (has_relic("hound_crest") or tactic == "kennel_boss"):
		start_ally_hp = Gu.ALLY_HOUND_HP
	if start_ally_hp > 0:
		ally_hound_hp = start_ally_hp
		ally_hound_max = maxi(Gu.ALLY_HOUND_HP, start_ally_hp)
		ally_hound_cell = int(options.get("ally_hound_cell", -1))
		if ally_hound_cell < 0 or ally_hound_cell in rocks or ally_hound_cell in [hero, wolf, hound_cell]:
			ally_hound_cell = pick_open_neighbor(hero)

	forecast()


func has_gu(id: String) -> bool:
	if id.is_empty():
		return false
	if id in [attack_gu, defense_gu, support_gu, killer_gu]:
		return true
	match id:
		"moon":
			return moon_equipped
		"jade_skin":
			return jade_skin
		"moon_link":
			return moon_link_equipped
		"white_light":
			return white_light_equipped
	return refined_gu == id or starter_gu == id


func has_relic(id: String) -> bool:
	return not id.is_empty() and (id == relic or id in relics)


func has_ready_relic(id: String) -> bool:
	return bool(relic_ready_map.get(id, false))


func spend_relic(ready_map: Dictionary, id: String) -> void:
	ready_map[id] = false


func pick_open_neighbor(origin: int) -> int:
	for candidate in neighbors(origin):
		if candidate not in rocks and candidate != wolf and candidate != live_hound() and candidate != hero:
			return candidate
	return -1


static func grid(cell: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(cell % COLUMNS, cell / COLUMNS)


static func cell_name(cell: int) -> String:
	var point := grid(cell)
	return "%s%d" % [char(65 + point.x), point.y + 1]


static func distance(a: int, b: int) -> int:
	var offset := (grid(a) - grid(b)).abs()
	return offset.x + offset.y


static func neighbors(cell: int) -> Array[int]:
	var adjacent: Array[int] = []
	for candidate in [cell - COLUMNS, cell - 1, cell + 1, cell + COLUMNS]:
		if candidate >= 0 and candidate < COLUMNS * ROWS and distance(cell, candidate) == 1:
			adjacent.append(candidate)
	return adjacent


func reach(start: int, budget: int, blocker: int = -1, parents: Dictionary = {}, other: int = -1,
		occupied: Array = []) -> Dictionary:
	var walked := {start: 0}
	var queue: Array[int] = [start]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		var steps: int = walked[cell]
		if steps >= budget:
			continue
		for candidate in neighbors(cell):
			if candidate != blocker and candidate != other and candidate not in rocks and candidate not in occupied and not walked.has(candidate):
				walked[candidate] = steps + 1
				parents[candidate] = cell
				queue.append(candidate)
	walked.erase(start)
	return walked


func occupied_allies_excluded() -> Array:
	var list: Array = []
	if live_ally_hound() >= 0:
		list.append(ally_hound_cell)
	return list


func move_targets() -> Array:
	return [] if not result.is_empty() else reach(hero, movement_range(), wolf, {}, live_hound(), occupied_allies_excluded()).keys()


func movement_range() -> int:
	return MOVE_RANGE + steps_bonus + int(has_ready_relic("reed_boots"))


func can_quick_step(target: int) -> bool:
	return allow_quick_step and not step_used and result.is_empty() and distance(hero, target) == 1 and target in move_targets()


func can_extend_veil() -> bool:
	return build_family == "veil" and steps_bonus == 1


func scale_veil_cost() -> int:
	return Gu.SCALE_VEIL_COST - int(can_extend_veil())


func live_hound() -> int:
	return hound_cell if hound_hp > 0 else -1


func live_ally_hound() -> int:
	return ally_hound_cell if ally_hound_hp > 0 else -1


func attack_cell(target: int = -1) -> int:
	return wolf if tactic not in ["nodo", "kennel_boss"] or target == -1 else target


func attack_range_bonus() -> int:
	return 1 if has_relic("crane_crest") else 0


func shot_blocker(target: int) -> int:
	var other := wolf if target == live_hound() else live_hound()
	return ray_blocker(hero, target, other)


func ray_blocker(from: int, to: int, other: int = -1) -> int:
	var point := grid(from)
	var end := grid(to)
	var delta := end - point
	var step := delta.sign()
	var span := delta.abs()
	var crossed := Vector2i.ZERO
	while point != end:
		var decision := (2 * crossed.x + 1) * span.y - (2 * crossed.y + 1) * span.x
		if decision <= 0:
			point.x += step.x
			crossed.x += 1
		if decision >= 0:
			point.y += step.y
			crossed.y += 1
		var cell := point.y * COLUMNS + point.x
		if point != end and (cell in rocks or cell == other):
			return cell
	return -1


func forecast() -> void:
	var gap := distance(hero, wolf)
	var ranged := tactic in ["storm", "ford", "ambush", "tin_guardian", "bao_volcano"]
	var enraged := enraged_phase()
	var heavy_turn := (turn - 1) % 2 == 0 or enraged
	if recovering:
		var name := "Hở lôi giáp" if tactic == "thunder_boss" else "Hồi thế"
		if tactic == "marsh":
			name = "Hở hàm"
		elif pulse_open:
			name = "Hở mạch"
		elif tactic == "tin_guardian":
			name = "Thu hạc lộ sơ hở"
		elif tactic == "bao_volcano":
			name = "Tán hỏa"
		intent = {"kind": "recover", "name": name, "cells": [], "damage": 0}
	elif tactic == "thunder_boss" and gap <= 5:
		forecast_thunder()
	elif tactic == "marsh":
		forecast_marsh(gap)
	elif tactic == "wind_pass":
		forecast_wind_pass(gap)
	elif tactic == "seal_altar":
		forecast_altar(gap)
	elif tactic == "pulse_boss":
		forecast_pulse()
	elif tactic == "armored_hound":
		forecast_hound(gap)
	elif tactic in ["nodo", "kennel_boss"]:
		forecast_nodo(gap)
	elif tactic == "tin_guardian":
		forecast_tin_guardian(gap)
	elif tactic == "bao_volcano":
		forecast_bao_volcano(gap)
	elif tactic == "kennel":
		if gap == 1:
			intent = {"kind": "strike", "name": "Chó hoang táp", "cells": [hero], "damage": bite_damage}
		else:
			intent = {"kind": "advance", "name": "Chó hoang áp sát", "cells": [], "damage": 0}
	elif tactic == "ford" and heavy_turn and heavy_count % 2 == 0:
		intent = {"kind": "flood", "name": "Dẫn lôi qua nước", "cells": water, "damage": heavy_damage, "pattern": "water"}
	elif tactic == "ambush" and heavy_turn and heavy_count % 2 == 1:
		intent = {"kind": "fall", "name": "Đá rơi", "cells": cracks, "damage": heavy_damage + 3, "pattern": "rubble"}
	elif ranged and heavy_turn and gap <= (5 if tactic == "ambush" else Gu.MOON_EDGE_RANGE) and ray_blocker(wolf, hero) < 0:
		if tactic == "ambush":
			intent = {"kind": "ambush", "name": "Vồ phục kích", "cells": cells_around_hero(), "damage": heavy_damage}
		else:
			intent = {"kind": "shot", "name": "Hồ quang", "cells": [hero], "damage": heavy_damage, "pattern": "bolt"}
	elif not ranged and heavy_turn and gap <= 5:
		var is_charge := (tactic in ["elite", "den"] and heavy_count % 2 == 1) or (
			tactic == "king" and (heavy_count % 2 == 0) == enraged)
		if is_charge:
			var cells: Array[int] = []
			var row := grid(hero).y
			for column in range(COLUMNS):
				var cell := row * COLUMNS + column
				if cell not in rocks:
					cells.append(cell)
			intent = {"kind": "heavy", "name": "Quét hành lang" if tactic == "king" else "Lao xuyên hàng",
				"cells": cells, "damage": heavy_damage, "pattern": "row", "row": row,
				"direction": 1 if grid(wolf).x <= grid(hero).x else -1}
			return
		intent = {"kind": "heavy", "name": heavy_name, "cells": cells_around_hero(), "damage": heavy_damage}
	elif gap == 1:
		intent = {"kind": "strike", "name": "Cắn xé", "cells": [hero], "damage": bite_damage}
	else:
		intent = {"kind": "advance", "name": "Áp sát", "cells": [], "damage": 0}


func enraged_phase() -> bool:
	return tactic == "king" and wolf_hp * 2 < wolf_max


func forecast_tin_guardian(gap: int) -> void:
	if turn % 3 == 1:
		var cells: Array[int] = []
		var row := grid(hero).y
		for col in range(COLUMNS):
			var c := row * COLUMNS + col
			if c not in rocks:
				cells.append(c)
		intent = {"kind": "heavy", "name": "Tín Hạc Trảm Hàng", "cells": cells,
			"damage": heavy_damage, "pattern": "row", "row": row,
			"direction": 1 if grid(wolf).x <= grid(hero).x else -1}
	elif gap <= 5 and ray_blocker(wolf, hero) < 0:
		intent = {"kind": "shot", "name": "Phi Hạc Phóng Tiễn", "cells": [hero], "damage": heavy_damage - 2, "pattern": "bolt"}
	elif gap == 1:
		intent = {"kind": "strike", "name": "Chưởng kích", "cells": [hero], "damage": bite_damage}
	else:
		intent = {"kind": "advance", "name": "Hộ pháp áp sát", "cells": [], "damage": 0}


func forecast_bao_volcano(gap: int) -> void:
	if turn % 3 == 1 and not cracks.is_empty():
		var cells: Array[int] = []
		for c in cracks:
			if c not in rocks:
				cells.append(int(c))
				for n in neighbors(int(c)):
					if n not in rocks and n not in cells and distance(hero, n) <= 2:
						cells.append(n)
		if hero not in cells and distance(hero, wolf) <= 4:
			cells.append(hero)
		intent = {"kind": "fall", "name": heavy_name, "cells": cells, "damage": heavy_damage, "pattern": "rubble"}
	elif gap <= 3:
		intent = {"kind": "ambush", "name": "Bạo Hỏa Vồ", "cells": cells_around_hero(), "damage": heavy_damage}
	else:
		intent = {"kind": "advance", "name": "Thú lửa áp sát", "cells": [], "damage": 0}


func forecast_pulse() -> void:
	var enraged := wolf_hp * 2 <= wolf_max
	var radius := 3 if enraged else 2
	var inner := heavy_count % 2 == 0
	var cells: Array[int] = []
	for cell in range(COLUMNS * ROWS):
		if cell not in rocks and (distance(cell, wolf) <= radius) == inner:
			cells.append(cell)
	intent = {"kind": "core_wave", "pattern": "core_wave", "name": heavy_name if inner else "Ngoại Chấn",
		"cells": cells, "damage": heavy_damage + (PULSE_ENRAGE_DAMAGE if enraged else 0),
		"inner": inner, "radius": radius}


func forecast_hound(gap: int) -> void:
	if turn % 3 == 1:
		var origin := grid(wolf)
		var direction := signi(grid(hero).x - origin.x)
		if direction != 0:
			hound_facing = direction
		var cells: Array[int] = []
		var column := origin.x + hound_facing
		while column >= 0 and column < COLUMNS:
			var cell := origin.y * COLUMNS + column
			if cell in rocks:
				break
			cells.append(cell)
			column += hound_facing
		if not cells.is_empty():
			intent = {"kind": "heavy", "name": heavy_name, "cells": cells,
				"damage": heavy_damage, "pattern": "hound_rush"}
			return
	if gap == 1:
		intent = {"kind": "strike", "name": "Cắn xé", "cells": [hero], "damage": bite_damage}
	else:
		intent = {"kind": "advance", "name": "Áp sát", "cells": [], "damage": 0}


func forecast_nodo(gap: int) -> void:
	if live_hound() >= 0 and ordered_cell >= 0:
		if distance(hound_cell, ordered_cell) <= NODO_HOUND_RANGE and ray_blocker(hound_cell, ordered_cell, wolf) < 0:
			intent = {"kind": "nodo_hound", "name": "Khuyển thú vồ", "cells": [ordered_cell],
				"damage": heavy_damage, "pattern": "hound_rush"}
		else:
			intent = {"kind": "nodo_hound_advance", "name": "Khuyển thú áp sát", "cells": [],
				"damage": 0, "destination": enemy_step(hound_cell, 1, wolf)}
	elif live_hound() >= 0 and (turn - 1) % 3 == 0:
		intent = {"kind": "nodo_command", "name": "Ra lệnh khuyển thú", "cells": [], "damage": 0}
	elif gap == 1:
		intent = {"kind": "strike", "name": "Đánh tay không", "cells": [hero], "damage": bite_damage}
	elif gap <= Gu.MOON_EDGE_RANGE and ray_blocker(wolf, hero, live_hound()) < 0:
		intent = {"kind": "nodo_shot", "name": "Phóng Cổ công kích", "cells": [hero], "damage": bite_damage, "pattern": "bolt"}
	else:
		intent = {"kind": "advance", "name": "Cổ sư áp sát", "cells": [], "damage": 0}


func hound_guards(from: int) -> bool:
	return tactic == "armored_hound" and signi(grid(from).x - grid(wolf).x) == hound_facing


func forecast_altar(gap: int) -> void:
	if turn % 3 == 1:
		var cells: Array[int] = []
		var center := grid(hero)
		for cell in range(COLUMNS * ROWS):
			var offset := (grid(cell) - center).abs()
			if offset.x <= 1 and offset.y <= 1 and cell not in rocks:
				cells.append(cell)
		intent = {"kind": "seal_burst", "name": heavy_name, "cells": cells, "damage": heavy_damage, "pattern": "seal_burst"}
	elif gap == 1:
		intent = {"kind": "strike", "name": "Cắn xé", "cells": [hero], "damage": bite_damage}
	else:
		intent = {"kind": "advance", "name": "Áp sát", "cells": [], "damage": 0}


func forecast_thunder() -> void:
	var cross := wolf_hp * 2 <= wolf_max
	var target := grid(hero)
	var cells: Array[int] = []
	for cell in range(COLUMNS * ROWS):
		var point := grid(cell)
		if cell not in rocks and (point.y == target.y or (cross and point.x == target.x)):
			cells.append(cell)
	intent = {"kind": "thunder", "name": "Lôi chữ thập" if cross else heavy_name,
		"cells": cells, "damage": heavy_damage + (THUNDER_CROSS_BONUS if cross else 0),
		"pattern": "thunder", "cross": cross}


func forecast_marsh(gap: int) -> void:
	if turn % 3 == 1:
		@warning_ignore("integer_division")
		var left := ((turn - 1) / 3) % 2 == 0
		var cells := water.filter(func(cell: int) -> bool: return (grid(cell).x < COLUMNS / 2.0) == left)
		intent = {"kind": "poison", "name": heavy_name, "cells": cells, "damage": heavy_damage, "pattern": "poison"}
	elif turn % 3 == 2 and gap <= 4 and ray_blocker(wolf, hero) < 0:
		intent = {"kind": "ambush", "name": "Táp độc", "cells": [hero], "damage": MARSH_LUNGE_DAMAGE}
	elif gap == 1:
		intent = {"kind": "strike", "name": "Cắn xé", "cells": [hero], "damage": bite_damage}
	else:
		intent = {"kind": "advance", "name": "Áp sát", "cells": [], "damage": 0}


func forecast_wind_pass(gap: int) -> void:
	if turn % 3 == 1:
		@warning_ignore("integer_division")
		var from_west := ((turn - 1) / 3) % 2 == 0
		var cells: Array[int] = []
		for row in range(ROWS):
			for step in range(COLUMNS):
				var column := step if from_west else COLUMNS - 1 - step
				var cell := row * COLUMNS + column
				if cell in rocks:
					break
				cells.append(cell)
		intent = {"kind": "wind", "pattern": "wind", "name": heavy_name, "cells": cells,
			"damage": heavy_damage, "direction": 1 if from_west else -1}
	elif turn % 3 == 2 and gap <= 4 and ray_blocker(wolf, hero) < 0:
		intent = {"kind": "ambush", "name": "Vồ qua gió", "cells": [hero], "damage": heavy_damage - 2}
	elif gap == 1:
		intent = {"kind": "strike", "name": "Cắn xé", "cells": [hero], "damage": bite_damage}
	else:
		intent = {"kind": "advance", "name": "Áp sát", "cells": [], "damage": 0}


func cells_around_hero() -> Array[int]:
	var cells: Array[int] = [hero]
	for cell in neighbors(hero):
		if cell not in rocks:
			cells.append(cell)
	return cells


func uses_cover() -> bool:
	return tactic in ["ravine", "storm", "ford", "ambush", "den", "thunder_boss", "marsh", "wind_pass", "seal_altar", "pulse_boss", "armored_hound", "nodo", "kennel", "tin_guardian", "bao_volcano", "kennel_boss"]


func aim_can_be_lost() -> bool:
	return intent.kind in ["shot", "ambush", "strike", "nodo_shot"]


func white_jade_absorb() -> int:
	return Gu.WHITE_JADE_REVISED_ABSORB if revised_ward else Gu.WHITE_JADE_ABSORB


func white_jade_cost() -> int:
	return Gu.WHITE_JADE_COST - int(revised_ward and can_upgrade_ward())


func can_upgrade_ward() -> bool:
	return (build_family == "ward" or has_gu("white_jade")) and jade_turns > 0 and ward_strength == JADE_ABSORB


func counter_bonus() -> int:
	return Gu.REVISED_COUNTER_BONUS if revised_ward else Gu.WARD_COUNTER_BONUS


func shot_unavailable(action: String, cost: int, attack_range: int, target: int) -> String:
	if qi < cost:
		return "Cần %d chân nguyên để phóng %s." % [cost, Gu.gu_name(action)]
	var effective_range := attack_range + attack_range_bonus()
	if distance(hero, target) > effective_range:
		return "Đối thủ ở ngoài tầm %d ô." % effective_range
	if action == "exploding_egg":
		if distance(hero, target) < 2:
			return "Bạo Trứng Cổ cần ném cách tối thiểu 2 ô."
		return ""
	if uses_cover():
		var cover := shot_blocker(target)
		if cover >= 0 and (cover == live_hound() or cover == wolf):
			return "Đối thủ ở %s chắn đường phóng." % cell_name(cover)
		if cover >= 0:
			return "Vách đá ở %s chặn %s." % [cell_name(cover), Gu.gu_name(action)]
	return ""


func unavailable(action: String, target: int = -1) -> String:
	if not result.is_empty():
		return "Trận đấu đã kết thúc."
	if action == "bind_hound":
		if tactic != "kennel":
			return "Không phải trận thu phục chó hoang."
		if target not in [-1, wolf]:
			return "Chọn đúng ô của chó hoang."
		if qi < BIND_COST:
			return "Cần %d chân nguyên để thôi động Ngự Khuyển." % BIND_COST
		if distance(hero, wolf) > BIND_RANGE:
			return "Chó hoang ở ngoài tầm %d ô." % BIND_RANGE
		var cover := ray_blocker(hero, wolf)
		return "Tảng đá ở %s chắn đường thu phục." % cell_name(cover) if cover >= 0 else ""
	if tactic == "kennel" and action not in ["move", "guard", "dog_control"]:
		return "Dùng Ngự Khuyển Cổ hoặc di chuyển để tiếp cận."
	var aim := attack_cell(target)
	if action in ["strike", "moon", "moon_edge", "moon_link", "exploding_egg"] and aim != wolf and (aim < 0 or aim != live_hound()):
		return "Chọn một đối thủ còn trên sân."
	match action:
		"move":
			if move_targets().is_empty():
				return "Không còn ô di chuyển."
		"strike":
			if distance(hero, aim) != 1:
				return "Tay không cần đứng kề đối thủ."
		"moon":
			if not has_gu("moon"):
				return "Nguyệt Quang Cổ chưa được trang bị."
			return shot_unavailable(action, MOON_COST, MOON_RANGE, aim)
		"moon_edge":
			if not has_gu("moon_edge"):
				return "Nguyệt Mang Cổ chưa được trang bị."
			return shot_unavailable(action, Gu.MOON_EDGE_COST, Gu.MOON_EDGE_RANGE, aim)
		"moon_link":
			if not moon_link_equipped:
				return "Cần mang Nguyệt Mang và sát chiêu Liên Nguyệt."
			if moon_link_used:
				return "Liên Nguyệt đã dùng trong trận này."
			return shot_unavailable(action, Gu.MOON_LINK_COST, Gu.MOON_LINK_RANGE, aim)
		"exploding_egg":
			if not has_gu("exploding_egg"):
				return "Bạo Trứng Cổ chưa được trang bị."
			return shot_unavailable(action, Gu.EGG_COST, Gu.EGG_RANGE, aim)
		"guard":
			pass
		"jade_skin":
			if not has_gu("jade_skin"):
				return "Ngọc Bì Cổ chưa được trang bị."
			if jade_turns > 0:
				return "Lớp ngọc vẫn còn hiệu lực."
			if qi < JADE_COST:
				return "Cần %d chân nguyên để dùng Ngọc Bì Cổ." % JADE_COST
		"white_jade":
			if not has_gu("white_jade"):
				return "Bạch Ngọc Cổ chưa được trang bị."
			if jade_turns > 0 and (ward_strength >= white_jade_absorb() or white_light_hits > 0):
				return "Lớp phòng hộ vẫn còn hiệu lực."
			if qi < white_jade_cost():
				return "Cần %d chân nguyên để dùng Bạch Ngọc Cổ." % white_jade_cost()
		"white_light":
			if not white_light_equipped:
				return "Cần mang Bạch Ngọc và sát chiêu Bạch Quang Hộ Thể."
			if white_light_used:
				return "Bạch Quang Hộ Thể đã dùng trong trận này."
			if jade_turns > 0:
				return "Chờ lớp phòng hộ hiện tại tan."
			if qi < Gu.WHITE_LIGHT_COST:
				return "Cần %d chân nguyên để mở Bạch Quang Hộ Thể." % Gu.WHITE_LIGHT_COST
		"brew":
			if not has_gu("brew"):
				return "Tửu Trùng chưa được trang bị."
			if brew_left <= 0:
				return "Tửu Trùng đã dùng hết lượt trong trận."
			if qi >= max_qi:
				return "Chân nguyên đang đầy."
		"four_flavors":
			if not has_gu("four_flavors"):
				return "Tứ Vị Tửu Trùng chưa được trang bị."
			if strong_strikes > 0:
				return "Cú Tay không vẫn đang được cường hóa."
			if qi < Gu.FOUR_FLAVORS_COST:
				return "Cần %d chân nguyên để dùng Tứ Vị Tửu Trùng." % Gu.FOUR_FLAVORS_COST
		"stone_veil":
			if not has_gu("stone_veil"):
				return "Ẩn Thạch Cổ chưa được trang bị."
			if steps_bonus > 0:
				return "Bước ẩn đang được chuẩn bị."
			if qi < Gu.STONE_VEIL_COST:
				return "Cần %d chân nguyên để dùng Ẩn Thạch Cổ." % Gu.STONE_VEIL_COST
		"scale_veil":
			if not has_gu("scale_veil"):
				return "Ẩn Lân Cổ chưa được trang bị."
			if veil_turns > 0:
				return "Ẩn Lân vẫn còn hiệu lực."
			if qi < scale_veil_cost():
				return "Cần %d chân nguyên để dùng Ẩn Lân Cổ." % scale_veil_cost()
		"dog_control":
			if not has_gu("dog_control"):
				return "Ngự Khuyển Cổ chưa được trang bị."
			if qi < Gu.DOG_CONTROL_COST:
				return "Cần %d chân nguyên để thôi động Ngự Khuyển." % Gu.DOG_CONTROL_COST
			if live_ally_hound() < 0 and pick_open_neighbor(hero) < 0:
				return "Không có ô trống bên cạnh để gọi Khuyển thú."
		"vital_leaf":
			if leaves <= 0:
				return "Đã hết Sinh Cơ Diệp."
			if hp >= MAX_HP:
				return "Sinh lực đang đầy."
		_:
			return "Hành động không hợp lệ."
	return ""


func enemy_step(start: int, speed: int, other: int = -1) -> int:
	var distances := reach(hero, COLUMNS * ROWS, other)
	var destination := start
	var best: int = distances.get(start, 1000)
	for cell in reach(start, speed, hero, {}, other):
		var steps: int = distances.get(cell, 1000)
		if steps < best:
			best = steps
			destination = cell
	return destination


func preview_action(action: String, target: int = -1) -> Dictionary:
	var error := unavailable(action, target)
	if not error.is_empty():
		return {"error": error}
	var steps := 0
	var path: Array[int] = []
	if action == "move":
		var parents := {}
		steps = reach(hero, movement_range(), wolf, parents, live_hound(), occupied_allies_excluded()).get(target, 0)
		if steps == 0:
			return {"error": "Chọn ô có ký hiệu chỉ đường để di chuyển."}
		var cell := target
		while cell != hero:
			path.push_front(cell)
			cell = parents[cell]

	var ready_map: Dictionary = relic_ready_map.duplicate()
	var position_after := target if action == "move" else hero
	var is_quick := action == "move" and can_quick_step(target)
	var dealt := 0
	var splash_dealt := 0
	var qi_after := qi
	var healed := 0
	var ward := jade_turns
	var protection := ward_strength
	var light_hits := white_light_hits
	var attack := action in ["strike", "moon", "moon_edge", "moon_link", "exploding_egg"]
	var aim := attack_cell(target) if attack else wolf
	var hits_hound := attack and aim != wolf
	var defender_hp := hound_hp if hits_hound else wolf_hp
	var mark := hound_mark if hits_hound else moon_mark
	var counter := counter_ready
	var brew_setup := brew_ready
	var boosted := strong_strikes
	var extra_steps := steps_bonus
	var concealment := veil_turns
	var set_trigger := false
	var relic_qi := 0
	var next_seal_turns := seal_turns if is_quick else maxi(0, seal_turns - 1)
	match action:
		"move":
			extra_steps = 0
			if target in runes:
				next_seal_turns = ALTAR_BREAK_TURNS
			if not is_quick and has_ready_relic("reed_boots"):
				spend_relic(ready_map, "reed_boots")
			if has_ready_relic("wind_seal") and hero in intent.cells and target not in intent.cells:
				var gained := mini(Goods.WIND_SEAL_QI, max_qi - qi_after)
				if gained > 0:
					relic_qi += gained
					qi_after += gained
					spend_relic(ready_map, "wind_seal")
		"strike":
			set_trigger = counter_ready or boosted > 0
			var bonus := counter_bonus() if counter_ready else Gu.BREW_STRIKE_BONUS if boosted > 0 else 0
			dealt = STRIKE_DAMAGE + strike_bonus + bonus
			boosted = maxi(0, boosted - 1)
			counter = false
			qi_after = mini(max_qi, qi + 1)
			if has_gu("moon_edge"):
				mark = true
		"moon":
			dealt = moon_damage
			qi_after = qi - MOON_COST
			mark = build_family == "lunar" or has_gu("moon_edge")
		"moon_edge":
			set_trigger = mark
			dealt = Gu.MOON_EDGE_DAMAGE + (Gu.MOON_MARK_BONUS if set_trigger else 0)
			qi_after = qi - Gu.MOON_EDGE_COST
			mark = false
		"moon_link":
			dealt = Gu.MOON_LINK_DAMAGE
			qi_after -= Gu.MOON_LINK_COST
		"exploding_egg":
			dealt = Gu.EGG_CENTER_DAMAGE
			qi_after -= Gu.EGG_COST
			var other_cell := wolf if hits_hound else live_hound()
			if other_cell >= 0 and distance(aim, other_cell) == 1:
				splash_dealt = Gu.EGG_SPLASH_DAMAGE
		"bind_hound":
			qi_after -= BIND_COST
		"dog_control":
			qi_after -= Gu.DOG_CONTROL_COST
		"guard":
			qi_after = mini(max_qi, qi + GUARD_QI)
		"jade_skin":
			qi_after -= JADE_COST
			ward = JADE_TURNS
			protection = JADE_ABSORB
		"white_jade":
			set_trigger = can_upgrade_ward()
			qi_after -= white_jade_cost()
			ward = Gu.WHITE_JADE_TURNS
			protection = white_jade_absorb() + (Gu.WHITE_JADE_BONUS if set_trigger else 0)
		"white_light":
			qi_after -= Gu.WHITE_LIGHT_COST
			ward = Gu.WHITE_LIGHT_TURNS
			protection = Gu.WHITE_LIGHT_ABSORB
			light_hits = Gu.WHITE_LIGHT_HITS
		"brew":
			qi_after = mini(max_qi, qi + Gu.BREW_QI)
			brew_setup = build_family == "brew" or has_gu("four_flavors")
		"four_flavors":
			set_trigger = brew_ready
			qi_after -= Gu.FOUR_FLAVORS_COST
			boosted = 2 if set_trigger else 1
			brew_setup = false
		"stone_veil":
			extra_steps = 1
			qi_after -= Gu.STONE_VEIL_COST
		"scale_veil":
			concealment = Gu.SCALE_VEIL_TURNS
			qi_after -= scale_veil_cost()
			set_trigger = can_extend_veil()
			if set_trigger:
				extra_steps = 2
		"vital_leaf":
			healed = mini(LEAF_HEAL, MAX_HP - hp)

	var armor_block := 0
	if action != "exploding_egg":
		if tactic == "seal_altar" and seal_turns == 0:
			armor_block = mini(dealt, ALTAR_ARMOR)
		elif hound_guards(hero):
			armor_block = mini(dealt, HOUND_FRONT_ARMOR)
	dealt = mini(defender_hp, dealt - armor_block)

	var exposed_damage := 0
	if recovering and dealt > 0:
		if tactic == "thunder_boss":
			exposed_damage = mini(THUNDER_OPEN_BONUS, defender_hp - dealt)
		elif tactic == "marsh" and action == "strike":
			exposed_damage = mini(MARSH_JAW_BONUS, defender_hp - dealt)
		elif pulse_open:
			exposed_damage = mini(PULSE_OPEN_BONUS, defender_hp - dealt)
	if tactic == "seal_altar" and seal_turns > 0 and action == "strike":
		exposed_damage = mini(ALTAR_OPEN_STRIKE, defender_hp - dealt)
	elif tactic == "armored_hound" and action == "strike" and not hound_guards(hero):
		exposed_damage = mini(HOUND_FLANK_STRIKE, defender_hp - dealt)
	dealt += exposed_damage

	var relic_damage := 0
	if has_ready_relic("elite_fang") and dealt > 0:
		var fang := mini(Goods.FANG_BONUS, defender_hp - dealt)
		if fang > 0:
			relic_damage += fang
			dealt += fang
			spend_relic(ready_map, "elite_fang")
	if action in ["moon", "moon_edge", "moon_link", "exploding_egg"] and has_ready_relic("blast_crest") and dealt > 0:
		var blast := mini(Goods.BLAST_CREST_BONUS, defender_hp - dealt)
		if blast > 0:
			relic_damage += blast
			dealt += blast
			spend_relic(ready_map, "blast_crest")

	if action in ["moon", "moon_edge", "moon_link", "exploding_egg"] and has_ready_relic("crane_crest") and qi_after < qi:
		var refund := mini(1, qi - qi_after)
		if refund > 0:
			relic_qi += refund
			qi_after += refund
			spend_relic(ready_map, "crane_crest")
	if has_ready_relic("pulse_pearl") and qi_after < qi:
		var refund := mini(Goods.PULSE_PEARL_QI, qi - qi_after)
		if refund > 0:
			relic_qi += refund
			qi_after += refund
			spend_relic(ready_map, "pulse_pearl")

	var receives := 0
	var absorbed := 0
	var relic_block := 0
	var ends_fight := action == "bind_hound" or (dealt >= defender_hp and not hits_hound) or (hits_hound and splash_dealt >= wolf_hp)
	var interrupts: bool = intent.kind == "nodo_command" and dealt > 0 and not hits_hound
	var stops_hound := hits_hound and dealt >= defender_hp
	var hit: bool = (not is_quick) and (not ends_fight) and (not (stops_hound and intent.kind == "nodo_hound")) and (position_after in intent.cells)
	var evaded := hit and concealment > 0 and aim_can_be_lost()
	if evaded:
		concealment = 0
	elif hit:
		var damage: int = intent.damage
		if action == "guard":
			damage = ceili(damage * (1.0 - GUARD_REDUCTION))
		if ward > 0:
			absorbed = mini(protection, damage)
			if light_hits > 0:
				light_hits -= 1
				if light_hits == 0:
					ward = 0
			else:
				ward = 0
				if absorbed > 0 and (build_family == "ward" or has_gu("white_jade")) and protection >= white_jade_absorb():
					counter = true
		if has_ready_relic("jade_token") and damage > absorbed:
			var tok := mini(Goods.TOKEN_BLOCK, damage - absorbed)
			relic_block += tok
			spend_relic(ready_map, "jade_token")
		if has_ready_relic("iron_hide") and action == "guard" and damage > absorbed + relic_block:
			var hide := mini(Goods.IRON_HIDE_BLOCK, damage - absorbed - relic_block)
			relic_block += hide
			spend_relic(ready_map, "iron_hide")
		receives = mini(hp + healed, damage - absorbed - relic_block)

	var qi_drained := int((not is_quick) and receives > 0 and intent.kind == "poison" and qi_after > 0)
	qi_after -= qi_drained
	var ward_left := ward if is_quick else (maxi(0, ward - 1) if not ends_fight else 0)
	var veil_left := concealment if is_quick else maxi(0, concealment - 1)
	var ready_any := not ready_map.values().filter(func(v): return bool(v)).is_empty()
	return {
		"dealt": dealt,
		"splash_dealt": splash_dealt,
		"receives": receives,
		"qi": qi_after,
		"steps": steps,
		"path": path,
		"free_step": is_quick,
		"quick_step": is_quick,
		"healed": healed,
		"absorbed": absorbed,
		"jade_turns": ward_left,
		"white_light_hits": light_hits if ward_left > 0 else 0,
		"target_cell": aim,
		"hits_hound": hits_hound,
		"interrupts": interrupts,
		"stops_hound": stops_hound,
		"ward_strength": protection,
		"moon_mark": mark and dealt < defender_hp,
		"set_trigger": set_trigger,
		"counter_ready": counter and not ends_fight,
		"brew_ready": brew_setup,
		"strong_strikes": boosted,
		"steps_bonus": extra_steps,
		"veil_turns": veil_left,
		"evaded": evaded,
		"relic_ready": ready_any,
		"relic_ready_map": ready_map,
		"relic_block": relic_block,
		"relic_damage": relic_damage,
		"exposed_damage": exposed_damage,
		"qi_drained": qi_drained,
		"relic_qi": relic_qi,
		"armor_block": armor_block,
		"seal_turns": next_seal_turns,
	}


func take_turn(action: String, target: int = -1) -> Dictionary:
	var preview := preview_action(action, target)
	if preview.has("error"):
		return preview

	var is_quick := bool(preview.get("quick_step", false))
	var exchange := {
		"action": action,
		"hero_from": hero,
		"wolf_from": wolf,
		"wolf_damage": 0,
		"hound_damage": 0,
		"hero_damage": 0,
		"target_cell": preview.target_cell,
		"reaction": "",
		"quick_step": is_quick,
		"notes": [],
		"ally_events": [],
		"hero_path": preview.path,
		"healed": preview.healed,
		"absorbed": preview.absorbed,
		"enemy_intent": intent,
		"set_trigger": preview.set_trigger,
		"evaded": preview.evaded,
	}
	var notes: Array = exchange.notes
	var previous_qi := qi
	qi = preview.qi
	seal_turns = preview.seal_turns
	var action_qi: int = qi + preview.qi_drained
	if intent.kind == "core_wave" and action == "move" and hero in intent.cells and target not in intent.cells:
		pulse_open = true
	elif not is_quick:
		pulse_open = false
	jade_turns = preview.jade_turns
	white_light_hits = preview.white_light_hits
	ward_strength = preview.ward_strength if jade_turns > 0 else 0
	var had_mark := hound_mark if preview.hits_hound else moon_mark
	if preview.hits_hound:
		hound_mark = preview.moon_mark
	else:
		moon_mark = preview.moon_mark
	var had_counter := counter_ready
	counter_ready = preview.counter_ready
	brew_ready = preview.brew_ready
	strong_strikes = preview.strong_strikes
	steps_bonus = preview.steps_bonus
	veil_turns = preview.veil_turns
	var had_reed_ready := has_ready_relic("reed_boots")
	relic_ready_map = preview.relic_ready_map.duplicate()
	relic_ready = preview.relic_ready

	if is_quick:
		hero = target
		step_used = true
		notes.append("Bước nhẹ đến %s · Còn lượt hành động." % cell_name(hero))
		if target in runes:
			notes.append("Ấn đá vô hiệu Thạch Giáp trong %d lượt." % seal_turns)
		if preview.relic_qi > 0:
			notes.append("Ấn Dẫn Phong hồi %d chân nguyên." % preview.relic_qi)
		return exchange

	match action:
		"move":
			hero = target
			notes.append("Bạn di chuyển đến %s." % cell_name(hero))
			if target in runes:
				notes.append("Ấn đá vô hiệu Thạch Giáp trong %d lượt kế tiếp." % seal_turns)
			if preview.relic_qi > 0:
				notes.append("Ấn Dẫn Phong hồi %d chân nguyên." % preview.relic_qi)
			elif had_reed_ready and not has_ready_relic("reed_boots"):
				notes.append("Giày Cỏ Lau đã hỗ trợ bước đầu.")
		"strike", "moon", "moon_edge", "moon_link", "exploding_egg":
			if action == "moon_link":
				moon_link_used = true
			var damage: int = preview.dealt
			if preview.hits_hound:
				hound_hp = maxi(0, hound_hp - damage)
				exchange.hound_damage = damage
			else:
				wolf_hp = maxi(0, wolf_hp - damage)
				exchange.wolf_damage = damage
			if preview.splash_dealt > 0:
				var splash := int(preview.splash_dealt)
				if preview.hits_hound:
					wolf_hp = maxi(0, wolf_hp - splash)
					exchange.wolf_damage += splash
				else:
					hound_hp = maxi(0, hound_hp - splash)
					exchange.hound_damage += splash
				notes.append("Vụ nổ lan gây thêm %d sát thương!" % splash)
			var name: String = Gu.gu_name(action) if Gu.GU.has(action) else "Tay không"
			if tactic in ["nodo", "kennel_boss"]:
				var recipient := "khuyển thú địch" if preview.hits_hound else "chủ tướng"
				notes.append("%s gây %d sát thương lên %s." % [name, damage, recipient])
			else:
				notes.append("%s gây %d sát thương." % [name, damage])
			if preview.armor_block > 0:
				notes.append("Thạch Giáp chặn %d sát thương." % preview.armor_block)
			if preview.exposed_damage > 0:
				var opening_name: String = intent.name
				if tactic == "seal_altar":
					opening_name = "Vỡ Thạch Giáp"
				elif tactic == "armored_hound":
					opening_name = "Đánh sườn"
				notes.append("%s cộng %d sát thương." % [opening_name, preview.exposed_damage])
			if preview.relic_damage > 0:
				notes.append("Bảo vật cộng thêm %d sát thương." % preview.relic_damage)
			if action == "moon_edge" and preview.set_trigger:
				notes.append("Nguyệt Mang kích phát Nguyệt Ấn.")
			elif action == "strike" and preview.set_trigger:
				notes.append("Bạn dùng thế Phản đòn." if had_counter else "Đòn tay không được tinh nguyên cường hóa.")
			elif preview.moon_mark and not had_mark:
				notes.append("Nguyệt Ấn bám trên đối thủ.")
		"dog_control":
			if live_ally_hound() >= 0:
				ally_hound_hp = mini(ally_hound_max, ally_hound_hp + 12)
				notes.append("Ngự Khuyển tiếp sức cho Khuyển thú (+12 SL).")
			else:
				ally_hound_hp = ally_hound_max
				ally_hound_cell = pick_open_neighbor(hero)
				notes.append("Triệu hồi Khuyển thú đồng hành (%d SL)!" % ally_hound_hp)
		"guard":
			notes.append("Thủ thế · Hồi %d chân nguyên." % (action_qi - previous_qi) if action_qi > previous_qi else "Bạn vào thế thủ.")
		"jade_skin":
			notes.append("Ngọc Bì Cổ tạo một lớp bảo hộ.")
		"white_jade":
			notes.append("Bạch Ngọc tạo lớp chặn %d sát thương." % preview.ward_strength)
		"white_light":
			white_light_used = true
			notes.append("Bạch Quang Hộ Thể chặn tối đa %d sát thương mỗi đòn." % Gu.WHITE_LIGHT_ABSORB)
		"brew":
			brew_left -= 1
			notes.append("Tửu Trùng hồi %d chân nguyên." % (action_qi - previous_qi))
		"four_flavors":
			notes.append("Tứ Vị cường hóa %d cú Tay không." % strong_strikes)
		"stone_veil":
			notes.append("Ẩn Thạch chuẩn bị một bước đi xa.")
		"scale_veil":
			notes.append("Ẩn Lân che thân và y phục.")
			if preview.set_trigger:
				notes.append("Bước ẩn kế tiếp đi tối đa 4 ô.")
		"vital_leaf":
			leaves -= 1
			hp += int(preview.healed)
			notes.append("Sinh Cơ Diệp hồi %d sinh lực." % preview.healed)

	if preview.relic_qi > 0:
		notes.append("Bảo vật hoàn lại %d chân nguyên." % preview.relic_qi)
	if pulse_open:
		notes.append("Né đúng nhịp. Đòn trúng lượt sau cộng %d sát thương." % PULSE_OPEN_BONUS)

	# Allied hound acts after player's main turn if target is still alive
	if live_ally_hound() >= 0 and wolf_hp > 0 and action != "bind_hound":
		var ally_target_cell := live_hound() if live_hound() >= 0 and distance(ally_hound_cell, live_hound()) < distance(ally_hound_cell, wolf) else wolf
		if distance(ally_hound_cell, ally_target_cell) > 1:
			var best_step := ally_hound_cell
			var best_d := distance(ally_hound_cell, ally_target_cell)
			var occupied := [hero, wolf]
			if live_hound() >= 0:
				occupied.append(live_hound())
			for first in neighbors(ally_hound_cell):
				if first in rocks or first in occupied:
					continue
				if distance(first, ally_target_cell) < best_d:
					best_d = distance(first, ally_target_cell)
					best_step = first
				for second in neighbors(first):
					if second in rocks or second in occupied:
						continue
					if distance(second, ally_target_cell) < best_d:
						best_d = distance(second, ally_target_cell)
						best_step = second
			if best_step != ally_hound_cell:
				var from_cell := ally_hound_cell
				ally_hound_cell = best_step
				exchange.ally_events.append({"kind": "move", "from": from_cell, "to": best_step})
		if distance(ally_hound_cell, ally_target_cell) == 1:
			var bite := Gu.ALLY_HOUND_BITE
			if ally_target_cell == live_hound():
				var dmg := mini(hound_hp, bite)
				hound_hp -= dmg
				exchange.hound_damage += dmg
				exchange.ally_events.append({"kind": "bite", "to": ally_target_cell, "damage": dmg})
				notes.append("Khuyển thú của bạn táp %d ST vào chó địch." % dmg)
			elif wolf_hp > 0:
				var dmg := mini(wolf_hp, bite)
				wolf_hp -= dmg
				exchange.wolf_damage += dmg
				exchange.ally_events.append({"kind": "bite", "to": ally_target_cell, "damage": dmg})
				notes.append("Khuyển thú của bạn táp %d ST." % dmg)

	if action == "bind_hound":
		result = VICTORY
		notes.append("Ngự Khuyển đã thu phục chó hoang!")
	elif wolf_hp <= 0:
		result = VICTORY
		notes.append("Đối thủ đã gục.")
	elif preview.stops_hound and intent.kind in ["nodo_command", "nodo_hound", "nodo_hound_advance"]:
		notes.append("Khuyển thú địch đã gục. Lệnh vồ mất hiệu lực.")
	elif intent.kind == "nodo_command":
		if preview.interrupts:
			notes.append("Đòn trúng đối thủ, ngắt lệnh vồ.")
		else:
			ordered_cell = hero
			notes.append("Khuyển thú địch nhắm ô %s." % cell_name(ordered_cell))
	elif intent.kind == "nodo_hound_advance":
		if intent.destination != hound_cell and intent.destination != hero:
			hound_cell = intent.destination
			exchange.reaction = "hound_advance"
			notes.append("Khuyển thú địch áp sát tới %s." % cell_name(hound_cell))
		else:
			notes.append("Khuyển thú địch giữ vị trí.")
	elif intent.kind == "recover":
		notes.append("Đối thủ hồi thế. Bạn có một lượt an toàn.")
	elif intent.kind == "advance":
		wolf = enemy_step(wolf, pace, live_hound())
		if wolf != exchange.wolf_from:
			exchange.reaction = "advance"
			notes.append("Đối thủ áp sát đến %s." % cell_name(wolf))
		else:
			notes.append("Đối thủ giữ vị trí.")
	elif preview.evaded:
		exchange.reaction = "miss"
		notes.append("Ẩn Lân làm đối thủ mất dấu.")
	elif hero in intent.cells:
		var damage: int = preview.receives
		hp -= damage
		exchange.hero_damage = damage
		exchange.reaction = intent.kind
		if action == "guard":
			notes.append("Đỡ %s, còn chịu %d sát thương." % [str(intent.name).to_lower(), damage])
		else:
			notes.append("%s trúng bạn, mất %d sinh lực." % [intent.name, damage])
		if preview.absorbed > 0:
			notes.append("Lớp ngọc chặn %d sát thương." % preview.absorbed)
		if preview.relic_block > 0:
			notes.append("Bảo vật chặn thêm %d sát thương." % preview.relic_block)
		if preview.qi_drained > 0:
			notes.append("Độc rút %d chân nguyên." % preview.qi_drained)
		if counter_ready and (not had_counter or action == "strike"):
			notes.append("Phản đòn đã sẵn sàng.")
		if hp <= 0:
			result = DEFEAT
	else:
		exchange.reaction = "miss"
		notes.append("Bạn đứng ngoài vùng nước nhiễm điện." if intent.kind == "flood" else "Bạn né được %s." % str(intent.name).to_lower())

	if preview.stops_hound and intent.kind not in ["nodo_hound", "nodo_hound_advance", "nodo_command"]:
		notes.append("Khuyển thú địch đã gục.")
	if intent.kind in ["nodo_hound", "nodo_hound_advance"] or not result.is_empty():
		ordered_cell = -1
	if result.is_empty():
		if intent.kind in ["heavy", "shot", "flood", "ambush", "fall", "core_wave"]:
			heavy_count += 1
		recovering = (intent.kind == "heavy" and tactic in ["king", "den", "armored_hound", "tin_guardian"]) or intent.kind in ["shot", "flood", "ambush", "fall", "thunder", "seal_burst", "core_wave"]
		step_used = false
		turn += 1
		forecast()
	else:
		intent = {}
		jade_turns = 0
		white_light_hits = 0
		ward_strength = 0
		moon_mark = false
		hound_mark = false
		counter_ready = false
		brew_ready = false
		strong_strikes = 0
		steps_bonus = 0
		veil_turns = 0
		step_used = false
	return exchange
