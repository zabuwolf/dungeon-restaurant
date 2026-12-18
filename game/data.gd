class_name D
## Toàn bộ bảng số liệu của game, bám theo GDD v1.0. Chỉnh cân bằng ở đây.
const GIO := 12.0              # số giây thật cho một giờ trong game
const CHI := ["S", "P", "E", "C", "I", "A"]
const CHI_TEN := {"S": "Sức mạnh", "P": "Cảm nhận", "E": "Bền bỉ", "C": "Duyên dáng", "I": "Trí tuệ", "A": "Nhanh nhẹn"}

const LOP := {
	"warrior": {"ten": "Warrior", "he": "Vật lý · Cận chiến", "chinh": "S", "tam": 1, "phep": false, "lon": {"S": .34, "E": .34, "P": .1, "C": .1, "I": .06, "A": .14}, "hop": ["guard", "kitchen", "smith", "workshop"], "vk": "sword", "mau": Color("b5473c"),
		"kn": ["Chém Xoay", "Gây 150% sát thương lên mọi địch đứng gần."]},
	"magician": {"ten": "Magician", "he": "Phép · Tầm xa", "chinh": "I", "tam": 5, "phep": true, "lon": {"S": .05, "E": .14, "P": .14, "C": .14, "I": .48, "A": .12}, "hop": ["mana", "alchemy", "enchant", "research", "mtower", "kitchen"], "vk": "staff", "mau": Color("5b55c4"),
		"kn": ["Mưa Băng", "Gây 110% sát thương phép toàn bộ địch, làm chậm 3 giây."]},
	"thief": {"ten": "Thief", "he": "Vật lý · Cận chiến", "chinh": "A", "tam": 1, "phep": false, "lon": {"S": .12, "E": .12, "P": .25, "C": .18, "I": .08, "A": .4}, "hop": ["dining", "bar", "treasury", "trap", "workshop"], "vk": "dagger", "mau": Color("4d7a5c"),
		"kn": ["Đâm Lén", "Nhảy ra sau lưng địch yếu nhất, gây 260% sát thương."]},
	"hunter": {"ten": "Hunter", "he": "Vật lý · Tầm xa", "chinh": "P", "tam": 5, "phep": false, "lon": {"S": .16, "E": .16, "P": .4, "C": .1, "I": .06, "A": .26}, "hop": ["farm", "atower", "water"], "vk": "bow", "mau": Color("8a6a34"),
		"kn": ["Mưa Tên", "Bắn 4 mũi tên vào địch ngẫu nhiên, mỗi mũi 80%."]}}

const TOC := {
	"human": {"ten": "Human", "cong": {}, "mo": "Cân bằng, dễ thích nghi: nhận thêm 10% kinh nghiệm."},
	"elf": {"ten": "Elf", "cong": {"I": 1, "A": 1, "S": -1}, "mo": "Trí tuệ và Nhanh nhẹn cao."},
	"dwarf": {"ten": "Dwarf", "cong": {"S": 1, "E": 2, "A": -1}, "mo": "Sức mạnh và Bền bỉ cao."},
	"halfling": {"ten": "Halfling", "cong": {"A": 1, "C": 2, "S": -1}, "mo": "Nhanh nhẹn và Duyên dáng cao."},
	"orc": {"ten": "Orc", "cong": {"S": 3, "C": -1, "E": 1, "I": -1}, "mo": "Sức mạnh cao, thiên về chiến đấu."},
	"darkelf": {"ten": "Dark Elf", "cong": {"I": 2, "P": 1, "C": -1}, "mo": "Trí tuệ cao, thiên về ma thuật."},
	"beastkin": {"ten": "Beastkin", "cong": {"A": 2, "P": 1, "I": -1}, "mo": "Nhanh nhẹn cao, giỏi săn bắt."}}

const HANG := ["N", "R", "SR", "SSR", "UR"]
const HANG_TEN := ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
const HANG_CHI := [[2, 4], [3, 5], [4, 6], [5, 7], [6, 8]]
const TI_LE_VANG := [60.0, 28.0, 10.0, 1.8, .2]
const TI_LE_VE := [28.0, 40.0, 24.0, 7.0, 1.0]
const LUONG := [6, 9, 14, 22, 34]

