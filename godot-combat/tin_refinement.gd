extends RefCounted

const HEAT_NAMES := ["Thấp", "Vừa", "Cao"]
const STAGES := ["Sơ chế", "Dung hợp", "Định hình"]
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
var report := "Cả hai bên nhận cùng một phần nguyên liệu. Có thể dùng Chân nguyên để Ổn hỏa luyện thẳng một công đoạn."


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
		return "Vòng đã kết thúc."
	match action:
		HEAT_UP:
			return "Lửa đã ở mức cao." if heat == HEAT_NAMES.size() - 1 else ""
		HEAT_DOWN:
			return "Lửa đã ở mức thấp." if heat == 0 else ""
		REFINE:
			return ""
		STABILIZE:
			if qi < STABILIZE_COST:
				return "Cần %d chân nguyên để Ổn hỏa." % STABILIZE_COST
			return ""
	return "Chỉ được điều lửa, luyện công đoạn hoặc dùng Ổn hỏa."


func apply(action: String) -> bool:
	if not unavailable(action).is_empty():
		return false
	turns += 1
	match action:
		HEAT_UP:
			heat += 1
			qi = mini(max_qi, qi + 1)
			report = "Nâng lửa lên mức %s (+1 CN)." % HEAT_NAMES[heat].to_lower()
		HEAT_DOWN:
			heat -= 1
			qi = mini(max_qi, qi + 1)
			report = "Hạ lửa xuống mức %s (+1 CN)." % HEAT_NAMES[heat].to_lower()
		REFINE:
			if heat != recipe[progress]:
				report = "Sai nhiệt! Phôi chưa tiến thêm."
			else:
				report = "%s thành công theo bí phương." % STAGES[progress]
				progress += 1
		STABILIZE:
			qi -= STABILIZE_COST
			heat = recipe[progress]
			report = "Dùng %d Chân nguyên dẫn hỏa, hoàn thành %s!" % [STABILIZE_COST, STAGES[progress]]
			progress += 1
	won = progress == STAGES.size()
	lost = not won and turns >= TURN_LIMIT
	return true
