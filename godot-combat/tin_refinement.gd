extends RefCounted

const HEAT_NAMES := ["Low", "Medium", "High"]
const STAGES := ["Preparation", "Fusion", "Shaping"]
const RECIPES := [[1, 2, 1], [1, 0, 1], [2, 1, 0]]
const START_HEAT := [0, 1, 2]
const TURN_LIMIT := 8

const HEAT_UP := "tin_heat_up"
const HEAT_DOWN := "tin_heat_down"
const REFINE := "tin_refine"
const STABILIZE := "tin_stabilize"
const STABILIZE_COST := 2

var recipe: Array
var heat: int
var qi := 4
var max_qi := 4
var turns := 0
var progress := 0
var won := false
var lost := false
var report := "Both sides receive identical materials. Spend Primeval Essence to Stabilize and complete a stage directly."


func _init(layout: int, start_qi: int = 4, cap_qi: int = 4) -> void:
	recipe = RECIPES[layout % RECIPES.size()]
	heat = START_HEAT[layout % START_HEAT.size()]
	max_qi = maxi(4, cap_qi)
	qi = clampi(start_qi, 0, max_qi)


func opponent_progress() -> int:
	if lost:
		return STAGES.size()
	return mini(STAGES.size() - 1, floori(turns / 2.0))


func unavailable(action: String) -> String:
	if won or lost:
		return "The trial has ended."
	match action:
		HEAT_UP:
			return "Flame is already at High." if heat == HEAT_NAMES.size() - 1 else ""
		HEAT_DOWN:
			return "Flame is already at Low." if heat == 0 else ""
		REFINE:
			return ""
		STABILIZE:
			if qi < STABILIZE_COST:
				return "Requires %d Primeval Essence to Stabilize." % STABILIZE_COST
			return ""
	return "Only heat adjustment, stage refinement, or Stabilize is allowed."


func apply(action: String) -> bool:
	if not unavailable(action).is_empty():
		return false
	turns += 1
	match action:
		HEAT_UP:
			heat += 1
			qi = mini(max_qi, qi + 1)
			report = "Raised heat to %s (+1 PE)." % HEAT_NAMES[heat].to_lower()
		HEAT_DOWN:
			heat -= 1
			qi = mini(max_qi, qi + 1)
			report = "Lowered heat to %s (+1 PE)." % HEAT_NAMES[heat].to_lower()
		REFINE:
			if heat != recipe[progress]:
				report = "Wrong heat! The Gu blank made no progress."
			else:
				report = "%s succeeded according to the recipe." % STAGES[progress]
				progress += 1
		STABILIZE:
			qi -= STABILIZE_COST
			heat = recipe[progress]
			report = "Spent %d Primeval Essence to guide the flame, completing %s!" % [STABILIZE_COST, STAGES[progress]]
			progress += 1
	won = progress == STAGES.size()
	lost = not won and turns >= TURN_LIMIT
	return true