const TINH := {
	"hard": ["Hard Worker", "Hiệu suất làm việc +15%."],
	"gourmet": ["Gourmet", "Nấu ăn +25%, món ngon hơn."],
	"coward": ["Coward", "Hiệu suất và sát thương −25% khi bị Raid."],
	"brave": ["Brave", "Sát thương +25% khi phòng thủ nhà hàng."],
	"greedy": ["Greedy", "Phòng có mặt: Gold +8%, nhưng lương gấp rưỡi."],
	"manas": ["Mana Sensitive", "Mana Room +30%."],
	"treasure": ["Treasure Hunter", "Tìm kho báu trong Expedition tốt hơn."],
	"owl": ["Night Owl", "Hiệu suất +25% ban đêm."]}
## Đặc tính độc quyền của nhân vật UR.
const DOC_QUYEN := {"warrior": ["Bất Khuất", "Hồi 2% HP mỗi giây trong chiến đấu."], "magician": ["Đại Pháp Sư", "Sát thương phép +25%, Mana Room +25%."], "thief": ["Bóng Ma", "Né tránh +20%."], "hunter": ["Mắt Đại Bàng", "Chí mạng +25%."]}

## Cây kỹ năng: hai nhánh, mở lần lượt từ trên xuống.
const CAY := {
	"lam": ["Nghề nghiệp", [["Thạo việc", "Hiệu suất +10%"], ["Dẻo dai", "Tốn ít sức hơn 30%"], ["Bậc thầy", "Hiệu suất +20%"]]],
	"danh": ["Chiến đấu", [["Rèn thể lực", "HP +15%"], ["Đòn hiểm", "Sát thương +15%"], ["Tuyệt kỹ", "Kỹ năng mạnh hơn 40%, hồi nhanh hơn 25%"]]]}

