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
	"reed_boots": ["Giày Cỏ Lau", "Lần Di chuyển đầu mỗi trận đi thêm 1 ô."],
	"jade_token": ["Ngọc Bài Hộ Thân", "Chặn tối đa 3 sát thương còn lại của đòn đầu mỗi trận."],
	"essence_pin": ["Trâm Tụ Nguyên", "Bắt đầu mỗi trận với thêm 1 chân nguyên, tối đa đến trần."],
	"elite_fang": ["Nanh Tinh Anh", "Đòn đầu tiên gây sát thương mỗi trận được cộng %d sát thương." % FANG_BONUS],
	"wind_seal": ["Ấn Dẫn Phong", "Mỗi trận, lần đầu thoát vùng báo đòn bằng Di chuyển hồi tối đa %d chân nguyên." % WIND_SEAL_QI],
	"pulse_pearl": ["Châu Hoàn Nguyên", "Mỗi trận, hoàn lại tối đa %d chân nguyên vừa tiêu khi dùng Cổ tốn CN lần đầu." % PULSE_PEARL_QI],
	"iron_hide": ["Giáp Da Thiết Giáp", "Mỗi trận, lần Thủ thế đầu còn chịu sát thương được chặn thêm tối đa %d." % IRON_HIDE_BLOCK],
	"hound_crest": ["Ấn Khuyển Vương", "Vào trận có ngay một Khuyển thú đồng hành (28 SL) tự động áp sát và cắn địch."],
	"crane_crest": ["Ấn Tín Vương", "Tất cả Cổ Công phạt +1 tầm xa; lần đầu phóng Cổ mỗi trận hoàn lại 1 chân nguyên."],
	"blast_crest": ["Ấn Bạo Vương", "Đòn Công phạt đầu tiên mỗi trận gây thêm %d sát thương hỏa bạo." % BLAST_CREST_BONUS],
}

const ELITE_REWARDS := {"elite_fang": "Nanh Tinh Anh", "elite_remedy": "Túi dược của thợ săn"}
