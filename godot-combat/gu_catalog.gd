extends RefCounted

const GU := {
	"moon": {"name": "Nguyệt Quang Cổ", "family": "lunar", "rank": 1, "slot": "attack"},
	"small_light": {"name": "Tiểu Quang Cổ", "family": "lunar", "rank": 1, "slot": "material"},
	"moon_edge": {"name": "Nguyệt Mang Cổ", "family": "lunar", "rank": 2, "slot": "attack"},
	"moon_link": {"name": "Liên Nguyệt", "family": "lunar", "rank": 2, "slot": "killer"},
	"jade_skin": {"name": "Ngọc Bì Cổ", "family": "ward", "rank": 1, "slot": "defense"},
	"white_boar": {"name": "Bạch Thỉ Cổ", "rank": 1, "slot": "material"},
	"dog_control": {"name": "Ngự Khuyển Cổ", "family": "kennel", "rank": 1, "slot": "support"},
	"white_jade": {"name": "Bạch Ngọc Cổ", "family": "ward", "rank": 2, "slot": "defense"},
	"white_light": {"name": "Bạch Quang Hộ Thể", "family": "ward", "rank": 2, "slot": "killer"},
	"brew": {"name": "Tửu Trùng", "family": "brew", "rank": 1, "slot": "support"},
	"four_flavors": {"name": "Tứ Vị Tửu Trùng", "family": "brew", "rank": 2, "slot": "support"},
	"stone_veil": {"name": "Ẩn Thạch Cổ", "family": "veil", "rank": 1, "slot": "support"},
	"scale_veil": {"name": "Ẩn Lân Cổ", "family": "veil", "rank": 2, "slot": "support"},
	"fish_scale": {"name": "Ngư Lân Cổ", "rank": 1, "slot": "material"},
	"paper_crane": {"name": "Hạc Giấy Cổ", "family": "crane", "rank": 2, "slot": "material"},
	"exploding_egg": {"name": "Bạo Trứng Cổ", "family": "flame", "rank": 2, "slot": "attack"},
}

const FAMILIES := {
	"lunar": "Nguyệt Đạo",
	"ward": "Hộ Thể",
	"brew": "Tửu Đạo",
	"veil": "Ẩn Nặc",
	"kennel": "Nô Đạo",
	"flame": "Viêm Đạo",
	"crane": "Tín Đạo",
}

const SLOTS := {
	"attack": "Công phạt",
	"defense": "Phòng hộ",
	"support": "Phụ trợ",
	"killer": "Sát chiêu",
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
		"title": "Hợp luyện Nguyệt Mang Cổ",
		"needs": {"moon": 1, "small_light": 1},
		"stones": 2,
		"desc": "Công phạt II · 30 ST, tầm 6, kích Ấn (+12).",
	},
	"white_jade": {
		"title": "Hợp luyện Bạch Ngọc Cổ",
		"needs": {"jade_skin": 1, "white_boar": 1},
		"stones": 2,
		"desc": "Phòng hộ II · Chặn 11 ST, mở Phản đòn (+10).",
	},
	"four_flavors": {
		"title": "Hợp luyện Tứ Vị Tửu Trùng",
		"needs": {"brew": 1},
		"wine": 1,
		"stones": 2,
		"desc": "Phụ trợ II · Đấm +12 ST (×2 nếu nối Tửu).",
	},
	"scale_veil": {
		"title": "Hợp luyện Ẩn Lân Cổ",
		"needs": {"stone_veil": 1, "fish_scale": 1},
		"stones": 2,
		"desc": "Thân pháp II · Ẩn thân né đòn 2 lượt.",
	},
}

const KILLER_UNLOCKS := {
	"moon_link": {
		"title": "Suy diễn Sát chiêu Liên Nguyệt",
		"needs": {"moon_edge": 1, "small_light": 1},
		"stones": 3,
		"desc": "Sát chiêu · 4 CN, tầm 5 ô, gây 42 ST.",
	},
	"white_light": {
		"title": "Suy diễn Bạch Quang Hộ Thể",
		"needs": {"white_jade": 1, "small_light": 1},
		"stones": 3,
		"desc": "Sát chiêu · 3 CN, chặn 9 ST ×2 đòn (3 lượt).",
	},
}