## nhom, giá, cấp mở, chỗ làm, chỉ số, lớp ưu tiên (bb = bắt buộc lớp)
const PHONG := {
	"dining": {"ten": "Dining Hall", "nhom": "Nhà hàng", "gia": 120, "cap": 1, "cho": 3, "chi": "C", "mo": "Nơi khách ngồi ăn. Nhân viên có Duyên dáng và Nhanh nhẹn phục vụ nhanh hơn."},
	"kitchen": {"ten": "Kitchen", "nhom": "Nhà hàng", "gia": 150, "cap": 1, "cho": 2, "chi": "S", "mo": "Chế biến món ăn từ Food, Water và nguyên liệu. Dùng Sức mạnh hoặc Trí tuệ, lấy chỉ số cao hơn."},
	"bar": {"ten": "Bar", "nhom": "Nhà hàng", "gia": 350, "cap": 5, "cho": 2, "chi": "C", "mo": "Khách ăn xong ghé uống, trả thêm Gold."},
	"vip": {"ten": "VIP Dining", "nhom": "Nhà hàng", "gia": 1800, "cap": 10, "cho": 2, "chi": "C", "mo": "Chỗ ngồi cho khách sang. Hoá đơn nhân 1,8. Cần nhân viên cấp 8 trở lên."},
	"reception": {"ten": "Reception", "nhom": "Nhà hàng", "gia": 260, "cap": 4, "cho": 1, "chi": "C", "mo": "Đón khách: khách kiên nhẫn hơn và hàng đợi dài hơn."},
	"mana": {"ten": "Mana Room", "nhom": "Tài nguyên", "gia": 160, "cap": 2, "cho": 3, "chi": "I", "bb": "magician", "mo": "Sản xuất Mana. Chỉ Magician vận hành được."},
	"fstore": {"ten": "Food Storage", "nhom": "Tài nguyên", "gia": 180, "cap": 3, "cho": 0, "chi": "", "mo": "Tăng sức chứa Food, Water và Mana."},
	"water": {"ten": "Water Room", "nhom": "Tài nguyên", "gia": 130, "cap": 2, "cho": 2, "chi": "E", "mo": "Cung cấp nước."},
	"treasury": {"ten": "Treasury", "nhom": "Tài nguyên", "gia": 480, "cap": 6, "cho": 1, "chi": "P", "mo": "Quản lý Gold: tăng doanh thu toàn nhà hàng. Ưu tiên Thief."},
	"farm": {"ten": "Farm Room", "nhom": "Tài nguyên", "gia": 130, "cap": 2, "cho": 2, "chi": "P", "mo": "Trồng và nuôi nguyên liệu, tạo Food."},
	"alchemy": {"ten": "Alchemy Lab", "nhom": "Sản xuất", "gia": 620, "cap": 7, "cho": 2, "chi": "I", "bb": "magician", "mana": 6, "mo": "Chế Potion hồi máu từ Mana Herb và Mana."},
	"smith": {"ten": "Blacksmith", "nhom": "Sản xuất", "gia": 420, "cap": 6, "cho": 2, "chi": "S", "bb": "warrior", "mo": "Rèn trang bị từ Materials."},
	"enchant": {"ten": "Enchanting Room", "nhom": "Sản xuất", "gia": 900, "cap": 8, "cho": 1, "chi": "I", "bb": "magician", "mana": 8, "mo": "Cường hoá trang bị lên tối đa +10."},
	"research": {"ten": "Research Room", "nhom": "Sản xuất", "gia": 560, "cap": 5, "cho": 2, "chi": "I", "bb": "magician", "mo": "Tạo điểm Nghiên cứu để mở nâng cấp vĩnh viễn."},
	"workshop": {"ten": "Workshop", "nhom": "Sản xuất", "gia": 380, "cap": 5, "cho": 2, "chi": "S", "mo": "Làm ra Materials và giảm giá sửa phòng."},
	"guard": {"ten": "Guard Room", "nhom": "Phòng thủ", "gia": 300, "cap": 5, "cho": 3, "chi": "S", "mo": "Lính gác tự chạy tới chỗ quái khi có Raid, sát thương +20%."},
	"atower": {"ten": "Archer Tower", "nhom": "Phòng thủ", "gia": 450, "cap": 6, "cho": 2, "chi": "P", "mo": "Bắn tên vào quái ở mọi phòng. Ưu tiên Hunter."},
	"mtower": {"ten": "Magic Tower", "nhom": "Phòng thủ", "gia": 700, "cap": 8, "cho": 2, "chi": "I", "bb": "magician", "mana": 15, "mo": "Phóng phép vào quái ở mọi phòng. Chỉ Magician."},
	"trap": {"ten": "Trap Room", "nhom": "Phòng thủ", "gia": 380, "cap": 6, "cho": 1, "chi": "P", "mo": "Quái đi qua tầng này dính bẫy. Ưu tiên Thief."},
	"armory": {"ten": "Armory", "nhom": "Phòng thủ", "gia": 520, "cap": 7, "cho": 0, "chi": "", "mo": "Thêm chỗ chứa trang bị, sức tấn công cả đội +4% mỗi cấp."},
	"bedroom": {"ten": "Bedroom", "nhom": "Đặc biệt", "gia": 140, "cap": 2, "cho": 3, "chi": "", "mo": "Người ở đây hồi sức nhanh. Mỗi cấp tăng 2 chỗ ở cho nhân viên."},
	"train": {"ten": "Training Room", "nhom": "Đặc biệt", "gia": 450, "cap": 6, "cho": 2, "chi": "", "mo": "Huấn luyện: nhận kinh nghiệm và dần tăng chỉ số chính."},
	"recruit": {"ten": "Recruitment Room", "nhom": "Đặc biệt", "gia": 220, "cap": 3, "cho": 1, "chi": "C", "mo": "Mở tuyển dụng. Người phụ trách giúp giảm giá tuyển."},
	"guild": {"ten": "Guild Hall", "nhom": "Đặc biệt", "gia": 1500, "cap": 10, "cho": 0, "chi": "", "mo": "Phần thưởng nhiệm vụ ngày gấp đôi, thêm một đội Expedition."},
	"hospital": {"ten": "Hospital", "nhom": "Đặc biệt", "gia": 260, "cap": 4, "cho": 3, "chi": "", "mo": "Điều trị người bị thương nhanh gấp nhiều lần."},
	"trophy": {"ten": "Trophy Room", "nhom": "Đặc biệt", "gia": 800, "cap": 9, "cho": 0, "chi": "", "mo": "Trưng bày chiến lợi phẩm: Reputation tăng nhanh hơn."}}
