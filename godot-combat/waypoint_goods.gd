extends RefCounted

const CAMP_HEAL := 8
const CACHE_COST := 6
const CACHE_STONES := 4
const SPRING_COST := 2
const LEAF_PRICE := 3
const RELIC_PRICE := 5
const RELIC_TRADE_PRICE := 3
const RIDGE_STONES := 4
const FORD_STONES := 3
const TOKEN_BLOCK := 3
const DEN_HEAL := 16
const DEN_QI := 3
const REMEDY_HEAL := 12
const FANG_BONUS := 8
const WIND_SEAL_QI := 2
const PULSE_PEARL_QI := 2
const IRON_HIDE_BLOCK := 5
const BLAST_CREST_BONUS := 8

const RELIC_ORDER := ["reed_boots", "jade_token", "essence_pin", "elite_fang", "wind_seal", "pulse_pearl", "iron_hide"]

const RELICS := {
	"reed_boots": ["Reed Boots", "First Move each battle travels +1 tile."],
	"jade_token": ["Jade Ward Token", "Blocks up to 3 remaining DMG from the first hit each battle."],
	"essence_pin": ["Essence Hairpin", "Start each battle with +1 Primeval Essence, up to your cap."],
	"elite_fang": ["Elite Fang", "Your first damaging hit each battle deals +%d DMG." % FANG_BONUS],
	"wind_seal": ["Wind Guide Seal", "Once per battle, escaping a danger zone with Move restores up to %d PE." % WIND_SEAL_QI],
	"pulse_pearl": ["Essence Return Pearl", "Once per battle, refunds up to %d PE from your first Gu that spends PE." % PULSE_PEARL_QI],
	"iron_hide": ["Ironhide Armor", "Once per battle, your first Guard that still takes DMG blocks up to +%d DMG." % IRON_HIDE_BLOCK],
	"hound_crest": ["Dog King Crest", "Start battle with an allied Hound (28 HP) that automatically closes in and bites foes."],
	"crane_crest": ["Crane King Crest", "All Attack Gu gain +1 range; your first Gu cast each battle refunds 1 PE."],
	"blast_crest": ["Blast King Crest", "Your first Gu attack each battle deals +%d explosive fire DMG." % BLAST_CREST_BONUS],
}

const ELITE_REWARDS := {"elite_fang": "Elite Fang", "elite_remedy": "Hunter's Remedy Pouch"}
