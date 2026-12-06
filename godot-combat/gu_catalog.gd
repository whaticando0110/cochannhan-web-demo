extends RefCounted

const GU := {
	"moon": {"name": "Moonlight Gu", "family": "lunar", "rank": 1, "slot": "attack"},
	"small_light": {"name": "Little Light Gu", "family": "lunar", "rank": 1, "slot": "material"},
	"moon_edge": {"name": "Moonglow Gu", "family": "lunar", "rank": 2, "slot": "attack"},
	"moon_link": {"name": "Moon Link", "family": "lunar", "rank": 2, "slot": "killer"},
	"jade_skin": {"name": "Jade Skin Gu", "family": "ward", "rank": 1, "slot": "defense"},
	"white_boar": {"name": "White Boar Gu", "rank": 1, "slot": "material"},
	"dog_control": {"name": "Dog Enslavement Gu", "family": "kennel", "rank": 1, "slot": "support"},
	"white_jade": {"name": "White Jade Gu", "family": "ward", "rank": 2, "slot": "defense"},
	"white_light": {"name": "White Light Ward", "family": "ward", "rank": 2, "slot": "killer"},
	"brew": {"name": "Liquor Worm", "family": "brew", "rank": 1, "slot": "support"},
	"four_flavors": {"name": "Four Flavors Liquor Worm", "family": "brew", "rank": 2, "slot": "support"},
	"stone_veil": {"name": "Stealth Rock Gu", "family": "veil", "rank": 1, "slot": "support"},
	"scale_veil": {"name": "Stealth Scales Gu", "family": "veil", "rank": 2, "slot": "support"},
	"fish_scale": {"name": "Fish Scale Gu", "rank": 1, "slot": "material"},
	"paper_crane": {"name": "Paper Crane Gu", "family": "crane", "rank": 2, "slot": "material"},
	"exploding_egg": {"name": "Exploding Egg Gu", "family": "flame", "rank": 2, "slot": "attack"},
}

const FAMILIES := {
	"lunar": "Moon Path",
	"ward": "Defensive",
	"brew": "Liquor Path",
	"veil": "Stealth",
	"kennel": "Enslavement Path",
	"flame": "Fire Path",
	"crane": "Information Path",
}

const SLOTS := {
	"attack": "Attack",
	"defense": "Defense",
	"support": "Support",
	"killer": "Killer Move",
}

const ATTACK_POOL := ["moon", "moon_edge", "exploding_egg"]
const DEFENSE_POOL := ["jade_skin", "white_jade"]
const SUPPORT_POOL := ["brew", "four_flavors", "stone_veil", "scale_veil", "dog_control"]
const KILLER_POOL := ["moon_link", "white_light"]

# Backward-compatible aliases
const STARTERS := ["moon", "jade_skin", "brew", "stone_veil"]
const RECIPES := ["moon_edge", "white_jade", "four_flavors", "scale_veil"]
const BOOK_ORDER := [
	"moon", "small_light", "moon_edge", "moon_link",
	"jade_skin", "white_boar", "white_jade", "white_light",
	"brew", "four_flavors",
	"stone_veil", "fish_scale", "scale_veil",
	"dog_control", "paper_crane", "exploding_egg",
]

const REFINEMENTS := {
	"moon_edge": {
		"title": "Refine Moonglow Gu",
		"needs": {"moon": 1, "small_light": 1},
		"stones": 2,
		"desc": "Attack 2 · 30 DMG, range 6, triggers Mark (+12).",
	},
	"white_jade": {
		"title": "Refine White Jade Gu",
		"needs": {"jade_skin": 1, "white_boar": 1},
		"stones": 2,
		"desc": "Defense 2 · Block 11 DMG, opens Counter (+10).",
	},
	"four_flavors": {
		"title": "Refine Four Flavors Liquor Worm",
		"needs": {"brew": 1},
		"wine": 1,
		"stones": 2,
		"desc": "Support 2 · Strike +12 DMG (×2 with Liquor).",
	},
	"scale_veil": {
		"title": "Refine Stealth Scales Gu",
		"needs": {"stone_veil": 1, "fish_scale": 1},
		"stones": 2,
		"desc": "Support 2 · Conceal & evade hits (2 turns).",
	},
}

const KILLER_UNLOCKS := {
	"moon_link": {
		"title": "Deduce Killer Move: Moon Link",
		"needs": {"moon_edge": 1, "small_light": 1},
		"stones": 3,
		"desc": "Killer Move · 4 PE, range 5 tiles, 42 DMG.",
	},
	"white_light": {
		"title": "Deduce White Light Ward",
		"needs": {"white_jade": 1, "small_light": 1},
		"stones": 3,
		"desc": "Killer Move · 3 PE, block 9 DMG ×2 hits (3 turns).",
	},
}