const NHOM := ["Nhà hàng", "Tài nguyên", "Sản xuất", "Phòng thủ", "Đặc biệt"]
const HE_CAP := [1.0, 1.5, 2.2]         # hệ số hiệu suất theo cấp phòng

## Hệ thống ma thuật của nhà hàng (GDD 5.1). Mức tiêu thụ Mana mỗi giờ.
const MA_THUAT := {
	"bep": ["Mana Kitchen", 30, 3, "Bếp nấu nhanh hơn 50%."],
	"den": ["Magic Lighting", 10, 2, "Khách hài lòng hơn 10%."],
	"khien": ["Magic Barrier", 20, 5, "Quái xâm nhập mất 25% HP ngay từ cửa."],
	"cong": ["Teleportation Gate", 5, 4, "Expedition nhanh hơn 20%."]}

## nguyên liệu: Food, Water + nguyên liệu đặc biệt
const MON := {
	"stew": {"ten": "Adventurer Stew", "gia": 16, "food": 3, "water": 2, "cap": 1, "lau": 5.0, "thich": ["commoner", "adventurer", "knight"], "buff": "E", "mo": "Meat, Vegetable"},
	"soup": {"ten": "Mana Soup", "gia": 30, "food": 1, "water": 3, "nl": "herb", "cap": 3, "lau": 6.0, "thich": ["mage", "adventurer"], "buff": "suc", "mo": "Mana Herb"},
	"tea": {"ten": "Elven Tea", "gia": 36, "food": 0, "water": 3, "nl": "leaf", "cap": 5, "lau": 4.5, "thich": ["mage", "merchant", "noble"], "buff": "I", "mo": "Mystic Leaf"},
	"cake": {"ten": "Shadow Cake", "gia": 44, "food": 3, "water": 1, "nl": "berry", "cap": 6, "lau": 7.0, "thich": ["noble", "merchant", "monster"], "buff": "A", "mo": "Shadow Berry"},
	"steak": {"ten": "Dragon Steak", "gia": 110, "food": 2, "water": 1, "nl": "dragon", "cap": 9, "lau": 9.0, "thich": ["knight", "noble", "legend"], "buff": "S", "mo": "Dragon Meat"},
	"ancient": {"ten": "Ancient Dragon Steak", "gia": 260, "food": 2, "water": 2, "nl": "boss", "cap": 9, "lau": 11.0, "thich": ["legend", "noble", "monster"], "buff": "S", "mo": "Boss Meat", "congthuc": true}}
const NL := {"herb": "Mana Herb", "leaf": "Mystic Leaf", "berry": "Shadow Berry", "dragon": "Dragon Meat", "boss": "Boss Meat"}

## rep tối thiểu, tiền, kiên nhẫn (giây), trọng số
const KHACH := {
	"commoner": {"ten": "Commoner", "rep": 0, "tien": .85, "kien": 60, "ts": 10},
	"adventurer": {"ten": "Adventurer", "rep": 21, "tien": 1.1, "kien": 52, "ts": 9},
	"merchant": {"ten": "Merchant", "rep": 41, "tien": 1.6, "kien": 46, "ts": 7},
	"knight": {"ten": "Knight", "rep": 41, "tien": 1.5, "kien": 50, "ts": 6},
	"mage": {"ten": "Mage", "rep": 61, "tien": 1.7, "kien": 46, "ts": 6},
	"noble": {"ten": "Noble", "rep": 61, "tien": 2.4, "kien": 36, "ts": 5, "sang": true},
	"monster": {"ten": "Monster", "rep": 45, "tien": 1.4, "kien": 55, "ts": 3},
	"legend": {"ten": "Legendary Adventurer", "rep": 81, "tien": 3.6, "kien": 42, "ts": 4, "sang": true}}