const MOON_LINK_COST := 4
const MOON_LINK_RANGE := 5
const MOON_LINK_DAMAGE := 42
const MOON_EDGE_RANGE := 6
const MOON_EDGE_COST := 3
const MOON_EDGE_DAMAGE := 30
const MOON_MARK_BONUS := 12
const WHITE_LIGHT_NAME := "Bạch Quang Hộ Thể"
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
			return "2 CN · 26 ST tầm 4 ô. Đặt Nguyệt Ấn (nếu có Nguyệt Mang) hoặc dọn đường."
		"moon_edge":
			return "%d CN · %d ST tầm %d ô. Đòn Tay không cũng đặt Nguyệt Ấn để kích thêm +%d ST." % [
				MOON_EDGE_COST, MOON_EDGE_DAMAGE, MOON_EDGE_RANGE, MOON_MARK_BONUS]
		"moon_link":
			return "%d CN · %d ST tầm %d ô (1 lần/trận)." % [MOON_LINK_COST, MOON_LINK_DAMAGE, MOON_LINK_RANGE]
		"exploding_egg":
			return "%d CN · Ném xa 2–%d ô, nổ %d ST (vùng chữ thập +%d ST), xuyên Thạch Giáp." % [
				EGG_COST, EGG_RANGE, EGG_CENTER_DAMAGE, EGG_SPLASH_DAMAGE]
		"jade_skin":
			return "1 CN · Tạo lớp ngọc chặn 5 ST trong 2 lượt."
		"white_jade":
			var block := WHITE_JADE_REVISED_ABSORB if revised_ward else WHITE_JADE_ABSORB
			return "%d CN · Chặn %d ST và mở Phản đòn (+%d ST Tay không)." % [
				WHITE_JADE_COST, block, REVISED_COUNTER_BONUS if revised_ward else WARD_COUNTER_BONUS]
		"white_light":
			return "%d CN · Chặn tối đa %d ST cho %d đòn trong %d lượt (1 lần/trận)." % [
				WHITE_LIGHT_COST, WHITE_LIGHT_ABSORB, WHITE_LIGHT_HITS, WHITE_LIGHT_TURNS]
		"brew":
			return "0 CN · Hồi %d Chân nguyên (%d lần/trận)." % [BREW_QI, BREW_CHARGES]
		"four_flavors":
			return "%d CN · Cường hóa cú Tay không kế tiếp thêm +%d ST." % [FOUR_FLAVORS_COST, BREW_STRIKE_BONUS]
		"stone_veil":
			return "%d CN · Bước tiếp theo đi xa thêm +1 ô (+2 ô nếu ghép Ẩn Đạo)." % STONE_VEIL_COST
		"scale_veil":
			return "%d CN · Ẩn thân 2 lượt, né toàn bộ đòn nhắm thẳng." % SCALE_VEIL_COST
		"dog_control":
			return "%d CN · Triệu hồi / tiếp sức Khuyển thú đồng hành (%d SL, táp %d ST mỗi lượt)." % [
				DOG_CONTROL_COST, ALLY_HOUND_HP, ALLY_HOUND_BITE]
		"small_light":
			return "Cổ phụ trợ · Nguyên liệu hợp luyện Nguyệt Mang và suy diễn Sát chiêu."
		"white_boar":
			return "Cổ nguyên liệu · Khí lực Bạch Thỉ để hợp luyện Bạch Ngọc Cổ."
		"fish_scale":
			return "Cổ nguyên liệu · Vảy cá ẩn thủy để hợp luyện Ẩn Lân Cổ."
		"paper_crane":
			return "Cổ Tín Đạo · Thành quả đài luyện Tín Vương."
		_:
			return ""


static func synergy_text(family: String, revised_ward: bool = true) -> String:
	match family:
		"lunar":
			return "Nguyệt Quang hoặc Tay không đặt Nguyệt Ấn; Nguyệt Mang tiêu ấn gây thêm %d ST." % MOON_MARK_BONUS
		"ward":
			var counter := REVISED_COUNTER_BONUS if revised_ward else WARD_COUNTER_BONUS
			return "Chặn đòn bằng Bạch Ngọc sẽ mở thế Phản đòn (+%d ST Tay không)." % counter
		"brew":
			return "Dùng Tửu Trùng trước để Tứ Vị cường hóa hai cú Tay không liên tiếp."
		"veil":
			return "Dùng Ẩn Thạch trước để Ẩn Lân giảm còn 1 CN và tăng bước ẩn."
	return ""