const MOON_LINK_COST := 4
const MOON_LINK_RANGE := 5
const MOON_LINK_DAMAGE := 42
const MOON_EDGE_RANGE := 6
const MOON_EDGE_COST := 3
const MOON_EDGE_DAMAGE := 30
const MOON_MARK_BONUS := 12
const WHITE_LIGHT_NAME := "White Light Ward"
const WHITE_LIGHT_COST := 3
const WHITE_LIGHT_ABSORB := 9
const WHITE_LIGHT_HITS := 2
const WHITE_LIGHT_TURNS := 3
const WHITE_JADE_COST := 2
const WHITE_JADE_ABSORB := 8
const WHITE_JADE_BONUS := 4
const WHITE_JADE_TURNS := 3
const WARD_COUNTER_BONUS := 8
const WHITE_JADE_REVISED_ABSORB := 11
const REVISED_COUNTER_BONUS := 10
const BREW_CHARGES := 2
const BREW_QI := 2
const FOUR_FLAVORS_COST := 2
const BREW_STRIKE_BONUS := 12
const STONE_VEIL_COST := 1
const SCALE_VEIL_COST := 2
const SCALE_VEIL_TURNS := 2
const DOG_CONTROL_COST := 1
const ALLY_HOUND_HP := 28
const ALLY_HOUND_BITE := 11
const EGG_COST := 2
const EGG_RANGE := 4
const EGG_CENTER_DAMAGE := 36
const EGG_SPLASH_DAMAGE := 18


static func build_family(recipe: String, starter: String) -> String:
	if not GU.has(recipe) or not GU.has(starter):
		return ""
	var family: String = GU[recipe].get("family", "")
	return family if not family.is_empty() and GU[starter].get("family", "") == family else ""


static func slot_of(id: String) -> String:
	return str(GU.get(id, {}).get("slot", ""))


static func gu_name(id: String) -> String:
	return str(GU.get(id, {}).get("name", id))


static func equip_description(id: String, revised_ward: bool = true) -> String:
	match id:
		"moon":
			return "2 PE · 26 DMG, range 4. Sets Moon Mark or clears path."
		"moon_edge":
			return "%d PE · %d DMG, range %d. Strike sets Moon Mark (+%d DMG)." % [
				MOON_EDGE_COST, MOON_EDGE_DAMAGE, MOON_EDGE_RANGE, MOON_MARK_BONUS]
		"moon_link":
			return "%d PE · %d DMG, range %d tiles (1/battle)." % [MOON_LINK_COST, MOON_LINK_DAMAGE, MOON_LINK_RANGE]
		"exploding_egg":
			return "%d PE · Throw 2–%d, %d DMG (+%d cross), pierces Stone Armor." % [
				EGG_COST, EGG_RANGE, EGG_CENTER_DAMAGE, EGG_SPLASH_DAMAGE]
		"jade_skin":
			return "1 PE · Jade Ward blocks 5 DMG for 2 turns."
		"white_jade":
			var block := WHITE_JADE_REVISED_ABSORB if revised_ward else WHITE_JADE_ABSORB
			return "%d PE · Block %d DMG & ready Counter (+%d Strike DMG)." % [
				WHITE_JADE_COST, block, REVISED_COUNTER_BONUS if revised_ward else WARD_COUNTER_BONUS]
		"white_light":
			return "%d PE · Block %d DMG ×%d hits over %d turns (1/battle)." % [
				WHITE_LIGHT_COST, WHITE_LIGHT_ABSORB, WHITE_LIGHT_HITS, WHITE_LIGHT_TURNS]
		"brew":
			return "0 PE · Restore %d PE (%d uses/battle)." % [BREW_QI, BREW_CHARGES]
		"four_flavors":
			return "%d PE · Empower next Strike by +%d DMG." % [FOUR_FLAVORS_COST, BREW_STRIKE_BONUS]
		"stone_veil":
			return "%d PE · Next move +1 tile (+2 with Stealth synergy)." % STONE_VEIL_COST
		"scale_veil":
			return "%d PE · Conceal 2 turns, evading all direct hits." % SCALE_VEIL_COST
		"dog_control":
			return "%d PE · Summon/heal ally hound (%d HP, %d DMG/turn)." % [
				DOG_CONTROL_COST, ALLY_HOUND_HP, ALLY_HOUND_BITE]
		"small_light":
			return "Support Gu · Material for Moonglow Gu & Killer Moves."
		"white_boar":
			return "Material Gu · Boar might to refine White Jade Gu."
		"fish_scale":
			return "Material Gu · Water scales to refine Stealth Scales Gu."
		"paper_crane":
			return "Information Path Gu · Won at King Xin's refinement platform."
		_:
			return ""


static func synergy_text(family: String, revised_ward: bool = true) -> String:
	match family:
		"lunar":
			return "Moonlight Gu or Strike sets Moon Mark; Moonglow Gu consumes it for +%d DMG." % MOON_MARK_BONUS
		"ward":
			var counter := REVISED_COUNTER_BONUS if revised_ward else WARD_COUNTER_BONUS
			return "Blocking with White Jade Gu readies Counter (+%d Strike DMG)." % counter
		"brew":
			return "Use Liquor Worm first so Four Flavors Liquor Worm empowers two Strikes in a row."
		"veil":
			return "Use Stealth Rock Gu first to cut Stealth Scales Gu to 1 PE and boost stealth step."
	return ""