const VUNG := {
	"forest": {"ten": "Whispering Forest", "cap": 4, "suc": 110, "nguy": "Thấp", "loot": {"food": 34, "herb": 4, "mat": 10}, "quai": ["goblin", "slime", "wolf"], "mau": Color("3f6b4a")},
	"mine": {"ten": "Goblin Mine", "cap": 4, "suc": 150, "nguy": "Thấp", "loot": {"mat": 30, "gold": 90}, "quai": ["goblin", "goblin", "skeleton"], "mau": Color("7a5a3c")},
	"ruins": {"ten": "Ancient Ruins", "cap": 5, "suc": 240, "nguy": "Trung bình", "loot": {"mat": 34, "mana": 40, "leaf": 6}, "quai": ["skeleton", "mimic", "mage"], "mau": Color("77705c")},
	"swamp": {"ten": "Cursed Swamp", "cap": 6, "suc": 340, "nguy": "Trung bình", "loot": {"herb": 9, "berry": 8, "mat": 18}, "quai": ["slime", "wolf", "mage"], "mau": Color("4c5f3a")},
	"frozen": {"ten": "Frozen Abyss", "cap": 8, "suc": 560, "nguy": "Cao", "loot": {"mat": 60, "food": 70, "leaf": 8, "water": 60}, "quai": ["wolf", "troll", "skeleton"], "mau": Color("5f8fae")},
	"dragon": {"ten": "Dragon Nest", "cap": 9, "suc": 850, "nguy": "Rất cao", "loot": {"dragon": 9, "mat": 70, "gold": 260}, "quai": ["orc", "demon", "troll"], "mau": Color("9a4632")},
	"rift": {"ten": "Abyssal Rift", "cap": 11, "suc": 1300, "nguy": "Cực cao", "loot": {"mat": 140, "boss": 4, "dragon": 8, "gem": 6}, "quai": ["demon", "mage", "troll"], "mau": Color("563a7a")}}
const THOI := [[90, "Ngắn", 1.0], [300, "Vừa", 2.8], [1200, "Dài", 9.0]]    # giây, tên, hệ số chiến lợi phẩm

## chi: chỉ số kiểm tra, dc: độ khó cộng thêm
const SU_KIEN := [
	{"k": "ruong", "chi": "P", "ten": "Phát hiện rương kho báu", "duoc": "Mở được rương, lấy thêm chiến lợi phẩm.", "hong": "Rương là Mimic! Cả đội bị cắn."},
	{"k": "thuong", "chi": "C", "ten": "Gặp thương nhân bị mắc kẹt", "duoc": "Thương nhân cảm ơn bằng một túi Gold.", "hong": "Thương lượng không thành, họ bỏ đi."},
	{"k": "mat", "chi": "P", "ten": "Phát hiện căn phòng bí mật", "duoc": "Tìm thấy kho nguyên liệu bị bỏ quên.", "hong": "Lối đi sập trước khi kịp vào."},
	{"k": "phuc", "chi": "S", "ten": "Bị Monster phục kích", "duoc": "Đánh lui lũ quái, nhặt được Materials.", "hong": "Cả đội bị thương khi rút lui."},
	{"k": "cuu", "chi": "E", "ten": "Tìm thấy Adventurer bị thương", "duoc": "Đưa được người đó ra ngoài an toàn.", "hong": "Không đủ sức cõng, đành nhờ đội khác."},
	{"k": "npc", "chi": "C", "ten": "NPC yêu cầu giúp đỡ", "duoc": "Giúp xong, tiếng lành đồn xa. Reputation tăng.", "hong": "Không giúp được gì."},
	{"k": "boss", "chi": "S", "ten": "Boss đang bảo vệ kho nguyên liệu", "duoc": "Hạ Boss, thu chiến lợi phẩm lớn!", "hong": "Boss quá mạnh, cả đội chạy thoát thân."},
	{"k": "bay", "chi": "A", "ten": "Hành lang đầy bẫy", "duoc": "Vượt bẫy nhẹ nhàng.", "hong": "Giẫm phải bẫy chông."},
	{"k": "phep", "chi": "I", "ten": "Cánh cửa phong ấn ma pháp", "duoc": "Giải được phong ấn, hút lấy Mana bên trong.", "hong": "Phong ấn phản lại, cả đội choáng váng."}]

## hp, atk, def, res, spd (đòn/giây), chạy, tầm
const QUAI := {
	"goblin": {"ten": "Goblin", "hp": 70, "atk": 9, "def": 2, "res": 2, "spd": .9, "chay": 34, "tam": 1, "cap": 4, "gia": 1.0},
	"skeleton": {"ten": "Skeleton", "hp": 95, "atk": 11, "def": 26, "res": 2, "spd": .75, "chay": 26, "tam": 1, "cap": 5, "gia": 1.5},
	"slime": {"ten": "Slime", "hp": 120, "atk": 8, "def": 8, "res": 4, "spd": .7, "chay": 20, "tam": 1, "cap": 4, "gia": 1.5},
	"orc": {"ten": "Orc Raider", "hp": 190, "atk": 24, "def": 10, "res": 4, "spd": .65, "chay": 28, "tam": 1, "cap": 7, "gia": 2.8},
	"wolf": {"ten": "Werewolf", "hp": 130, "atk": 17, "def": 6, "res": 6, "spd": 1.3, "chay": 62, "tam": 1, "cap": 6, "gia": 2.4},
	"mimic": {"ten": "Mimic", "hp": 170, "atk": 20, "def": 18, "res": 10, "spd": .7, "chay": 16, "tam": 1, "cap": 6, "gia": 2.2},
	"mage": {"ten": "Dark Mage", "hp": 100, "atk": 25, "def": 4, "res": 22, "spd": .6, "chay": 24, "tam": 5, "phep": true, "cap": 8, "gia": 2.8},
	"troll": {"ten": "Troll", "hp": 420, "atk": 24, "def": 12, "res": 6, "spd": .5, "chay": 20, "tam": 1, "cap": 9, "gia": 4.5, "hoi": .015},
	"demon": {"ten": "Demon", "hp": 300, "atk": 40, "def": 16, "res": 24, "spd": .7, "chay": 30, "tam": 4, "phep": true, "cap": 11, "gia": 6.0}}

const VK := {"sword": ["Sword", "weapon"], "staff": ["Staff", "weapon"], "bow": ["Bow", "weapon"], "dagger": ["Dagger", "weapon"], "helm": ["Iron Helm", "head"], "hood": ["Scout Hood", "head"], "armor": ["Plate Armor", "body"], "robe": ["Mage Robe", "body"],
	"apron": ["Apron of Chef", "body"], "ring": ["Ring of Mana", "acc"], "boots": ["Boots of Swiftness", "acc"], "charm": ["Merchant's Charm", "acc"]}
const VK_MO := {"sword": "Cân bằng công thủ, hợp Warrior", "staff": "Tăng phép, hợp Magician", "bow": "Đánh xa, hợp Hunter", "dagger": "Chí mạng và né tránh, hợp Thief", "helm": "Giáp đầu", "hood": "Tăng Cảm nhận", "armor": "Nhiều giáp và HP", "robe": "Kháng phép", "apron": "Nấu ăn nhanh hơn", "ring": "Tăng Mana sản xuất", "boots": "Tăng tốc độ phục vụ", "charm": "Tăng Gold khi phục vụ"}
const O_DO := {"weapon": "Vũ khí", "head": "Đầu", "body": "Thân", "acc1": "Phụ kiện 1", "acc2": "Phụ kiện 2"}
const RANG := ["Bronze", "Silver", "Gold", "Platinum", "Diamond", "Master", "Grandmaster", "Legend"]
const RANG_VN := ["Đồng", "Bạc", "Vàng", "Bạch Kim", "Kim Cương", "Cao Thủ", "Đại Cao Thủ", "Huyền Thoại"]

const PHO_BAN := {
	"gold": ["Gold Vault", "Gold", ["goblin", "mimic"]], "mana": ["Mana Sanctum", "Mana", ["mage", "slime"]], "hunt": ["Monster Hunting Ground", "Materials", ["wolf", "orc"]],
	"armory": ["Ancient Armory", "Trang bị", ["skeleton", "mimic"]], "alch": ["Alchemy Laboratory", "Nguyên liệu quý", ["slime", "mage"]], "relic": ["Lost Treasury", "Gem và vé tuyển", ["troll", "demon"]]}
const KHO := ["Normal", "Hard", "Elite", "Nightmare", "Hell"]
const KHO_HE := [1.0, 1.9, 3.3, 5.6, 9.0]

const BOSS := {
	"dragon": {"ten": "Ancient Dragon", "mo": "HP rất cao, sát thương diện rộng.", "hp": 24000, "atk": 46, "def": 18, "res": 16, "mau": Color("a53c2c")},
	"lord": {"ten": "Demon Lord", "mo": "Ma pháp mạnh, triệu hồi quái.", "hp": 22000, "atk": 54, "def": 14, "res": 28, "phep": true, "mau": Color("6b2a52")},
	"golem": {"ten": "Titan Golem", "mo": "Phòng thủ vật lý cực cao.", "hp": 20000, "atk": 48, "def": 85, "res": 8, "mau": Color("7d776c")},
	"hydra": {"ten": "Abyssal Hydra", "mo": "Nhiều đầu, có khả năng hồi phục.", "hp": 23000, "atk": 42, "def": 16, "res": 16, "hoi": .0025, "mau": Color("2f6f68")},
	"lich": {"ten": "Lich King", "mo": "Điều khiển Undead.", "hp": 21000, "atk": 52, "def": 22, "res": 30, "phep": true, "mau": Color("4b5f86")},
	"world": {"ten": "World Eater", "mo": "Boss cấp độ thế giới.", "hp": 70000, "atk": 75, "def": 34, "res": 34, "mau": Color("3a2350")}}

const NGHIEN := {
	"gia_vi": ["Bí quyết gia vị", "Giá món ăn +15%", 60], "bep_lua": ["Bếp lửa rồng", "Nấu nhanh hơn 20%", 90], "gieo": ["Hạt giống Dungeon", "Food và Water +25%", 80], "mana_loc": ["Mạch Mana", "Mana sản xuất +25%", 110],
	"giap": ["Huấn luyện chiến trận", "HP và sát thương cả đội +10%", 160], "ban_do": ["Bản đồ hầm ngục", "Chiến lợi phẩm Expedition +25%", 150], "tuong": ["Tường gia cố", "Phòng bền hơn 60% khi bị Raid", 130], "kho": ["Mở rộng kho", "Sức chứa tài nguyên +40%", 120]}

const SU_KIEN_QUAN := {
	"le": ["Dragon Festival", "Lượng khách tăng mạnh."], "hoi": ["Adventurer Convention", "Tuyển dụng giảm 30% và dễ ra hàng hiếm."], "doan": ["Merchant Caravan", "Cửa hàng giảm giá 40%."],
	"dicu": ["Monster Migration", "Expedition thêm 40% chiến lợi phẩm, Raid tới sớm hơn."], "tiec": ["Royal Banquet", "Nhiều quý tộc ghé quán."], "vo": ["Dungeon Break", "Một đợt Monster Raid lớn đang tới!"]}
const HUONG := {
	"adv": ["Adventurer Tavern", "Thêm khách Adventurer, chiến lợi phẩm Expedition +20%."], "magic": ["Magical Restaurant", "Mana +25%, thêm khách Mage."], "royal": ["Royal Restaurant", "Thêm khách Noble, giá món +12%."],
	"monster": ["Monster Cuisine", "Nguyên liệu đặc biệt +40%, thêm khách Monster."], "battle": ["Battle Tavern", "HP và sát thương +10%, Arena Coin +25%."]}

## Điều kiện để lên cấp tiếp theo: [loại, giá trị, mô tả]
const LEN_CAP := {
	1: [["khach", 6, "Phục vụ 6 khách"], ["rep", 6, "Reputation 6"]],
	2: [["phong", "mana", "Xây Mana Room"], ["phong", "bedroom", "Xây Bedroom"], ["khach", 18, "Phục vụ 18 khách"], ["rep", 10, "Reputation 10"]],
	3: [["phong", "recruit", "Xây Recruitment Room"], ["nguoi", 5, "Có 5 nhân viên"], ["khach", 35, "Phục vụ 35 khách"], ["rep", 15, "Reputation 15"]],
	4: [["exp", 2, "Hoàn thành 2 Expedition"], ["khach", 60, "Phục vụ 60 khách"], ["rep", 21, "Reputation 21"]],
	5: [["phong", "guard", "Xây Guard Room"], ["raid", 1, "Đẩy lùi 1 Monster Raid"], ["rep", 28, "Reputation 28"]],
	6: [["ren", 1, "Rèn 1 trang bị ở Blacksmith"], ["capnv", 6, "Có nhân viên cấp 6"], ["rep", 35, "Reputation 35"]],
	7: [["arena", 2, "Thắng 2 trận Arena"], ["khach", 240, "Phục vụ 240 khách"], ["rep", 42, "Reputation 42"]],
	8: [["phoban", 3, "Vượt 3 Daily Dungeon"], ["capnv", 10, "Có nhân viên cấp 10"], ["rep", 50, "Reputation 50"]],
	9: [["boss", 12000, "Gây 12000 sát thương lên Raid Boss"], ["raid", 4, "Đẩy lùi 4 Monster Raid"], ["rep", 58, "Reputation 58"]],
	10: [["phong", "vip", "Xây VIP Dining"], ["phong", "guild", "Xây Guild Hall"], ["khach", 500, "Phục vụ 500 khách"], ["rep", 66, "Reputation 66"]]}
const MO_KHOA := {2: "Mana Room, Bedroom, Water Room, Farm Room, Magic Lighting", 3: "Recruitment Room, Food Storage, món Mana Soup", 4: "Dungeon Expedition, Reception, Hospital", 5: "Guard Room, Monster Raid, Bar, Workshop, Research Room", 6: "Blacksmith, Training Room, tháp phòng thủ, chọn hướng phát triển", 7: "Arena 3v3, Alchemy Lab, Armory", 8: "Daily Dungeon, Magic Tower, Enchanting Room", 9: "Raid Boss, Dragon Nest, Trophy Room", 10: "VIP Dining, Guild Hall", 11: "Abyssal Rift"}

const NHIEM_VU := [["khach", 20, "Phục vụ 20 khách", 10], ["thu", 600, "Thu 600 Gold từ khách", 10], ["exp", 1, "Hoàn thành 1 Expedition", 10], ["tran", 2, "Đánh 2 trận ở tab Chiến đấu hoặc Daily Dungeon", 15], ["nangcap", 1, "Nâng cấp hoặc xây 1 phòng", 10]]

const TEN_NV := ["Alden", "Brina", "Corin", "Dalia", "Edrin", "Fenna", "Garrik", "Hilda", "Ivor", "Jora", "Kael", "Lysa", "Milo", "Nessa", "Orin", "Petra", "Quill", "Runa", "Soren", "Tilda", "Ulric", "Vera", "Wren", "Yara", "Zeph", "Bram", "Cleo", "Doran", "Elva", "Finn", "Greta", "Hask", "Isolde", "Jasper", "Kira", "Luthor", "Maeve", "Nyx", "Odette", "Perrin", "Rosk", "Selene", "Thorn", "Vesper"]
