extends Node2D
# Лес Нифльхейма v7 — пиксельная idle-игра про викингов (Godot 4.3+)
# Большой мир с рекой, настоящие рубщики, мосты, навыки на реликвиях, руны за подвиги.

const W := 28
const H := 40
const TS := 24
const GY0 := 40
const SAVE := "user://nifl.json"
const VER := 8
const TREE_R := 12.0
const WORLD_W := 672.0
const WORLD_H := 960.0
const HALL_X := 14
const HALL_Y := 21

const BG := Color("0d1316")
const TXT := Color("efe6cf")
const MUT := Color("a89f88")
const BAD := Color("e0604a")
const SEL := Color("f3b64a")
const GOLDC := Color("e0b848")
const CYAN := Color("7fe8f0")
const RED := Color("a83a24")
const WHITE := Color(1, 1, 1)
const PAL := {"G": Color("3f8a4a"), "w": Color("8a5a2b"), "s": Color("8a8f94"), "o": Color("c0902a"), "u": Color("55d0e0")}

const ASSETS := ["t_pine0", "t_pine1", "t_pine0s", "t_pine1s", "t_oak", "t_rock", "t_rocks",
	"floor0", "floor1", "floor2", "stump0", "stump1", "stump2", "water", "plot0", "plot1", "plot2",
	"b_c", "b_h", "b_l", "b_f", "b_r", "b_t", "b_s", "b_d", "ship_mine", "ship_enemy",
	"vill0", "vill1", "vill2", "vill3", "fire", "bridge_v", "bridge_h", "relic",
	"ic_w", "ic_i", "ic_f", "ic_g", "ic_u", "ic_h", "ic_r", "ic_n", "ic_s", "ui_hud", "b_w", "raider", "hw", "hi", "hf", "hg"]

# ---------- данные ----------
const B := {
	"h": {"n": "Хижина", "w": 15, "i": 0, "d": "жильё +2"},
	"l": {"n": "Длин.дом", "w": 70, "i": 5, "d": "жильё +6"},
	"f": {"n": "Кузня", "w": 45, "i": 0, "d": "+0.4 жел/с"},
	"r": {"n": "Руны", "w": 35, "i": 10, "d": "+0.05 слав/с"},
	"d": {"n": "Драккар", "w": 110, "i": 30, "d": "поход, берег"},
	"t": {"n": "Хоф", "w": 60, "i": 10, "d": "даёт богов"},
	"s": {"n": "Рыбак", "w": 28, "i": 0, "d": "+0.5 еды, берег"},
	"w": {"n": "Склад", "w": 45, "i": 0, "d": "вмест. +600"},
}
const ORDER := ["h", "l", "f", "r", "d", "t", "s", "w"]
const SPRH := {"c": 32, "h": 24, "l": 28, "f": 26, "r": 32, "t": 32, "s": 24, "d": 28, "w": 24}
const SHORE := ["s", "d"]
const FRIENDS := {"h": ["h", "l"], "l": ["h", "l"], "f": ["h", "l"], "r": ["t", "r"], "t": ["r"], "s": ["s", "h"], "d": ["f"]}
const GODS := [
	["thor", "Тор", 40, 5, "рубка x1.5"],
	["odin", "Один", 30, 15, "слава x2"],
	["freya", "Фрейя", 30, 10, "железо x2"],
]
const UPG := [
	{"id": "axe", "n": "Топор", "d": "+25% урон", "w": 60, "i": 12},
	{"id": "mail", "n": "Кольчуга", "d": "+25% защита", "w": 45, "i": 25},
	{"id": "skald", "n": "Скальд", "d": "+25% слава", "w": 70, "i": 8},
	{"id": "keel", "n": "Киль", "d": "+10% походы", "w": 80, "i": 20},
]
const SKILL_BR := ["Лесоруб", "Воин", "Мореход", "Мудрость"]
const SKILLS := [
	{"id": "a1", "br": 0, "n": "Острая|секира", "c": 1, "d": "+30% урона топора|у рубщиков и у вас"},
	{"id": "a2", "br": 0, "n": "Крепкие|руки", "c": 2, "d": "Рубщики бьют на 25%|чаще"},
	{"id": "a3", "br": 0, "n": "Дубовый|дар", "c": 3, "d": "Дубы и камни дают|вдвое больше"},
	{"id": "a4", "br": 0, "n": "Гнев|леса", "c": 5, "d": "Ярость дольше и|удар x4"},
	{"id": "b1", "br": 1, "n": "Щитовая|стена", "c": 1, "d": "+30% к защите|деревни"},
	{"id": "b2", "br": 1, "n": "Копей-|щики", "c": 2, "d": "Деревня бьёт врага|на 60% сильнее"},
	{"id": "b3", "br": 1, "n": "Трофеи|набегов", "c": 3, "d": "Добыча за отбитый|набег x2"},
	{"id": "b4", "br": 1, "n": "Вален-|тина", "c": 5, "d": "Вражеский корабль|слабее на 35%"},
	{"id": "c1", "br": 2, "n": "Крепкий|киль", "c": 1, "d": "+15% к шансу|походов"},
	{"id": "c2", "br": 2, "n": "Богатая|добыча", "c": 2, "d": "Добыча походов|x1.5"},
	{"id": "c3", "br": 2, "n": "Мосто-|строй", "c": 3, "d": "Мосты вдвое дешевле,|рыбаки +50%"},
	{"id": "c4", "br": 2, "n": "Рунный|компас", "c": 5, "d": "Реликвии на карте;|походы ищут реликвии"},
	{"id": "d1", "br": 3, "n": "Дар|Одина", "c": 1, "d": "Благословения богов|дольше на 50%"},
	{"id": "d2", "br": 3, "n": "Песнь|скальда", "c": 2, "d": "+30% к славе"},
	{"id": "d3", "br": 3, "n": "Прорица-|ние", "c": 3, "d": "Реликвии находятся|вдвое чаще"},
	{"id": "d4", "br": 3, "n": "Нити|Норн", "c": 5, "d": "+40% осколков за|Рагнарёк, пир дешевле"},
]
const MUP := [
	{"id": "m1", "n": "Закалённая секира", "d": "+10% урона за уровень", "c": 2},
	{"id": "m2", "n": "Наследие предков", "d": "Старт: +60 дерева за ур.", "c": 2},
	{"id": "m3", "n": "Зоркий глаз", "d": "+25% шанс реликвий", "c": 3},
	{"id": "m4", "n": "Лёгкая рука", "d": "Лес мягче на 6% за ур.", "c": 3},
	{"id": "m5", "n": "Дружина героев", "d": "+1 место в жилье за ур.", "c": 4},
	{"id": "m6", "n": "Волны судьбы", "d": "+12% добычи набегов", "c": 3},
]
const SHOP := [
	{"id": "wood", "n": "Мешок дров", "d": "Дерево за ~10 минут работы", "p": 4, "lim": 0},
	{"id": "iron", "n": "Сундук с рудой", "d": "Железо за ~10 минут", "p": 6, "lim": 0},
	{"id": "mead", "n": "Бочка мёда", "d": "Еда за ~10 минут", "p": 4, "lim": 0},
	{"id": "gods", "n": "Милость богов", "d": "Все благословения на 5 мин", "p": 12, "lim": 0},
	{"id": "hour", "n": "Песочные часы Норн", "d": "Добыча за 1 час времени", "p": 30, "lim": 0},
	{"id": "slot", "n": "Место в дружине", "d": "+2 места в жилье навсегда", "p": 15, "lim": 6},
	{"id": "raven", "n": "Золотой ворон", "d": "+15% дерева навсегда", "p": 25, "lim": 4},
	{"id": "relic", "n": "Совет вёльвы", "d": "Реликвия: за этот мир", "p": 25, "lim": 3},
]
# [id, название, описание, показатель, цель, награда-руны]
const ACH := [
	["f10", "Первые щепки", "Срубить 10 деревьев", "felled", 10, 2],
	["f100", "Дровосек", "Срубить 100 деревьев", "felled", 100, 3],
	["f500", "Лесоруб", "Срубить 500 деревьев", "felled", 500, 6],
	["f2500", "Повелитель чащи", "Срубить 2500 деревьев", "felled", 2500, 12],
	["h5", "Бригадир", "Нанять 5 рубщиков", "hired", 5, 3],
	["h20", "Артель", "Нанять 20 рубщиков", "hired", 20, 7],
	["h50", "Великая дружина", "Нанять 50 рубщиков", "hired", 50, 15],
	["b10", "Деревня", "Построить 10 зданий", "built", 10, 3],
	["b40", "Градостроитель", "Построить 40 зданий", "built", 40, 8],
	["mv5", "Переселенец", "Переставить здания 5 раз", "moved", 5, 3],
	["up5", "Мастер-плотник", "Улучшить здания 5 раз", "upgraded", 5, 4],
	["lv3", "Вершина мастерства", "Здание 3 уровня", "lv3", 1, 5],
	["br1", "Мостостроитель", "Построить мост", "bridges", 1, 3],
	["br10", "Покоритель реки", "Построить 10 мостов", "bridges", 10, 7],
	["rl1", "Находка", "Найти реликвию", "relics", 1, 4],
	["rl10", "Охотник за древностями", "Найти 10 реликвий", "relics", 10, 10],
	["sk8", "Ученик скальда", "Изучить 8 навыков", "skills", 8, 8],
	["sk16", "Древо мудрости", "Изучить все навыки", "skills", 16, 20],
	["rd3", "Щит фьорда", "Отбить 3 набега", "raids", 3, 3],
	["rd15", "Неприступный", "Отбить 15 набегов", "raids", 15, 8],
	["ex3", "Мореход", "3 удачных похода", "exps", 3, 3],
	["ex15", "Покоритель морей", "15 удачных походов", "exps", 15, 8],
	["bl1", "Угодный богам", "Первое благословение", "blessed", 1, 2],
	["bl25", "Любимец богов", "25 благословений", "blessed", 25, 6],
	["fs1", "Хозяин пира", "Устроить пир", "feasts", 1, 2],
	["fs10", "Пировальщик", "Устроить 10 пиров", "feasts", 10, 5],
	["bk1", "Берсерк", "Впасть в ярость", "berserk", 1, 2],
	["bk25", "Неистовый", "Впасть в ярость 25 раз", "berserk", 25, 6],
	["rk2", "Ярл", "Титул Ярл", "rank", 2, 3],
	["rk4", "Конунг", "Титул Конунг", "rank", 4, 6],
	["rk7", "Вальхалла", "Достичь Вальхаллы", "rank", 7, 20],
	["rb1", "Рагнарёк", "Первое перерождение", "rebirths", 1, 10],
	["rb5", "Вечный цикл", "5 перерождений", "rebirths", 5, 25],
	["wd", "Горы дров", "5000 дерева разом", "maxwood", 5000, 5],
	["tm1", "Долгая ночь", "Играть 1 час", "playtime", 3600, 5],
	["tm10", "Сага о лесе", "Играть 10 часов", "playtime", 36000, 15],
]
const RANKS := [0, 100, 300, 800, 2000, 5000, 12000, 30000]
const RANK_NAMES := ["Бонд", "Хёвдинг", "Ярл", "Херсир", "Конунг", "Верх.конунг", "Эйнхерий", "Вальхалла"]
const RELIC_NAMES := ["Рог Хеймдалля", "Браслет Брисингов", "Амулет Тора", "Кольцо Драупнир", "Шлем Ужаса", "Руна Одина", "Клык Фенрира", "Фибула Фрейи", "Щит валькирии", "Чаша мёда поэзии"]
const SEASONS := ["Весна", "Лето", "Осень", "Зима"]
const TABS := ["Стройка", "Люди", "Навыки", "Дела", "Подвиги", "Лавка", "Судьба"]
const RATE := 22050
const MRATE := 8000
const SCALE := [220.0, 261.63, 293.66, 329.63, 392.0, 440.0, 523.25]
const MEL := [0, -1, 2, 3, 4, 3, 2, -1, 1, -1, 2, 3, 2, 1, 0, -1, 3, -1, 4, 5, 4, 3, 2, -1, 5, 4, 3, 2, 1, 2, 0, -1, 0, -1, -1, 2, 3, 2, 1, 0]
const RAID_TIME := 16.0
const SWING := 0.7
const ERA_LEN := 480.0
const TREE_BASE := {"T": 7.0, "O": 11.0, "M": 12.0}
const ROMAN := ["0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX", "XXI", "XXII", "XXIII", "XXIV", "XXV", "XXVI", "XXVII", "XXVIII", "XXIX", "XXX"]
const RANK_PERKS := [
	["Простой бонд: привилегий пока нет."],
	["+2 места в жилье", "+5% к добыче дерева"],
	["Защита деревни +20%", "Походы удачнее на 10%"],
	["Склад больше на 500", "Найм дешевле на 10%", "Открыт Рагнарёк"],
	["Благословения дольше на 25%", "Пир вдвое дешевле"],
	["+15% ко всей добыче", "Ярость дольше на 3 с"],
	["Рубщики бьют на 20% чаще", "Реликвии находятся чаще"],
	["+25% ко всей добыче", "Вершина славы: вы в Вальхалле"],
]
const RANK_GIFT := [[0, 0], [1, 0], [0, 2], [1, 0], [1, 3], [0, 5], [2, 0], [0, 10]]
const VOY := {
	"storm": {"t": "Шторм!", "d": "Волны бьют по борту, парус трещит.", "a": "Переждать", "b": "Сквозь бурю"},
	"isle": {"t": "Чужой берег", "d": "Впереди селение. Торговать или грабить?", "a": "Торговать", "b": "Грабить"},
	"ship": {"t": "Вражеский драккар", "d": "Враги преграждают путь.", "a": "Уйти", "b": "Абордаж!"},
	"mound": {"t": "Древний курган", "d": "В тумане мерцает курган с рунами.", "a": "Плыть дальше", "b": "Раскопать"},
	"fog": {"t": "Густой туман", "d": "Корабль сбился с курса.", "a": "Ждать", "b": "Грести наугад"},
	"whale": {"t": "Кит у борта", "d": "Знак богов. Принести дар?", "a": "Плыть дальше", "b": "Дар: 15 дерева"},
}
const SKILL_X := [4, 48, 92, 136]

# ---------- состояние ----------
var VH := 320
var scroll := Vector2.ZERO
var scroll_to := Vector2(-1, -1)
var scroll_vel := Vector2.ZERO
var OXf := 0.0
var OYf := 40.0
var mini_t := 0.0

var tex := {}
var sb := {}
var grid: Array = []
var tb := {}
var tree_n := 0
var relic_sites: Array = []
var reach := {}
var comp := {}
var free := {}
var marks: Array = []
var stumps: Array = []
var vill: Array = []
var popups: Array = []
var fx: Array = []
var wx: Array = []
var anim := {}
var mark_mode := false

var wood := 0.0
var iron := 0.0
var food := 0.0
var glory := 0.0
var relics := 0
var runes := 0
var skills := {}
var upg := {"axe": 0, "mail": 0, "skald": 0, "keel": 0}
var bless := {"thor": 0.0, "odin": 0.0, "freya": 0.0}
var stats := {"felled": 0}
var meta := {"shards": 0, "rebirths": 0, "mup": {}, "shop": {}, "ach": [], "claimed": [], "st": {}}
var age := 0.0
var enemy_t := 160
var ev_t := 60
var exp_cd := 0
var exp_t := 0
var feast := 0.0
var regrow_t := 0.0
var won := false
var last_rank := 0
var combo := 0
var combo_t := 0.0
var berserk := 0.0
var raid_on := false
var raid_hp := 0.0
var raid_max := 1.0
var raid_t := 0.0
var wps := 0.0
var gained := 0.0
var sel := -1
var move_from := -1
var tab := 0
var skill_sel := -1
var list_scroll := 0.0
var vt := 0.0
var shake := 0.0
var flash := 0.0
var flash_col := Color(0.8, 0.1, 0.1)
var wx_acc := 0.0
var smoke_t := 0.0
var msg := "Рубите деревья вокруг поляны. Листайте карту пальцем."
var tmr := 0.0
var save_t := 0.0
var font: Font
var muted := false
var reset_arm := false
var rag_arm := false
var sfx_players := {}
var music: AudioStreamPlayer
var mthread: Thread
var pressing := false
var dragging := false
var press_pos := Vector2.ZERO
var last_pos := Vector2.ZERO
var cur_pos := Vector2.ZERO
var hall_k := 0
var modal := {}
var modal_q: Array = []
var last_era := 0
var capc := 600.0
var cap_warn := 0.0
var hungry := false
var exp_kind := 0
var exp_total := 28
var exp_mult := 1.0
var exp_events: Array = []
var voy_used: Array = []
var raid_phase := 0
var raiders: Array = []
var land_pt := Vector2.ZERO
var horn_cd := 0.0
var raid_n := 0
var raid_kills := 0
var raid_lost := 0
var startup_error := ""

func set_xf(p: Vector2) -> void:
	cur_pos = p
	draw_set_transform(p * 2.0, 0.0, Vector2(2.0, 2.0))

func _load_png_texture(asset_name: String) -> Texture2D:
	# Загружаем PNG напрямую с диска: это не зависит от .godot/imported
	# и от того, успел ли редактор создать импортированный ресурс.
	var path := ProjectSettings.globalize_path("res://art/%s.png" % asset_name)
	var img := Image.new()
	var err := img.load(path)
	if err != OK:
		push_error("[NIFL] PNG load failed: %s (код %d)" % [path, err])
		return null
	return ImageTexture.create_from_image(img)

func _ready() -> void:
	print("[NIFL] Инициализация проекта...")
	var f = load("res://fonts/ArkPixel12.ttf")
	if f is FontFile:
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		font = f
	else:
		font = ThemeDB.fallback_font
	for a in ASSETS:
		var loaded: Texture2D = _load_png_texture(a)
		if loaded == null:
			startup_error = "Не удалось загрузить art/%s.png. Проверьте папку проекта и файл." % a
			push_error("[NIFL] " + startup_error)
			queue_redraw()
			return
		tex[a] = loaded
	print("[NIFL] Основные текстуры загружены: %d" % ASSETS.size())
	var eim: Image = tex["ship_enemy"].get_image()
	if eim == null:
		startup_error = "Не удалось прочитать изображение ship_enemy.png"
		push_error("[NIFL] " + startup_error)
		queue_redraw()
		return
	eim.flip_x()
	tex["ship_enemy_r"] = ImageTexture.create_from_image(eim)
	for vi in 4:
		var src: Image = tex["vill%d" % vi].get_image()
		var dst := Image.create(40, 14, false, Image.FORMAT_RGBA8)
		for fr in 4:
			var piece := src.get_region(Rect2i(fr * 10, 0, 10, 14))
			piece.flip_x()
			dst.blit_rect(piece, Rect2i(0, 0, 10, 14), Vector2i(fr * 10, 0))
		tex["vill%d_f" % vi] = ImageTexture.create_from_image(dst)
	var rsrc: Image = tex["raider"].get_image()
	var rdst := Image.create(40, 14, false, Image.FORMAT_RGBA8)
	for fr in 4:
		var rp := rsrc.get_region(Rect2i(fr * 10, 0, 10, 14))
		rp.flip_x()
		rdst.blit_rect(rp, Rect2i(0, 0, 10, 14), Vector2i(fr * 10, 0))
	tex["raider_f"] = ImageTexture.create_from_image(rdst)
	for e in [["panel", "ui_panel", 6], ["on", "ui_btn_on", 4], ["off", "ui_btn_off", 4], ["ton", "ui_tab_on", 3], ["toff", "ui_tab_off", 3]]:
		var s := StyleBoxTexture.new()
		s.texture = _load_png_texture(e[1])
		if s.texture == null:
			startup_error = "Не удалось загрузить art/%s.png" % e[1]
			push_error("[NIFL] " + startup_error)
			queue_redraw()
			return
		s.set_texture_margin_all(e[2])
		sb[e[0]] = s
	print("[NIFL] Спрайты персонажей подготовлены")
	make_audio()
	update_layout()
	print("[NIFL] Звук и интерфейс инициализированы")
	if not load_game():
		meta = {"shards": 0, "rebirths": 0, "mup": {}, "shop": {}, "ach": [], "claimed": [], "st": {}}
		new_game()
	last_rank = rank()
	AudioServer.set_bus_mute(0, muted)
	print("[NIFL] Запуск завершён. Деревьев: %d, объектов карты: %d" % [tree_n, grid.size()])
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()

func view_h() -> float:
	return float(VH - 124)

func max_scroll() -> Vector2:
	return Vector2(maxf(0.0, WORLD_W - 180.0), maxf(0.0, WORLD_H - view_h()))

func clamp_scroll() -> void:
	var m := max_scroll()
	scroll = Vector2(clampf(scroll.x, 0.0, m.x), clampf(scroll.y, 0.0, m.y))

func update_layout() -> void:
	VH = maxi(320, int(get_viewport_rect().size.y / 2.0))
	clamp_scroll()
	OXf = -scroll.x
	OYf = GY0 - scroll.y

func center_on(wp: Vector2) -> void:
	scroll = Vector2(wp.x - 90.0, wp.y - view_h() / 2.0)
	clamp_scroll()
	update_layout()

# ---------- мир ----------
func river_c(cx: float) -> float:
	return 13.5 + 1.5 * sin(cx * 0.45) + 0.8 * sin(cx * 0.17 + 1.0)

func is_water_cell(x: int, y: int) -> bool:
	return absf(y + 0.5 - river_c(x + 0.5)) < 1.25

func tile_pos(k: int) -> Vector2:
	return Vector2((k % W) * TS, (k / W) * TS)

func tile_center(k: int) -> Vector2:
	return tile_pos(k) + Vector2(TS / 2, TS / 2)

func cell_of(px: float, py: float) -> int:
	var cx := int(floor(clampf(px, 0.0, WORLD_W - 1.0) / TS))
	var cy := int(floor(py / TS))
	if cy < 0 or cy >= H:
		return -1
	return cy * W + cx

func nbrs(k: int) -> Array:
	var out: Array = []
	var x := k % W
	var y := k / W
	if x > 0:
		out.append(k - 1)
	if x < W - 1:
		out.append(k + 1)
	if y > 0:
		out.append(k - W)
	if y < H - 1:
		out.append(k + W)
	return out

func new_game() -> void:
	wood = 0.0
	iron = 0.0
	food = 0.0
	glory = 0.0
	relics = 0
	skills = {}
	for key in upg:
		upg[key] = 0
	for key in bless:
		bless[key] = 0.0
	stats = {"felled": 0}
	age = 0.0
	enemy_t = 160
	ev_t = 60
	exp_cd = 0
	exp_t = 0
	feast = 0.0
	won = false
	last_rank = 0
	combo = 0
	berserk = 0.0
	raid_on = false
	sel = -1
	move_from = -1
	mark_mode = false
	wps = 0.0
	hungry = false
	raid_phase = 0
	raiders.clear()
	exp_kind = 0
	exp_mult = 1.0
	exp_events.clear()
	last_era = 0
	fx.clear()
	wx.clear()
	vill.clear()
	popups.clear()
	anim.clear()
	stumps.clear()
	marks.clear()
	tb.clear()
	tree_n = 0
	grid = []
	for k in W * H:
		grid.append({"t": "~" if is_water_cell(k % W, k / W) else "E", "lv": 1})
	hall_k = HALL_Y * W + HALL_X
	grid[hall_k] = {"t": "c", "lv": 1}
	update_layout()
	gen_trees([hall_k, hall_k - 1, hall_k + 1, hall_k - W, hall_k + W])
	gen_relics()
	refresh_reach()
	refresh_all_free()
	center_on(tile_center(hall_k))
	var mm: int = mup("m2")
	wood = 60.0 * mm
	iron = 10.0 * mm
	food = 60.0
	refresh_cap()
	msg = "Рубите деревья вокруг поляны. Листайте карту пальцем."

func depth_of(px: float, py: float) -> float:
	return Vector2(px / TS - HALL_X - 0.5, py / TS - HALL_Y - 0.5).length()

func pick_type(dist: float) -> String:
	var r := randf() * 100.0
	if dist > 5.0 and r < 2.0 + minf(dist * 0.25, 5.0):
		return "M"
	if dist > 4.0 and r < 8.0 + minf(dist * 0.5, 9.0):
		return "O"
	return "T"

func make_tree(px: float, py: float, ty: String) -> Dictionary:
	var df := 1.0 + depth_of(px, py) / 14.0
	var base: float = TREE_BASE[ty]
	return {"x": px, "y": py, "t": ty, "hp": base * df, "mx": base * df, "df": df, "v": randi() % 2, "k": 0, "c": -1, "m": false, "dead": false, "nr": false}

func add_tree(t: Dictionary) -> void:
	var k := cell_of(t.x, t.y - 1.0)
	t.k = k
	if not tb.has(k):
		tb[k] = []
	tb[k].append(t)
	tree_n += 1

func remove_tree(t: Dictionary) -> void:
	t.dead = true
	if tb.has(t.k):
		tb[t.k].erase(t)
	tree_n -= 1
	marks.erase(t)

func spawn_ok(px: float, py: float, keep: Array) -> bool:
	var k := cell_of(px, py - 1.0)
	if k < 0 or grid[k].t != "E":
		return false
	for kk in keep:
		var o := tile_pos(kk)
		if Rect2(o.x - 7, o.y - 6, TS + 14, TS + 26).has_point(Vector2(px, py)):
			return false
	var cx := k % W
	var cy := k / W
	for dy in range(-1, 3):
		for dx in range(-1, 2):
			var x := cx + dx
			var y := cy + dy
			if x < 0 or x >= W or y < 0 or y >= H:
				continue
			var b: Array = tb.get(y * W + x, [])
			for t in b:
				var ddx: float = t.x - px
				var ddy: float = (t.y - py) * 1.5
				if ddx * ddx + ddy * ddy < TREE_R * TREE_R:
					return false
	return true

func gen_trees(keep: Array) -> void:
	var n := int(WORLD_W * WORLD_H / 20.0)
	for i in n:
		var px := -8.0 + randf() * (WORLD_W + 16.0)
		var py := 8.0 + randf() * (WORLD_H - 8.0)
		if spawn_ok(px, py, keep):
			add_tree(make_tree(px, py, pick_type(depth_of(px, py))))

func gen_relics() -> void:
	relic_sites.clear()
	var tries := 0
	while relic_sites.size() < 24 and tries < 600:
		tries += 1
		var cx := randi() % W
		var cy := randi() % H
		var k := cy * W + cx
		if grid[k].t != "E":
			continue
		var d := Vector2(cx - HALL_X, cy - HALL_Y).length()
		if d < 9.0:
			continue
		var ok := true
		for r in relic_sites:
			if Vector2(r.x - (cx * TS + 12), r.y - (cy * TS + 12)).length() < 5.0 * TS:
				ok = false
		if ok:
			relic_sites.append({"x": cx * TS + 8.0 + randf() * 8.0, "y": cy * TS + 10.0 + randf() * 8.0, "n": relic_sites.size() % RELIC_NAMES.size()})

func trees_in_cells(c0: int, r0: int, c1: int, r1: int) -> Array:
	var out: Array = []
	for r in range(maxi(r0, 0), mini(r1, H - 1) + 1):
		for c in range(maxi(c0, 0), mini(c1, W - 1) + 1):
			var b: Array = tb.get(r * W + c, [])
			out.append_array(b)
	return out

func tree_hit(t: Dictionary, p: Vector2) -> bool:
	if t.t == "M":
		return Rect2(t.x - 11, t.y - 22, 22, 24).has_point(p)
	return Rect2(t.x - 11, t.y - 32, 22, 34).has_point(p)

func tree_at(p: Vector2) -> Dictionary:
	var cx := int(floor(p.x / TS))
	var cy := int(floor(p.y / TS))
	var best: Dictionary = {}
	var by := -1.0
	for t in trees_in_cells(cx - 1, cy, cx + 1, cy + 2):
		if t.y > by and tree_hit(t, p):
			best = t
			by = t.y
	return best

func compute_free(k: int) -> bool:
	if grid[k].t != "E":
		return false
	var o := tile_pos(k)
	var r := Rect2(o.x - 5, o.y - 5, TS + 10, TS + 20)
	var cx := k % W
	var cy := k / W
	for t in trees_in_cells(cx - 1, cy - 1, cx + 1, cy + 1):
		if r.has_point(Vector2(t.x, t.y)):
			return false
	return true

func refresh_all_free() -> void:
	free.clear()
	for k in grid.size():
		free[k] = compute_free(k)

func refresh_near(px: float, py: float) -> void:
	var k := cell_of(px, py - 1.0)
	if k < 0:
		return
	var cx := k % W
	var cy := k / W
	for dy in range(-1, 3):
		for dx in range(-1, 2):
			var x := cx + dx
			var y := cy + dy
			if x >= 0 and x < W and y >= 0 and y < H:
				free[y * W + x] = compute_free(y * W + x)

func cell_free(k: int) -> bool:
	return free.get(k, false)

func relic_exposed(r: Dictionary) -> bool:
	var cx := int(r.x / TS)
	var cy := int(r.y / TS)
	for t in trees_in_cells(cx - 1, cy - 1, cx + 1, cy + 2):
		var dx: float = t.x - r.x
		var dy: float = (t.y - 6.0) - r.y
		if dx * dx + dy * dy < 13.0 * 13.0:
			return false
	return true

# ---------- достижимость и пути ----------
func refresh_reach() -> void:
	reach.clear()
	var q: Array = [hall_k]
	reach[hall_k] = true
	while not q.is_empty():
		var k: int = q.pop_back()
		for j in nbrs(k):
			if not reach.has(j) and grid[j].t != "~":
				reach[j] = true
				q.append(j)
	comp.clear()
	var cid := 0
	for k0 in grid.size():
		var t0: String = grid[k0].t
		if t0 == "~" or t0 == "b" or comp.has(k0):
			continue
		cid += 1
		var q2: Array = [k0]
		comp[k0] = cid
		while not q2.is_empty():
			var k2: int = q2.pop_back()
			for j2 in nbrs(k2):
				var t2: String = grid[j2].t
				if t2 != "~" and t2 != "b" and not comp.has(j2):
					comp[j2] = cid
					q2.append(j2)

func comp_at(p: Vector2) -> int:
	var k := cell_of(p.x, p.y - 1.0)
	return comp.get(k, 0)

func seg_clear(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 4.0) + 1
	for i in range(n + 1):
		var q := a.lerp(b, float(i) / n)
		var k := cell_of(q.x, q.y - 1.0)
		if k < 0 or grid[k].t == "~":
			return false
	return true

func path_to(from: Vector2, to: Vector2) -> Array:
	if seg_clear(from, to):
		return [to]
	var sk := cell_of(from.x, from.y - 1.0)
	var gk := cell_of(to.x, to.y - 1.0)
	if sk < 0 or gk < 0:
		return []
	var prev := {sk: -1}
	var q: Array = [sk]
	var qi := 0
	var found := false
	while qi < q.size():
		var k: int = q[qi]
		qi += 1
		if k == gk:
			found = true
			break
		for j in nbrs(k):
			if not prev.has(j) and grid[j].t != "~":
				prev[j] = k
				q.append(j)
	if not found:
		return []
	var cells: Array = []
	var c: int = gk
	while c != -1:
		cells.append(c)
		c = prev[c]
	cells.reverse()
	var pts: Array = [from]
	for k in cells:
		pts.append(tile_center(k))
	pts.append(to)
	var out: Array = []
	var i := 0
	while i < pts.size() - 1:
		var jmax := i + 1
		for j in range(pts.size() - 1, i, -1):
			if seg_clear(pts[i], pts[j]):
				jmax = j
				break
		out.append(pts[jmax])
		i = jmax
	return out

# ---------- правила ----------
var next_wid := 1
var vcen := Vector2.ZERO

func has_skill(id: String) -> bool:
	return skills.has(id)

func mup(id: String) -> int:
	return int(meta.mup.get(id, 0))

func shopn(id: String) -> int:
	return int(meta.shop.get(id, 0))

func st_add(key: String, n: float) -> void:
	meta.st[key] = float(meta.st.get(key, 0.0)) + n

func st_get(key: String) -> float:
	return float(meta.st.get(key, 0.0))

func count(type: String) -> int:
	var n := 0
	for c in grid:
		if c.t == type:
			n += 1
	return n

func cost(type: String, res: String) -> int:
	return int(ceil(B[type][res] * pow(1.17, count(type)) * era_cost()))

func up_cost(type: String, lv: int, res: String) -> int:
	if res == "w":
		return int(ceil((B[type].w * 1.7 * lv + 20 * lv) * era_cost()))
	return int(ceil((B[type].i * 1.7 * lv + 6 * lv) * era_cost()))

func season() -> int:
	return int(age / 60.0) % 4

func rank() -> int:
	var r := 0
	for i in RANKS.size():
		if glory >= RANKS[i]:
			r = i
	return r

func night() -> float:
	var ph := fmod(age + tmr, 120.0) / 120.0
	return clampf(1.0 - absf(ph - 0.8) * 6.0, 0.0, 1.0)

func adj(k: int, type: String) -> int:
	if not FRIENDS.has(type):
		return 0
	var n := 0
	for j in nbrs(k):
		if FRIENDS[type].has(grid[j].t):
			n += 1
	return n

func lvmul(k: int) -> float:
	return 1.0 + 0.5 * (int(grid[k].lv) - 1)

func bm(k: int) -> float:
	return (1.0 + 0.25 * adj(k, grid[k].t)) * lvmul(k)

func is_shore(k: int) -> bool:
	var t: String = grid[k].t
	if t == "~" or t == "b":
		return false
	for j in nbrs(k):
		if grid[j].t == "~":
			return true
	return false

func prod(type: String, base: float) -> float:
	var n := 0.0
	for k in grid.size():
		if grid[k].t == type:
			n += base * bm(k)
	return n

func capacity() -> int:
	var c := 3.0
	for k in grid.size():
		var t: String = grid[k].t
		if t == "h":
			c += (2.0 + (int(grid[k].lv) - 1)) * (1.0 + 0.25 * adj(k, "h"))
		elif t == "l":
			c += (6.0 + 2.0 * (int(grid[k].lv) - 1)) * (1.0 + 0.25 * adj(k, "l"))
	if rank() >= 1:
		c += 2.0
	return int(c) + mup("m5") + 2 * shopn("slot")

func hire_cost() -> int:
	var c := 40.0 * pow(1.15, vill.size()) * era_cost()
	if rank() >= 3:
		c *= 0.9
	return int(ceil(c))

func diff() -> float:
	var d: float = (1.0 + 0.0035 * stats.felled) * pow(1.16, era())
	return d * maxf(0.4, 1.0 - 0.06 * mup("m4"))

func era() -> int:
	return mini(int(age / ERA_LEN), 30)

func era_cost() -> float:
	return 1.0 + 0.1 * era()

func perk_gain() -> float:
	var r := rank()
	if r >= 7:
		return 1.25
	if r >= 5:
		return 1.15
	return 1.0

func cap_res() -> float:
	var c := 600.0
	for k in grid.size():
		if grid[k].t == "w":
			c += 600.0 * (1.0 + 0.6 * (int(grid[k].lv) - 1))
	if rank() >= 3:
		c += 500.0
	return c

func refresh_cap() -> void:
	capc = cap_res()

func clamp_res() -> void:
	wood = minf(wood, capc)
	iron = minf(iron, capc)
	food = minf(food, capc)

func dmg_mult() -> float:
	var m: float = 1.0 + 0.25 * upg.axe
	if has_skill("a1"):
		m *= 1.3
	m *= 1.0 + 0.05 * rank()
	m *= 1.0 + 0.1 * mup("m1")
	if bless.thor > 0.0:
		m *= 1.5
	if feast > 0.0:
		m *= 1.2
	return m

func reward_mult() -> float:
	var m := 1.0 + 0.5 * (diff() - 1.0)
	m *= 1.0 + 0.15 * shopn("raven")
	if rank() >= 1:
		m *= 1.05
	return m * perk_gain()

func swing_rate() -> float:
	var r := SWING
	if has_skill("a2"):
		r *= 1.25
	if rank() >= 6:
		r *= 1.2
	if season() == 3:
		r *= 0.5
	if hungry:
		r *= 0.5
	return r

func berserk_mult() -> float:
	return 4.0 if has_skill("a4") else 3.0

func berserk_time() -> float:
	var t := 10.0 if has_skill("a4") else 6.0
	return t + (3.0 if rank() >= 5 else 0.0)

func tap_power() -> float:
	var p := 1.0 + (1.0 if combo >= 10 else 0.0) + (1.0 if combo >= 20 else 0.0)
	if berserk > 0.0:
		p = berserk_mult()
	return p * dmg_mult()

func iron_mult() -> float:
	var m := 1.0
	if season() == 2:
		m *= 1.25
	if bless.freya > 0.0:
		m *= 2.0
	return m * perk_gain()

func food_mult() -> float:
	return (1.5 if has_skill("c3") else 1.0) * perk_gain()

func glory_mult() -> float:
	var m: float = 1.0 + 0.25 * upg.skald
	if has_skill("d2"):
		m *= 1.3
	if bless.odin > 0.0:
		m *= 2.0
	if feast > 0.0:
		m *= 1.3
	return m * perk_gain()

func regrow_interval() -> float:
	if season() == 3 or bless.freya > 0.0:
		return 0.0
	return 6.0 if season() == 0 else 10.0

func defence() -> float:
	var d: float = (5.0 + count("l") * 8.0 + count("h") * 2.0) * (1.0 + 0.25 * upg.mail)
	if has_skill("b1"):
		d *= 1.3
	if rank() >= 2:
		d *= 1.2
	return d + 4.0 * count("d")

func passive_raid_dps() -> float:
	return defence() / 6.0 * (1.6 if has_skill("b2") else 1.0)

func threat() -> float:
	return (6.0 + 3.0 * era() + stats.felled * 0.003) * pow(1.2, era())

func loot_mult() -> float:
	return (1.0 + 0.12 * mup("m6")) * (2.0 if has_skill("b3") else 1.0)

func exp_chance() -> float:
	var bonus := 0.0
	for k in grid.size():
		if grid[k].t == "d":
			bonus += 0.05 * adj(k, "d")
	if has_skill("c1"):
		bonus += 0.15
	if rank() >= 2:
		bonus += 0.1
	return minf(0.95, 0.5 + 0.1 * count("d") + 0.1 * upg.keel + bonus)

func bless_time() -> float:
	var t := 45.0 + 10.0 * maxi(0, count("t") - 1)
	for k in grid.size():
		if grid[k].t == "t":
			t += 10.0 * adj(k, "t")
	t *= 1.5 if has_skill("d1") else 1.0
	return t * (1.25 if rank() >= 4 else 1.0)

func relic_chance(base: float) -> float:
	var m := 1.0 + 0.25 * mup("m3")
	if has_skill("d3"):
		m *= 2.0
	if rank() >= 6:
		m *= 1.3
	return base * m

func add_wood(x: float) -> void:
	wood += x
	gained += x

func add_iron(x: float) -> void:
	iron += x

func refresh_vc() -> void:
	var sum := Vector2.ZERO
	var n := 0
	for k in grid.size():
		var t: String = grid[k].t
		if t != "E" and t != "~" and t != "b":
			sum += tile_center(k)
			n += 1
	vcen = sum / maxf(float(n), 1.0)

# ---------- рубка ----------
func popup_ok() -> bool:
	return popups.size() < 40

func burst(p: Vector2, col: Color, n: int, spd: float, grav: float) -> void:
	if fx.size() > 220:
		return
	for i in n:
		var a := randf() * TAU
		var v := Vector2(cos(a), sin(a) - 0.8) * spd * randf_range(0.4, 1.0)
		fx.append({"p": p, "v": v, "l": randf_range(0.4, 0.9), "c": col, "g": grav})

func add_popup(p: Vector2, s: String, col := Color(1, 1, 0.6)) -> void:
	if popup_ok():
		popups.append({"p": p, "s": s, "life": 1.0, "c": col})

func hit_tree(t: Dictionary, dmg: float, by_hand: bool) -> void:
	if t.dead:
		return
	t.hp -= dmg / diff()
	var c := Vector2(t.x, t.y - 12.0)
	var ty: String = t.t
	if by_hand:
		var rm := reward_mult()
		if ty == "M":
			add_iron(1.0 * rm)
			add_popup(c, "+%d жел" % maxi(1, int(rm)), Color(1, 0.8, 0.6))
			snd("chop", 4.0)
			burst(c, PAL["s"], 4, 40.0, 90.0)
		else:
			var g := 1.5 * rm * (2.0 if berserk > 0.0 else 1.0)
			add_wood(g)
			add_popup(c, "+%d" % int(g))
			snd("chop", 0.0)
			burst(c, PAL["w"], 4 if berserk <= 0.0 else 8, 40.0, 90.0)
	if t.hp <= 0.0:
		fell_tree(t, by_hand)

func fell_tree(t: Dictionary, by_hand: bool) -> void:
	var c := Vector2(t.x, t.y - 12.0)
	var ty: String = t.t
	var rm := reward_mult()
	remove_tree(t)
	stats.felled += 1
	st_add("felled", 1)
	if ty == "M":
		var ir: float = 8.0 * t.df * rm * (2.0 if has_skill("a3") else 1.0)
		add_iron(ir)
		if by_hand:
			add_popup(c + Vector2(0, -6), "+%d жел" % int(ir), Color(1, 0.8, 0.6))
		burst(c, PAL["s"], 10, 50.0, 90.0)
	else:
		var base := 8.0 if ty == "T" else 26.0
		var wd: float = base * t.df * rm * (2.0 if (ty == "O" and has_skill("a3")) else 1.0)
		add_wood(wd)
		if by_hand:
			add_popup(c + Vector2(0, -6), "+%d" % int(wd))
		elif popup_ok() and randf() < 0.5:
			add_popup(c + Vector2(0, -6), "+%d" % int(wd), Color(0.75, 0.95, 0.7))
		burst(c, PAL["G"] if ty == "T" else PAL["o"], 10, 45.0, 80.0)
		stumps.append({"x": t.x, "y": t.y, "v": randi() % 3})
		if stumps.size() > 140:
			stumps.pop_front()
	var rc := {"T": 0.003, "O": 0.04, "M": 0.03}
	if randf() < relic_chance(rc[ty]):
		gain_relic(c, "")
	snd("fall", 0.0 if by_hand else -14.0)
	refresh_near(t.x, t.y)

func gain_relic(p: Vector2, nm: String) -> void:
	relics += 1
	st_add("relics", 1)
	var name: String = nm if nm != "" else RELIC_NAMES[randi() % RELIC_NAMES.size()]
	add_popup(p, "+1 реликвия", CYAN)
	burst(p, CYAN, 14, 55.0, 30.0)
	burst(p, GOLDC, 10, 45.0, 30.0)
	msg = "Найдена реликвия: %s!" % name
	snd("bless", 0.0)
	flash = 0.3
	flash_col = Color(0.4, 0.9, 1.0)

func hit_combo() -> void:
	combo += 1
	combo_t = 0.0
	if combo >= 25 and berserk <= 0.0:
		berserk = berserk_time()
		combo = 0
		st_add("berserk", 1)
		msg = "ЯРОСТЬ БЕРСЕРКА! Удары в %d раза сильнее!" % int(berserk_mult())
		snd("horn", -4.0)
		flash = 0.4
		flash_col = Color(0.9, 0.35, 0.1)

# ---------- рубщики ----------
func new_worker() -> Dictionary:
	var hp := tile_center(hall_k) + Vector2(randf_range(-6.0, 6.0), TS * 0.35)
	next_wid += 1
	return {"p": hp, "wp": [], "st": "idle", "tr": {}, "sw": 0.0, "col": vill.size() % 4, "w": randf() * 0.6, "id": next_wid}

func hire_worker() -> void:
	var c := hire_cost()
	if vill.size() >= capacity() or wood < c:
		return
	wood -= c
	vill.append(new_worker())
	st_add("hired", 1)
	msg = "Рубщик нанят! Теперь их %d." % vill.size()
	snd("build", 0.0)

func target_ok(t: Dictionary, wid: int) -> bool:
	return not t.dead and not t.nr and t.t != "M" and (t.c == -1 or t.c == wid) and reach.has(t.k)

func find_target(wid: int, from: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd := 1e9
	for t in marks:
		if target_ok(t, wid):
			var d := Vector2(t.x, t.y).distance_to(from)
			if d < bd:
				bd = d
				best = t
	if not best.is_empty():
		return best
	var vk := cell_of(vcen.x, vcen.y)
	var vcx := vk % W
	var vcy := vk / W
	var best_r := -1
	for r in range(0, 48):
		if best_r >= 0 and r > best_r + 1:
			break
		var cells: Array = []
		if r == 0:
			cells.append(Vector2i(vcx, vcy))
		else:
			for dx in range(-r, r + 1):
				cells.append(Vector2i(vcx + dx, vcy - r))
				cells.append(Vector2i(vcx + dx, vcy + r))
			for dy in range(-r + 1, r):
				cells.append(Vector2i(vcx - r, vcy + dy))
				cells.append(Vector2i(vcx + r, vcy + dy))
		for cc in cells:
			if cc.x < 0 or cc.x >= W or cc.y < 0 or cc.y >= H:
				continue
			var b: Array = tb.get(cc.y * W + cc.x, [])
			for t in b:
				if not target_ok(t, wid):
					continue
				var d2 := Vector2(t.x, t.y).distance_to(vcen) + randf() * 10.0
				if d2 < bd:
					bd = d2
					best = t
					if best_r < 0:
						best_r = r
	return best

func assign_target(v: Dictionary) -> void:
	var t := find_target(v.id, v.p)
	if t.is_empty():
		v.w = 2.5
		v.st = "idle"
		return
	var stand := Vector2(t.x + randf_range(-2.0, 2.0), t.y - 1.0)
	var kk := cell_of(stand.x, stand.y - 1.0)
	if kk >= 0 and grid[kk].t == "~":
		stand = Vector2(t.x, t.y - 6.0)
	var pth := path_to(v.p, stand)
	if pth.is_empty():
		t.nr = true
		v.w = 0.4
		v.st = "idle"
		return
	t.c = v.id
	v.tr = t
	v.wp = pth
	v.st = "walk"

func worker_update(v: Dictionary, delta: float) -> void:
	match v.st:
		"idle":
			v.w -= delta
			if v.w <= 0.0:
				assign_target(v)
		"walk":
			if not v.tr.is_empty() and v.tr.dead:
				v.tr = {}
				v.st = "idle"
				v.w = 0.2
				return
			if v.wp.is_empty():
				v.st = "chop"
				v.sw = 0.0
				return
			var tgt: Vector2 = v.wp[0]
			var d: Vector2 = tgt - v.p
			var step := 22.0 * delta
			if d.length() <= step:
				v.p = tgt
				v.wp.pop_front()
				if v.wp.is_empty():
					v.st = "chop"
					v.sw = 0.0
			else:
				v.p += d.normalized() * step
		"chop":
			if v.tr.is_empty() or v.tr.dead:
				v.tr = {}
				v.st = "idle"
				v.w = 0.2
				return
			v.sw += delta * swing_rate()
			if v.sw >= 1.0:
				v.sw -= 1.0
				burst(v.p + Vector2(0, -5), PAL["w"], 2, 25.0, 80.0)
				hit_tree(v.tr, dmg_mult(), false)
				if v.tr.dead:
					v.tr = {}
					v.st = "idle"
					v.w = 0.2

func offline_gain(secs: int) -> void:
	var n := vill.size()
	if n == 0 or secs < 10:
		return
	var df := diff()
	var per_tree := 4.0 * 1.4 * df / dmg_mult() / swing_rate() + 5.0
	var trees_n := int(minf(float(n) * secs / per_tree * 0.7, 300.0))
	var got := 0
	for i in trees_n:
		var t := find_target(-2, vcen)
		if t.is_empty():
			break
		fell_tree(t, false)
		got += 1
	if got > 0:
		msg = "Пока вас не было (%d мин), рубщики срубили %d деревьев." % [secs / 60, got]

# ---------- окна-уведомления ----------
func show_modal(title: String, lines: Array, buttons: Array, timer: float, tag: String) -> void:
	var m := {"title": title, "lines": lines, "buttons": buttons, "t": timer, "tt": maxf(timer, 0.01), "tag": tag}
	if modal.is_empty():
		modal = m
	else:
		modal_q.append(m)

func close_modal() -> void:
	modal = {}
	if not modal_q.is_empty():
		modal = modal_q.pop_front()

func modal_choice(i: int) -> void:
	var tag: String = modal.get("tag", "")
	close_modal()
	if tag.begins_with("voy:"):
		voy_choice(tag.substr(4), i)

func show_rank_info(r: int) -> void:
	var lines: Array = []
	for l in RANK_PERKS[r]:
		lines.append("• " + l)
	if r + 1 < RANKS.size():
		lines.append("Следующий титул — %s: %d славы." % [RANK_NAMES[r + 1], RANKS[r + 1]])
	show_modal("Титул: %s" % RANK_NAMES[r], lines, [["Понятно", ""]], 0.0, "info")

func rank_up(r: int) -> void:
	var lines: Array = []
	for l in RANK_PERKS[r]:
		lines.append("• " + l)
	var gift: Array = RANK_GIFT[r]
	if not meta.get("rankgift", []).has(r):
		if not meta.has("rankgift"):
			meta["rankgift"] = []
		meta.rankgift.append(r)
		relics += gift[0]
		runes += gift[1]
		var parts: Array = []
		if gift[0] > 0:
			parts.append("реликвий: %d" % gift[0])
		if gift[1] > 0:
			parts.append("рун: %d" % gift[1])
		if not parts.is_empty():
			lines.append("Награда за титул: " + ", ".join(parts))
	if r + 1 < RANKS.size():
		lines.append("Дальше — %s (%d славы)." % [RANK_NAMES[r + 1], RANKS[r + 1]])
	show_modal("Новый титул: %s!" % RANK_NAMES[r], lines, [["Принять", ""]], 0.0, "rank")
	snd("bless", 0.0)

func era_notice(e: int) -> void:
	var lines: Array = [
		"Деревья тверже: x%.1f от начала." % diff(),
		"Набеги сильнее: угроза около %d." % int(threat()),
		"Цены выросли: +%d%% к началу." % int((era_cost() - 1.0) * 100.0),
		"Рубщики едят больше. Следите за складом и едой.",
	]
	show_modal("Эпоха %s" % ROMAN[e], lines, [["Держимся!", ""]], 0.0, "era")
	snd("horn", -4.0)

func wrap_text(s: String, maxw: float) -> Array:
	var out: Array = []
	var cur := ""
	for w in s.split(" "):
		var t: String = w if cur == "" else cur + " " + w
		if tw(t) > maxw and cur != "":
			out.append(cur)
			cur = w
		else:
			cur = t
	if cur != "":
		out.append(cur)
	return out

func modal_layout() -> Dictionary:
	var lines: Array = []
	for l in modal.lines:
		lines.append_array(wrap_text(l, 140.0))
	var fight: bool = modal.has("need")
	var h := 30.0 + lines.size() * 8.5 + (34.0 if fight else 26.0)
	var y := maxf(float(GY0) + 6.0, (VH - h) / 2.0 - 12.0)
	var r := Rect2(10, y, 160, h)
	var btns: Array = []
	var bl: Array = modal.buttons
	if fight:
		btns.append(Rect2(r.position.x + 18, r.position.y + h - 32, 124, 26))
	elif bl.size() == 1:
		btns.append(Rect2(r.position.x + 30, r.position.y + h - 24, 100, 18))
	else:
		for i in bl.size():
			btns.append(Rect2(r.position.x + 6 + i * 76, r.position.y + h - 24, 72, 18))
	return {"r": r, "lines": lines, "btns": btns}

func modal_tap(p: Vector2) -> void:
	var lay := modal_layout()
	var btns: Array = lay.btns
	if modal.has("need"):
		if btns[0].has_point(p):
			modal.got += 1
			snd("chop", 0.0)
			if modal.got >= modal.need:
				fight_end(true)
		return
	for i in btns.size():
		if btns[i].has_point(p):
			modal_choice(i)
			return

func fight_end(win: bool) -> void:
	close_modal()
	if win:
		exp_mult *= 1.4
		glory += 3.0
		msg = "Абордаж удался! Добыча растёт."
		snd("bless", 0.0)
	else:
		exp_mult *= 0.75
		msg = "Враги отбили нападение: добыча меньше."
		snd("horn", -6.0)

# ---------- тик, прогресс ----------
var silent := false
var run_shop := {}

func tick() -> void:
	age += 1.0
	st_add("playtime", 1)
	for key in bless:
		bless[key] = maxf(0.0, bless[key] - 1.0)
	feast = maxf(0.0, feast - 1.0)
	iron += prod("f", 0.4) * iron_mult()
	food += prod("s", 0.5) * food_mult()
	glory += (prod("r", 0.05) + prod("d", 0.2)) * glory_mult()
	var over := maxi(0, vill.size() - 3)
	if over > 0:
		food -= over * 0.03 * (1.0 + 0.08 * era())
		if food <= 0.0:
			food = 0.0
			if not hungry:
				hungry = true
				msg = "Рубщики голодают! Нужны рыбаки и еда."
		elif hungry and food > 5.0:
			hungry = false
	else:
		hungry = false
	refresh_cap()
	cap_warn = maxf(0.0, cap_warn - 1.0)
	if (wood >= capc - 0.5 or iron >= capc - 0.5 or food >= capc - 0.5) and cap_warn <= 0.0:
		cap_warn = 40.0
		msg = "Склад полон — излишки пропадают! Постройте склад."
	if wood > st_get("maxwood"):
		meta.st["maxwood"] = wood
	wps = lerpf(wps, gained, 0.05)
	gained = 0.0
	var e := era()
	if e > last_era:
		last_era = e
		era_notice(e)
	if raid_phase == 0:
		enemy_t -= 1
		if enemy_t <= 0:
			enemy_t = randi_range(maxi(70, 120 - 6 * e), maxi(100, 190 - 8 * e))
			start_raid()
	if exp_t > 0:
		exp_t -= 1
		if exp_events.has(exp_t):
			exp_events.erase(exp_t)
			trigger_voyage()
		if exp_t == 0:
			finish_expedition()
	else:
		exp_cd = maxi(0, exp_cd - 1)
	ev_t -= 1
	if ev_t <= 0:
		ev_t = randi_range(40, 80)
		forest_event()
	if int(age) % 10 == 0:
		refresh_vc()
	check_progress()

func check_progress() -> void:
	var r := rank()
	while last_rank < r:
		last_rank += 1
		rank_up(last_rank)
		flash = 0.4
		flash_col = Color(0.95, 0.75, 0.2)
	if r >= 7 and not won:
		won = true
	for a in ACH:
		if not meta.ach.has(a[0]) and ach_val(a[3]) >= a[4]:
			meta.ach.append(a[0])
			msg = "Подвиг: %s! Заберите руны." % a[1]
			snd("coin", 0.0)

func ach_val(key: String) -> float:
	match key:
		"rank":
			return float(rank())
		"skills":
			return float(skills.size())
	return st_get(key)

func claim_ach(id: String) -> void:
	if not meta.ach.has(id) or meta.claimed.has(id):
		return
	for a in ACH:
		if a[0] == id:
			meta.claimed.append(id)
			runes += a[5]
			msg = "Получено рун: +%d" % a[5]
			snd("bless", 0.0)
			burst(Vector2(90.0 + scroll.x, scroll.y + 60.0), CYAN, 12, 50.0, 40.0)

func regrow_step(delta: float) -> void:
	var ri := regrow_interval()
	if ri <= 0.0:
		return
	regrow_t += delta
	if regrow_t < ri:
		return
	regrow_t = 0.0
	for i in 14:
		var k := randi() % grid.size()
		if grid[k].t != "E" or k == sel or not cell_free(k):
			continue
		var near := false
		for j in nbrs(k):
			var tj: String = grid[j].t
			if tj != "E" and tj != "~":
				near = true
		if near:
			continue
		var o := tile_pos(k)
		var px := o.x + randf_range(5.0, TS - 5.0)
		var py := o.y + randf_range(10.0, TS - 2.0)
		if spawn_ok(px, py, []):
			add_tree(make_tree(px, py, "T"))
			refresh_near(px, py)
			return

# ---------- набег ----------
func river_y(x: float) -> float:
	return river_c(x / TS) * TS

func raid_pos() -> Vector2:
	var pr := 1.0 - raid_t / RAID_TIME
	var x := lerpf(-44.0, tile_center(hall_k).x - 20.0, pr)
	return Vector2(x, river_y(x + 20.0) - 24.0)

func raid_rect() -> Rect2:
	var p := raid_pos()
	return Rect2(p.x - 4, p.y - 4, 48, 36)

func start_raid() -> void:
	raid_on = true
	raid_phase = 1
	raid_max = threat() * 2.0 * randf_range(0.8, 1.2) * (0.65 if has_skill("b4") else 1.0)
	raid_hp = raid_max
	raid_t = RAID_TIME
	raiders.clear()
	var hc := tile_center(hall_k)
	scroll_to = Vector2(hc.x - 90.0, (hc.y + river_y(hc.x)) / 2.0 - view_h() / 2.0)
	msg = "НАБЕГ! Бейте вражеский драккар!"
	snd("horn", 0.0)

func raid_win() -> void:
	raid_on = false
	raid_phase = 0
	var lm := loot_mult()
	var g := (2.0 + threat() / 12.0) * lm
	var w := (20.0 + threat() * 2.0) * lm
	glory += g
	add_wood(w)
	st_add("raids", 1)
	msg = "Корабль потоплен! +%d славы, +%d дерева" % [int(g), int(w)]
	snd("coin", 0.0)
	flash = 0.35
	flash_col = Color(0.95, 0.75, 0.2)
	burst(raid_pos() + Vector2(20, 14), Color(0.8, 0.9, 1.0), 16, 50.0, 90.0)
	if randf() < relic_chance(0.05):
		gain_relic(raid_pos() + Vector2(20, 0), "")

func pick_raid_target() -> Vector2:
	var cands: Array = []
	for k in grid.size():
		var t: String = grid[k].t
		if t != "E" and t != "~" and t != "b":
			cands.append(k)
	cands.sort_custom(func(a, b): return tile_center(a).distance_to(land_pt) < tile_center(b).distance_to(land_pt))
	if cands.is_empty():
		return tile_center(hall_k)
	var k: int = cands[randi() % mini(3, cands.size())]
	return tile_center(k) + Vector2(0, 8)

func raid_landing() -> void:
	var frac := clampf(raid_hp / raid_max, 0.1, 1.0)
	raid_n = clampi(int(ceil(frac * (2.0 + threat() / 9.0))), 1, 14)
	var sp := raid_pos()
	var sx := sp.x + 20.0
	var cx := clampi(int(sx / TS), 0, W - 1)
	var cy := clampi(int(river_y(sx) / TS), 0, H - 1)
	land_pt = Vector2(sx, river_y(sx) + TS * 1.8)
	for yy in range(cy, H):
		var kk := yy * W + cx
		if grid[kk].t != "~" and grid[kk].t != "b":
			land_pt = tile_center(kk) + Vector2(0, -6)
			break
	var lk := cell_of(land_pt.x, land_pt.y - 1.0)
	var lcx := lk % W
	var lcy := lk / W
	var cr := Rect2(land_pt.x - 28, land_pt.y - 24, 56, 48)
	for t in trees_in_cells(lcx - 2, lcy - 2, lcx + 2, lcy + 2):
		if cr.has_point(Vector2(t.x, t.y)):
			burst(Vector2(t.x, t.y - 10.0), Color(0.9, 0.4, 0.1), 5, 40.0, 40.0)
			remove_tree(t)
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var rx := lcx + dx
			var ry := lcy + dy
			if rx >= 0 and rx < W and ry >= 0 and ry < H:
				var cc := tile_center(ry * W + rx)
				refresh_near(cc.x, cc.y + 2.0)
	var rhp := 3.0 + threat() / 6.0
	raiders.clear()
	for i in raid_n:
		raiders.append({"p": land_pt + Vector2(randf_range(-14.0, 14.0), randf_range(-3.0, 6.0)), "hp": rhp, "mx": rhp, "tg": pick_raid_target(), "stun": 0.0, "col": i})
	raid_phase = 2
	raid_kills = 0
	raid_lost = 0
	scroll_to = Vector2(clampf(land_pt.x - 90.0, 0.0, max_scroll().x), clampf(land_pt.y - view_h() * 0.55, 0.0, max_scroll().y))
	msg = "ВЫСАДКА! Налётчиков: %d. Бейте их, трубите в рог!" % raid_n
	snd("horn", 0.0)
	shake = 0.4

func update_raiders(delta: float) -> void:
	for i in range(raiders.size() - 1, -1, -1):
		var r: Dictionary = raiders[i]
		if r.stun > 0.0:
			r.stun -= delta
		else:
			var d: Vector2 = r.tg - r.p
			if d.length() < 5.0:
				steal_by(i)
				continue
			r.p += d.normalized() * 13.0 * delta
		for v in vill:
			if v.p.distance_to(r.p) < 16.0:
				r.hp -= 0.9 * dmg_mult() * delta
		if r.hp <= 0.0:
			kill_raider(i, false)
	if raiders.is_empty():
		end_raid()

func steal_by(i: int) -> void:
	var r: Dictionary = raiders[i]
	var lw := maxi(5, int(wood * 0.04))
	var li := int(iron * 0.03)
	wood = maxf(0.0, wood - lw)
	iron = maxf(0.0, iron - li)
	raid_lost += lw
	add_popup(r.p + Vector2(0, -14), "-%d" % lw, Color(1, 0.4, 0.3))
	burst(r.p, Color(0.8, 0.2, 0.1), 6, 40.0, 60.0)
	snd("horn", -10.0)
	raiders.remove_at(i)

func kill_raider(i: int, by_hand: bool) -> void:
	var r: Dictionary = raiders[i]
	raid_kills += 1
	glory += 0.4 + threat() / 40.0
	add_popup(r.p + Vector2(0, -14), "готов!", Color(1, 0.9, 0.5))
	burst(r.p + Vector2(0, -6), Color(0.7, 0.15, 0.1), 8, 45.0, 80.0)
	snd("fall", -4.0)
	raiders.remove_at(i)

func end_raid() -> void:
	raid_on = false
	raid_phase = 0
	if raid_lost == 0:
		var lm := loot_mult()
		var g := (2.0 + threat() / 12.0) * lm
		var w := (20.0 + threat() * 2.0) * lm
		glory += g
		add_wood(w)
		st_add("raids", 1)
		msg = "Высадка отбита без потерь! +%d славы, +%d дерева" % [int(g), int(w)]
		snd("coin", 0.0)
		flash = 0.35
		flash_col = Color(0.95, 0.75, 0.2)
	else:
		if raid_kills >= raid_n / 2:
			st_add("raids", 1)
		msg = "Налёт окончен: врагов убито %d, украдено дерева %d." % [raid_kills, raid_lost]
		shake = 0.3

func blow_horn() -> void:
	if raid_phase != 2 or horn_cd > 0.0:
		return
	for r in raiders:
		r.stun = 3.5
	horn_cd = 22.0
	msg = "Рог Одина! Налётчики застыли на 3 секунды."
	snd("horn", 0.0)
	flash = 0.25
	flash_col = Color(0.5, 0.8, 1.0)

func hit_raider(i: int) -> void:
	var r: Dictionary = raiders[i]
	var dmg := tap_power() * 1.5
	r.hp -= dmg
	hit_combo()
	add_popup(r.p + Vector2(0, -16), "-%d" % int(dmg), Color(1, 0.6, 0.4))
	snd("chop", 2.0)
	burst(r.p + Vector2(0, -6), Color(0.8, 0.5, 0.3), 4, 40.0, 80.0)
	if r.hp <= 0.0:
		kill_raider(i, true)
func hit_raid() -> void:
	var p := tap_power()
	raid_hp -= 2.5 * p
	hit_combo()
	var r := raid_rect()
	add_popup(Vector2(r.position.x + 20, r.position.y), "-%d" % int(2.5 * p), Color(1, 0.5, 0.4))
	snd("chop", 2.0)
	burst(Vector2(r.position.x + 20, r.position.y + 18), PAL["w"], 5, 45.0, 90.0)
	if raid_hp <= 0.0:
		raid_win()

# ---------- события, поход, боги, пир ----------
func forest_event() -> void:
	var rm := reward_mult()
	match randi() % 5:
		0:
			var v := randi_range(8, 20) * rm
			add_iron(v)
			msg = "Клад в лесу: +%d железа" % int(v)
			snd("coin", 0.0)
		1:
			var lost := int(wood * 0.1)
			wood -= lost
			msg = "Волки напали: -%d дерева" % lost
		2:
			var w := 25.0 * rm
			add_wood(w)
			msg = "Дух леса дарит %d дерева" % int(w)
			snd("coin", 0.0)
		3:
			glory += 1.0 + rank()
			msg = "Скальд сложил сагу: +%d славы" % (1 + rank())
			snd("coin", 0.0)
		4:
			if randf() < relic_chance(0.2):
				gain_relic(Vector2(scroll.x + 90.0, scroll.y + 80.0), "")
			else:
				food += 12.0
				msg = "Охотники принесли дичь: +12 еды"

func ship_dock_x() -> float:
	for k in grid.size():
		if grid[k].t == "d":
			return tile_pos(k).x - 8.0
	return tile_center(hall_k).x

func start_expedition(kind: int) -> void:
	if count("d") < 1 or exp_t > 0 or exp_cd > 0:
		return
	if kind == 1:
		if food < 20.0:
			msg = "Для дальнего похода нужно 20 еды."
			return
		food -= 20.0
	exp_kind = kind
	exp_total = 28 if kind == 0 else 48
	exp_t = exp_total
	exp_mult = 1.0
	voy_used.clear()
	exp_events = [19, 10] if kind == 0 else [40, 30, 20, 10]
	msg = "Драккары отплыли %s!" % ("к ближним берегам" if kind == 0 else "в дальние земли")
	snd("horn", -6.0)

func finish_expedition() -> void:
	var d := count("d")
	exp_cd = 25
	var far := exp_kind == 1
	var chance := clampf(exp_chance() + (exp_mult - 1.0) * 0.15 - (0.12 if far else 0.0), 0.1, 0.97)
	if randf() < chance:
		var lm := (1.5 if has_skill("c2") else 1.0) * (1.0 + 0.12 * mup("m6")) * exp_mult * (2.2 if far else 1.0)
		var iv := 15.0 * d * lm * reward_mult()
		var wv := 30.0 * d * lm * reward_mult()
		add_iron(iv)
		add_wood(wv)
		food += 5.0 * d
		glory += 1.0 * d * (2.0 if far else 1.0)
		st_add("exps", 1)
		msg = "Поход удался (x%.1f)! +%d жел., +%d дерева" % [exp_mult, int(iv), int(wv)]
		snd("bless", 0.0)
		var rc := 0.0
		if has_skill("c4"):
			rc = 0.25
		if far:
			rc = maxf(rc, relic_chance(0.3))
		if randf() < rc:
			gain_relic(Vector2(ship_dock_x(), river_y(ship_dock_x())), "")
	else:
		msg = "Драккары вернулись ни с чем."

func push_modal(m: Dictionary) -> void:
	if modal.is_empty():
		modal = m
	else:
		modal_q.append(m)

func trigger_voyage() -> void:
	var pool: Array = []
	for k in VOY.keys():
		if not voy_used.has(k):
			pool.append(k)
	if pool.is_empty():
		pool = VOY.keys()
		voy_used.clear()
	var id: String = pool.pick_random()
	voy_used.append(id)
	var e: Dictionary = VOY[id]
	show_modal("Поход: " + e.t, [e.d, "Не выберете за 12 секунд — случится первый вариант."], [[e.a, ""], [e.b, ""]], 12.0, "voy:" + id)
	snd("horn", -6.0)

func voy_choice(id: String, i: int) -> void:
	match id:
		"storm":
			if i == 0:
				exp_mult *= 0.92
				msg = "Переждали бурю в бухте."
			elif randf() < 0.55:
				exp_mult *= 1.3
				msg = "Прорвались сквозь бурю: добыча растёт!"
			else:
				exp_mult *= 0.7
				msg = "Буря потрепала драккары."
		"isle":
			if i == 0:
				exp_mult *= 1.05
				add_iron(10.0 * reward_mult())
				msg = "Торговля удалась."
			elif randf() < 0.65:
				exp_mult *= 1.35
				msg = "Селение разграблено!"
			else:
				exp_mult *= 0.8
				msg = "Жители дали отпор."
		"ship":
			if i == 0:
				exp_mult *= 0.95
				msg = "Ушли от врага."
			else:
				push_modal({"title": "Абордаж!", "lines": ["Тапайте «РУБИТЬ!» как можно чаще, пока не вышло время."], "buttons": [], "t": 0.0, "tt": 1.0, "tag": "fight", "need": 14, "got": 0, "ft": 5.0})
		"mound":
			if i == 0:
				msg = "Курган остался позади."
			elif randf() < 0.4:
				gain_relic(Vector2(scroll.x + 90.0, scroll.y + 90.0), "")
			else:
				exp_mult *= 0.9
				msg = "Курган оказался пуст."
		"fog":
			if i == 0:
				exp_mult *= 0.95
				msg = "Переждали туман."
			elif randf() < 0.5:
				exp_mult *= 1.2
				msg = "Нашли богатые воды."
			else:
				exp_mult *= 0.8
				msg = "Заблудились в тумане."
		"whale":
			if i == 1 and wood >= 15.0:
				wood -= 15.0
				exp_mult *= 1.2
				msg = "Боги довольны даром!"
			else:
				msg = "Плывём дальше."

func pray(id: String) -> void:
	if count("t") < 1:
		return
	for g in GODS:
		if g[0] == id and wood >= g[2] and iron >= g[3]:
			wood -= g[2]
			iron -= g[3]
			bless[id] = bless_time()
			st_add("blessed", 1)
			msg = g[1] + " благословил вас!"
			snd("bless", 0.0)

func feast_cost() -> float:
	var c := 30.0 * (0.7 if has_skill("d4") else 1.0)
	return c * (0.5 if rank() >= 4 else 1.0)

func hold_feast() -> void:
	if count("t") < 1 or food < feast_cost() or feast > 0.0:
		return
	food -= feast_cost()
	feast = 60.0
	glory += 3.0
	st_add("feasts", 1)
	msg = "Пир! Работа и слава растут на минуту."
	snd("bless", 0.0)
	flash = 0.4
	flash_col = Color(0.95, 0.75, 0.2)

func upg_w(u: Dictionary, lv: int) -> int:
	return int(ceil(u.w * pow(1.9, lv) * era_cost()))

func upg_i(u: Dictionary, lv: int) -> int:
	return int(ceil(u.i * pow(1.9, lv) * era_cost()))

func buy_upg(id: String) -> void:
	for u in UPG:
		if u.id == id and upg[id] < 5:
			var lv: int = upg[id]
			var w := upg_w(u, lv)
			var i := upg_i(u, lv)
			if wood >= w and iron >= i:
				wood -= w
				iron -= i
				upg[id] += 1
				msg = "%s: уровень %d" % [u.n, upg[id]]
				snd("build", 0.0)

# ---------- навыки, осколки, лавка, перерождение ----------
func skill_index(id: String) -> int:
	for i in SKILLS.size():
		if SKILLS[i].id == id:
			return i
	return -1

func skill_prereq_ok(i: int) -> bool:
	if i % 4 == 0:
		return true
	return skills.has(SKILLS[i - 1].id)

func buy_skill(i: int) -> void:
	var s: Dictionary = SKILLS[i]
	if skills.has(s.id):
		return
	if not skill_prereq_ok(i):
		msg = "Сначала изучите предыдущий навык ветки."
		return
	if relics < s.c:
		msg = "Нужно реликвий: %d" % s.c
		return
	relics -= s.c
	skills[s.id] = true
	msg = "Навык изучен: %s" % s.n.replace("|", " ").replace("- ", "")
	snd("bless", 0.0)
	flash = 0.3
	flash_col = Color(0.4, 0.9, 1.0)

func mup_cost(m: Dictionary) -> int:
	return m.c * (mup(m.id) + 1)

func buy_mup(id: String) -> void:
	for m in MUP:
		if m.id == id and mup(id) < 5 and meta.shards >= mup_cost(m):
			meta.shards -= mup_cost(m)
			meta.mup[id] = mup(id) + 1
			msg = "%s: уровень %d" % [m.n, mup(id)]
			snd("build", 0.0)

func shop_count(id: String) -> int:
	if id == "relic":
		return int(run_shop.get(id, 0))
	return shopn(id)

func income_est() -> float:
	return maxf(wps, 0.4 + vill.size() * 0.5)

func buy_shop(id: String) -> void:
	for s in SHOP:
		if s.id != id:
			continue
		if runes < s.p or (s.lim > 0 and shop_count(id) >= s.lim):
			return
		runes -= s.p
		match id:
			"wood":
				var v := maxf(200.0, income_est() * 600.0)
				add_wood(v)
				msg = "Мешок дров: +%d дерева" % int(v)
			"iron":
				var v2 := maxf(80.0, income_est() * 150.0 + prod("f", 0.4) * 600.0)
				add_iron(v2)
				msg = "Сундук с рудой: +%d железа" % int(v2)
			"mead":
				var v3 := maxf(60.0, prod("s", 0.5) * 600.0 + 40.0)
				food += v3
				msg = "Бочка мёда: +%d еды" % int(v3)
			"gods":
				for key in bless:
					bless[key] = 300.0
				msg = "Боги благословили вас на 5 минут!"
			"hour":
				time_skip(3600.0)
			"slot":
				meta.shop["slot"] = shopn("slot") + 1
				msg = "Дружина выросла: +2 места в жилье."
			"raven":
				meta.shop["raven"] = shopn("raven") + 1
				msg = "Золотой ворон принесёт удачу: +15% дерева."
			"relic":
				run_shop["relic"] = int(run_shop.get("relic", 0)) + 1
				relics += 1
				msg = "Вёльва вручила вам реликвию."
		snd("coin", 0.0)
		st_add("shopbuys", 1)
		return

func time_skip(secs: float) -> void:
	var w := maxf(500.0, wps * secs * 0.6)
	var i := prod("f", 0.4) * iron_mult() * secs
	var f := prod("s", 0.5) * food_mult() * secs
	var g := (prod("r", 0.05) + prod("d", 0.2)) * glory_mult() * secs
	add_wood(w)
	add_iron(i)
	food += f
	glory += g
	msg = "Время пронеслось: +%d дерева, +%d слав." % [int(w), int(g)]

func rebirth_gain() -> int:
	return int(sqrt(glory / 40.0) * (1.4 if has_skill("d4") else 1.0))

func ragnarok() -> void:
	if rank() < 3:
		return
	if not rag_arm:
		rag_arm = true
		msg = "Рагнарёк даст %d осколков. Нажмите ещё раз." % rebirth_gain()
		return
	rag_arm = false
	var g := rebirth_gain()
	meta.shards += g
	meta.rebirths += 1
	st_add("rebirths", 1)
	run_shop = {}
	new_game()
	msg = "Мир возродился! Осколков: %d. Тратьте их во вкладке «Судьба»." % meta.shards
	snd("bless", 0.0)
	save_game()

func reset_game() -> void:
	if not reset_arm:
		reset_arm = true
		msg = "Нажмите «Сброс» ещё раз: сотрётся ВСЁ."
		return
	reset_arm = false
	meta = {"shards": 0, "rebirths": 0, "mup": {}, "shop": {}, "ach": [], "claimed": [], "st": {}}
	runes = 0
	run_shop = {}
	new_game()
	save_game()

func toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
	msg = "Звук выключен." if muted else "Звук включён."

# ---------- строительство ----------
func can_build(type: String) -> bool:
	if sel < 0 or grid[sel].t != "E" or not cell_free(sel):
		return false
	if SHORE.has(type) and not is_shore(sel):
		return false
	return wood >= cost(type, "w") and iron >= cost(type, "i")

func clear_stumps_at(k: int) -> void:
	var so := tile_pos(k)
	for i in range(stumps.size() - 1, -1, -1):
		if Rect2(so.x - 6, so.y - 6, TS + 12, TS + 12).has_point(Vector2(stumps[i].x, stumps[i].y)):
			stumps.remove_at(i)

func build(type: String) -> void:
	if not can_build(type):
		return
	wood -= cost(type, "w")
	iron -= cost(type, "i")
	grid[sel] = {"t": type, "lv": 1}
	clear_stumps_at(sel)
	free[sel] = false
	anim[sel] = 0.35
	burst(tile_center(sel) + Vector2(0, TS * 0.3), Color("8c7048"), 8, 30.0, 60.0)
	st_add("built", 1)
	var n := adj(sel, type)
	msg = B[type].n + " построен(а)." + (" Соседи: +%d%%" % (n * 25) if n > 0 else "")
	sel = -1
	refresh_vc()
	snd("build", 0.0)

func is_building(t: String) -> bool:
	return B.has(t)

func upgrade_sel() -> void:
	if sel < 0 or not is_building(grid[sel].t):
		return
	var t: String = grid[sel].t
	var lv: int = grid[sel].lv
	if lv >= 3:
		return
	var w := up_cost(t, lv, "w")
	var i := up_cost(t, lv, "i")
	if wood < w or iron < i:
		return
	wood -= w
	iron -= i
	grid[sel].lv = lv + 1
	st_add("upgraded", 1)
	if lv + 1 == 3:
		st_add("lv3", 1)
	anim[sel] = 0.35
	burst(tile_center(sel), GOLDC, 10, 40.0, 40.0)
	msg = "%s улучшена до уровня %d." % [B[t].n, lv + 1]
	snd("build", 0.0)

func start_move() -> void:
	if sel < 0 or not is_building(grid[sel].t):
		return
	move_from = sel
	msg = "Выберите свободную клетку для здания."

func move_cost() -> int:
	if move_from < 0:
		return 0
	return int(ceil(B[grid[move_from].t].w * 0.25))

func do_move(k: int) -> void:
	var t: String = grid[move_from].t
	if grid[k].t != "E" or not cell_free(k):
		msg = "Нужна свободная расчищенная клетка."
		return
	if SHORE.has(t) and not is_shore(k):
		msg = "Этому зданию нужен берег."
		return
	var c := move_cost()
	if wood < c:
		msg = "Не хватает дерева: %d" % c
		return
	wood -= c
	var old := move_from
	grid[k] = grid[old]
	grid[old] = {"t": "E", "lv": 1}
	clear_stumps_at(k)
	free[k] = false
	var op := tile_center(old)
	refresh_near(op.x, op.y + 2.0)
	anim[k] = 0.35
	burst(tile_center(k), Color("8c7048"), 8, 30.0, 60.0)
	st_add("moved", 1)
	move_from = -1
	sel = k
	refresh_vc()
	msg = "%s перенесена." % B[t].n
	snd("build", 0.0)

func demolish() -> void:
	if sel < 0:
		return
	var t: String = grid[sel].t
	if t == "b":
		add_wood(8.0)
		grid[sel] = {"t": "~", "lv": 1}
		refresh_reach()
		msg = "Мост разобран."
		sel = -1
		reset_nr()
		snd("fall", -6.0)
		return
	if not is_building(t):
		return
	var refund := int(B[t].w * 0.5)
	add_wood(refund)
	grid[sel] = {"t": "E", "lv": 1}
	var c := tile_center(sel)
	refresh_near(c.x, c.y + 2.0)
	burst(c, Color("8c7048"), 10, 40.0, 70.0)
	msg = "%s снесена (+%d дерева)." % [B[t].n, refund]
	sel = -1
	refresh_vc()
	snd("fall", -6.0)

func bridge_ok(k: int) -> bool:
	if grid[k].t != "~":
		return false
	for j in nbrs(k):
		if reach.has(j):
			return true
	return false

func bridge_cost() -> int:
	return int(ceil(25.0 * pow(1.08, count("b")) * (0.5 if has_skill("c3") else 1.0)))

func reset_nr() -> void:
	for b in tb.values():
		for t in b:
			t.nr = false

func build_bridge() -> void:
	if sel < 0 or not bridge_ok(sel) or wood < bridge_cost():
		return
	wood -= bridge_cost()
	grid[sel] = {"t": "b", "lv": 1}
	st_add("bridges", 1)
	anim[sel] = 0.35
	var o := tile_pos(sel)
	var rr := Rect2(o.x - 8, o.y - 4, TS + 16, TS + 36)
	var cx := sel % W
	var cy := sel / W
	var cut := 0
	for t in trees_in_cells(cx - 1, cy - 1, cx + 1, cy + 2):
		if rr.has_point(Vector2(t.x, t.y)):
			cut += 1
			burst(Vector2(t.x, t.y - 10.0), PAL["G"], 4, 35.0, 70.0)
			remove_tree(t)
			add_wood(2.0)
	for dy in range(-1, 3):
		for dx in range(-1, 2):
			var rx := cx + dx
			var ry := cy + dy
			if rx >= 0 and rx < W and ry >= 0 and ry < H:
				var cc := tile_center(ry * W + rx)
				refresh_near(cc.x, cc.y + 2.0)
	burst(tile_center(sel), PAL["w"], 10, 35.0, 60.0)
	msg = "Мост построен%s! Рубщики смогут перейти реку." % (" (расчищен подход)" if cut > 0 else "")
	sel = -1
	refresh_reach()
	reset_nr()
	snd("build", 0.0)

func toggle_mark_mode() -> void:
	mark_mode = not mark_mode
	msg = "Режим меток: тапайте по деревьям, рубщики пойдут туда." if mark_mode else "Режим меток выключен."

# ---------- кадр ----------
func _process(delta: float) -> void:
	update_layout()
	vt += delta
	tmr += delta
	if tmr >= 1.0:
		tmr -= 1.0
		tick()
	save_t += delta
	if save_t >= 12.0:
		save_t = 0.0
		save_game()
	combo_t += delta
	if combo_t > 1.2:
		combo = 0
	berserk = maxf(0.0, berserk - delta)
	horn_cd = maxf(0.0, horn_cd - delta)
	if raid_phase == 1:
		raid_t -= delta
		raid_hp -= passive_raid_dps() * delta
		if raid_hp <= 0.0:
			raid_win()
		elif raid_t <= 0.0:
			raid_landing()
	elif raid_phase == 2:
		update_raiders(delta)
	if not modal.is_empty():
		if modal.has("need"):
			modal.ft -= delta
			if modal.ft <= 0.0:
				fight_end(false)
		elif modal.t > 0.0:
			modal.t -= delta
			if modal.t <= 0.0:
				modal_choice(0)
	clamp_res()
	if scroll_to.x >= 0.0:
		scroll = scroll.move_toward(scroll_to, 520.0 * delta)
		if scroll.distance_to(scroll_to) < 0.5:
			scroll_to = Vector2(-1, -1)
		mini_t = 1.5
	elif not pressing and scroll_vel.length() > 2.0 and not is_screen_tab():
		scroll += scroll_vel * delta
		scroll_vel *= pow(0.03, delta)
		mini_t = 1.5
	else:
		scroll_vel = Vector2.ZERO
	mini_t = maxf(0.0, mini_t - delta)
	for v in vill:
		worker_update(v, delta)
	regrow_step(delta)
	for i in range(popups.size() - 1, -1, -1):
		popups[i].life -= delta * 1.2
		if popups[i].life <= 0.0:
			popups.remove_at(i)
	update_fx(delta)
	queue_redraw()

func update_fx(delta: float) -> void:
	shake = maxf(0.0, shake - delta)
	flash = maxf(0.0, flash - delta)
	for k in anim.keys():
		anim[k] -= delta
		if anim[k] <= 0.0:
			anim.erase(k)
	for i in range(fx.size() - 1, -1, -1):
		var p: Dictionary = fx[i]
		p.l -= delta
		p.v.y += p.g * delta
		p.p += p.v * delta
		if p.l <= 0.0:
			fx.remove_at(i)
	smoke_t += delta
	if smoke_t >= 0.45:
		smoke_t = 0.0
		var c0 := int(scroll.x / TS) - 1
		var c1 := int((scroll.x + 180.0) / TS) + 1
		var r0 := int(scroll.y / TS) - 1
		var r1 := int((scroll.y + view_h()) / TS) + 3
		for r in range(maxi(r0, 0), mini(r1, H - 1) + 1):
			for c in range(maxi(c0, 0), mini(c1, W - 1) + 1):
				var k := r * W + c
				var tt: String = grid[k].t
				if fx.size() > 200:
					break
				if tt == "f":
					fx.append({"p": tile_center(k) + Vector2(TS * 0.3, -TS * 0.55), "v": Vector2(randf_range(-3.0, 3.0), -14.0), "l": 1.4, "c": Color(0.7, 0.7, 0.74), "g": -2.0})
				elif tt == "r" and randf() < 0.3:
					fx.append({"p": tile_center(k) + Vector2(randf_range(-4.0, 4.0), -6.0), "v": Vector2(0.0, -10.0), "l": 1.0, "c": PAL["u"], "g": 0.0})
				for t in tb.get(k, []):
					if t.t == "O" and randf() < 0.03:
						fx.append({"p": Vector2(t.x + randf_range(-6.0, 6.0), t.y - randf_range(16.0, 28.0)), "v": Vector2(0.0, -6.0), "l": 1.2, "c": GOLDC, "g": 0.0})
		for rs in relic_sites:
			if rs.x > scroll.x - 10 and rs.x < scroll.x + 190 and rs.y > scroll.y - 10 and rs.y < scroll.y + view_h() + 10 and randf() < 0.5:
				fx.append({"p": Vector2(rs.x + randf_range(-6.0, 6.0), rs.y + randf_range(-6.0, 4.0)), "v": Vector2(0.0, -8.0), "l": 1.1, "c": CYAN, "g": 0.0})
	var rate := 0.0
	match season():
		0:
			rate = 16.0
		2:
			rate = 5.0
		3:
			rate = 12.0
		1:
			rate = 1.5 if night() > 0.4 else 0.0
	var top := float(GY0)
	var bottom := GY0 + view_h()
	if rate <= 0.0:
		wx_acc = 0.0
	else:
		wx_acc += delta
		var interval := 1.0 / rate
		while wx_acc >= interval and wx.size() < 90:
			wx_acc -= interval
			var x := randf() * 180.0
			match season():
				0:
					wx.append({"p": Vector2(x, top), "v": Vector2(-5.0, 55.0), "k": "rain", "l": 3.0})
				2:
					wx.append({"p": Vector2(x, top), "v": Vector2(randf_range(-6.0, 6.0), randf_range(10.0, 16.0)), "k": "leaf", "l": 8.0})
				3:
					wx.append({"p": Vector2(x, top), "v": Vector2(randf_range(-3.0, 3.0), randf_range(12.0, 22.0)), "k": "snow", "l": 8.0})
				1:
					wx.append({"p": Vector2(x, top + randf() * view_h()), "v": Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0)), "k": "fly", "l": 3.0})
		if wx_acc > 1.0:
			wx_acc = 0.0
	for i in range(wx.size() - 1, -1, -1):
		var w: Dictionary = wx[i]
		w.p += w.v * delta
		w.l -= delta
		if w.k == "snow" or w.k == "leaf":
			w.p.x += sin(vt * 3.0 + w.p.y * 0.15) * 6.0 * delta
		if w.p.y > bottom or w.l <= 0.0:
			wx.remove_at(i)

# ---------- ввод ----------
var last_ms := 0

func is_screen_tab() -> bool:
	return tab == 2 or tab >= 4

func tab_rect(i: int) -> Rect2:
	return Rect2(3 + i * 25, VH - 66, 24, 12)

func btn_rect(i: int) -> Rect2:
	return Rect2(3 + (i % 4) * 44, VH - 52 + (i / 4) * 26, 42, 24)

func home_rect() -> Rect2:
	return Rect2(180 - 17, GY0 + 3, 14, 14)

func screen_rect() -> Rect2:
	return Rect2(0, GY0, 180, VH - 68 - GY0)

func _unhandled_input(e: InputEvent) -> void:
	if not modal.is_empty():
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			modal_tap(get_global_mouse_position() / 2.0)
		return
	if e is InputEventMouseButton:
		var wheel := 0.0
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			wheel = -24.0
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			wheel = 24.0
		if wheel != 0.0:
			if is_screen_tab():
				list_scroll = clampf(list_scroll + wheel, 0.0, list_max)
			else:
				scroll.y += wheel
				clamp_scroll()
			return
		if e.button_index == MOUSE_BUTTON_LEFT:
			var p := get_global_mouse_position() / 2.0
			if e.pressed:
				if handle_ui(p):
					return
				pressing = true
				dragging = false
				press_pos = p
				last_pos = p
				last_ms = Time.get_ticks_msec()
				scroll_vel = Vector2.ZERO
			else:
				if pressing and not dragging:
					tap_at(p)
				pressing = false
	elif e is InputEventMouseMotion and pressing:
		var p2 := get_global_mouse_position() / 2.0
		if not dragging and p2.distance_to(press_pos) > 6.0:
			dragging = true
			scroll_to = Vector2(-1, -1)
		if dragging:
			var dlt := p2 - last_pos
			if is_screen_tab():
				list_scroll = clampf(list_scroll - dlt.y, 0.0, list_max)
			else:
				scroll -= dlt
				clamp_scroll()
				var now := Time.get_ticks_msec()
				var dt := maxf(float(now - last_ms) / 1000.0, 0.001)
				scroll_vel = scroll_vel.lerp(-dlt / dt, 0.4)
				last_ms = now
				mini_t = 1.5
		last_pos = p2

func set_tab(i: int) -> void:
	tab = i
	reset_arm = false
	rag_arm = false
	list_scroll = 0.0
	move_from = -1
	if i != 1:
		mark_mode = false

func horn_rect() -> Rect2:
	return Rect2(148, VH - 82, 28, 14)

func handle_ui(p: Vector2) -> bool:
	if Rect2(60, 13, 120, 10).has_point(p):
		show_rank_info(rank())
		return true
	if raid_phase == 2 and not is_screen_tab() and horn_rect().has_point(p):
		blow_horn()
		return true
	for i in TABS.size():
		if tab_rect(i).has_point(p):
			set_tab(i)
			return true
	if is_screen_tab():
		return false
	if home_rect().has_point(p):
		scroll_to = Vector2(tile_center(hall_k).x - 90.0, tile_center(hall_k).y - view_h() / 2.0)
		scroll_to.x = clampf(scroll_to.x, 0.0, max_scroll().x)
		scroll_to.y = clampf(scroll_to.y, 0.0, max_scroll().y)
		return true
	var pb := panel_buttons()
	for i in pb.size():
		if btn_rect(i).has_point(p):
			if pb[i].ok and pb[i].act.is_valid():
				pb[i].act.call()
			return true
	return false

func tap_at(p: Vector2) -> void:
	if is_screen_tab():
		screen_tap(p)
		return
	if p.y < GY0 or p.y > GY0 + view_h():
		return
	var w := Vector2(p.x + scroll.x, p.y - OYf)
	if raid_phase == 2:
		for i in range(raiders.size() - 1, -1, -1):
			var rr: Dictionary = raiders[i]
			if Rect2(rr.p.x - 10, rr.p.y - 18, 20, 24).has_point(w):
				hit_raider(i)
				return
	elif raid_phase == 1 and raid_rect().has_point(w):
		hit_raid()
		return
	for i in range(relic_sites.size() - 1, -1, -1):
		var rs: Dictionary = relic_sites[i]
		if Rect2(rs.x - 10, rs.y - 12, 20, 22).has_point(w) and relic_exposed(rs):
			relic_sites.remove_at(i)
			gain_relic(Vector2(rs.x, rs.y - 6.0), RELIC_NAMES[rs.n])
			return
	var t := tree_at(w)
	if not t.is_empty():
		if mark_mode:
			if t.m:
				t.m = false
				marks.erase(t)
			elif t.t != "M" and marks.size() < 60:
				t.m = true
				marks.append(t)
			return
		hit_tree(t, tap_power(), true)
		hit_combo()
		return
	var gx := int(floor(w.x / TS))
	var gy := int(floor(w.y / TS))
	if gx >= 0 and gy >= 0 and gx < W and gy < H:
		tap_cell(gy * W + gx)

func tap_cell(k: int) -> void:
	var t: String = grid[k].t
	if move_from >= 0:
		do_move(k)
		return
	if t == "E" and not cell_free(k):
		msg = "Здесь растёт лес — сначала вырубите деревья."
		return
	if t == "~" and not bridge_ok(k):
		msg = "Мост строится только рядом с берегом или другим мостом."
		return
	sel = -1 if sel == k else k

func info_text(k: int) -> String:
	var t: String = grid[k].t
	if t == "c":
		return "Зал ярла: жильё 3, всего мест %d, рубщиков %d." % [capacity(), vill.size()]
	if not B.has(t):
		return ""
	var bonus := adj(k, t) * 25
	var lv: int = grid[k].lv
	var base: String = B[t].n + " ур.%d" % lv
	var extra := ""
	match t:
		"f":
			extra = "железо %.2f/с" % (0.4 * bm(k) * iron_mult())
		"r":
			extra = "слава %.2f/с" % (0.05 * bm(k) * glory_mult())
		"d":
			extra = "слава %.2f/с" % (0.2 * bm(k) * glory_mult())
		"s":
			extra = "еда %.2f/с" % (0.5 * bm(k) * food_mult())
		"h":
			extra = "жильё %d" % int((2.0 + lv - 1) * (1.0 + 0.25 * adj(k, "h")))
		"l":
			extra = "жильё %d" % int((6.0 + 2.0 * (lv - 1)) * (1.0 + 0.25 * adj(k, "l")))
		"t":
			extra = "благословения %dс" % int(bless_time())
		"w":
			extra = "склад +%d" % int(600.0 * (1.0 + 0.6 * (lv - 1)))
	return "%s: %s, соседи +%d%%." % [base, extra, bonus]

# ---------- кнопки нижней панели ----------
func panel_buttons() -> Array:
	var out: Array = []
	if tab == 0:
		return buttons_build()
	if tab == 1:
		var cap := capacity()
		var hc := "%d/%d жителей" % [vill.size(), cap]
		if vill.size() >= cap:
			hc = "нет жилья"
		out.append({"a": "Нанять", "cost": [["w", hire_cost()]], "c": hc, "ok": vill.size() < cap and wood >= hire_cost(), "act": func(): hire_worker()})
		out.append({"a": "Метки", "cost": [], "b": "вкл" if mark_mode else "выкл", "c": "куда рубить", "ok": true, "on": mark_mode, "act": func(): toggle_mark_mode()})
		for u in UPG:
			var lv: int = upg[u.id]
			if lv >= 5:
				out.append({"a": "%s 5/5" % u.n, "cost": [], "b": "максимум", "c": u.d, "ok": false, "act": Callable()})
			else:
				var w := upg_w(u, lv)
				var i := upg_i(u, lv)
				out.append({"a": "%s %d/5" % [u.n, lv], "cost": [["w", w], ["i", i]], "c": u.d, "ok": wood >= w and iron >= i, "act": func(): buy_upg(u.id)})
		out.append({"a": "Лес", "cost": [], "b": "тяжесть x%.1f" % diff(), "c": "голод!" if hungry else "эпоха %s" % ROMAN[era()], "ok": false, "act": Callable()})
		out.append({"a": "Склад", "cost": [], "b": fmt(capc), "c": "вместимость", "ok": false, "act": Callable()})
	else:
		for g in GODS:
			var has := count("t") > 0
			var left := int(bless[g[0]])
			var c3: String = g[4]
			if left > 0:
				c3 = "ещё %dс" % left
			elif not has:
				c3 = "нужен Хоф"
			out.append({"a": g[1], "cost": [["w", g[2]], ["i", g[3]]], "c": c3, "ok": has and wood >= g[2] and iron >= g[3], "act": func(): pray(g[0])})
		var fc := "x1.3 минуту"
		if feast > 0.0:
			fc = "ещё %dс" % int(feast)
		elif count("t") < 1:
			fc = "нужен Хоф"
		out.append({"a": "Пир", "cost": [["f", int(feast_cost())]], "c": fc, "ok": count("t") > 0 and food >= feast_cost() and feast <= 0.0, "act": func(): hold_feast()})
		var d := count("d")
		var cn: String
		var cf: String
		if exp_t > 0:
			cn = "в пути %dс" % exp_t
			cf = cn
		elif exp_cd > 0:
			cn = "отдых %dс" % exp_cd
			cf = cn
		elif d < 1:
			cn = "нужен драккар"
			cf = cn
		else:
			cn = "шанс %d%%" % int(exp_chance() * 100)
			cf = "добыча x2.2"
		var free_ship := d > 0 and exp_t == 0 and exp_cd == 0
		out.append({"a": "К берегам", "cost": [], "b": "28 секунд", "c": cn, "ok": free_ship, "act": func(): start_expedition(0)})
		out.append({"a": "В дали", "cost": [["f", 20]], "c": cf, "ok": free_ship and food >= 20.0, "act": func(): start_expedition(1)})
		var rb := "через %dс" % enemy_t
		if raid_phase == 1:
			rb = "в море!"
		elif raid_phase == 2:
			rb = "высадка!"
		out.append({"a": "Набег", "cost": [], "b": rb, "c": "защ.%d угр.%d" % [int(defence()), int(threat())], "ok": false, "act": Callable()})
		out.append({"a": "Ярость", "cost": [], "b": "серия %d/25" % combo, "c": "быстрые удары", "ok": false, "act": Callable()})
	return out

func buttons_build() -> Array:
	var out: Array = []
	if move_from >= 0:
		out.append({"a": "Отмена", "cost": [], "b": "перенос", "c": "нажмите", "ok": true, "act": func(): move_from = -1})
		out.append({"a": "Перенос", "cost": [["w", move_cost()]], "c": "выберите клетку", "ok": false, "act": Callable()})
		return out
	var st := ""
	if sel >= 0:
		st = grid[sel].t
	if st == "c" or (st != "" and is_building(st)):
		if st == "c":
			out.append({"a": "Инфо", "cost": [], "b": "зал ярла", "c": "жильё, титул", "ok": true, "act": func(): msg = info_text(sel)})
			return out
		var lv: int = grid[sel].lv
		if lv >= 3:
			out.append({"a": "Улучшить", "cost": [], "b": "максимум", "c": "уровень 3", "ok": false, "act": Callable()})
		else:
			var w := up_cost(st, lv, "w")
			var i := up_cost(st, lv, "i")
			out.append({"a": "Улучшить", "cost": [["w", w], ["i", i]], "c": "до ур. %d" % (lv + 1), "ok": wood >= w and iron >= i, "act": func(): upgrade_sel()})
		var mc := int(ceil(B[st].w * 0.25))
		out.append({"a": "Двигать", "cost": [["w", mc]], "c": "перенести", "ok": wood >= mc, "act": func(): start_move()})
		out.append({"a": "Снести", "cost": [], "b": "возврат 50%", "c": "убрать здание", "ok": true, "act": func(): demolish()})
		out.append({"a": "Инфо", "cost": [], "b": "ур.%d" % lv, "c": "что даёт", "ok": true, "act": func(): msg = info_text(sel)})
		return out
	if st == "~":
		var bc := bridge_cost()
		out.append({"a": "Мост", "cost": [["w", bc]], "c": "через реку", "ok": bridge_ok(sel) and wood >= bc, "act": func(): build_bridge()})
		return out
	if st == "b":
		out.append({"a": "Разобрать", "cost": [], "b": "мост", "c": "вернёт дерево", "ok": true, "act": func(): demolish()})
		return out
	for bt in ORDER:
		var c3: String = B[bt].d
		if sel >= 0 and st == "E":
			if SHORE.has(bt) and not is_shore(sel):
				c3 = "нужен берег"
			elif adj(sel, bt) > 0:
				c3 = "+%d%% тут" % (adj(sel, bt) * 25)
		var cs: Array = [["w", cost(bt, "w")]]
		if B[bt].i > 0:
			cs.append(["i", cost(bt, "i")])
		out.append({"a": B[bt].n, "cost": cs, "c": c3, "ok": can_build(bt), "act": func(): build(bt)})
	return out

# ---------- экраны: списки ----------
var list_max := 0.0

func ach_state(a: Array) -> String:
	if meta.claimed.has(a[0]):
		return "done"
	if meta.ach.has(a[0]):
		return "claim"
	return "lock"

func list_items() -> Array:
	var out: Array = []
	if tab == 4:
		var claim: Array = []
		var lock: Array = []
		var done: Array = []
		for a in ACH:
			var st := ach_state(a)
			var val := ach_val(a[3])
			var it := {"a": a[1], "b": a[2], "st": st, "ri": "ic_n", "r": "+%d" % a[5], "id": a[0], "act": func(): claim_ach(a[0])}
			if st == "claim":
				it["r"] = "+%d" % a[5]
				claim.append(it)
			elif st == "done":
				it["r"] = "получено"
				it["ri"] = ""
				done.append(it)
			else:
				it["r"] = "%d/%d" % [mini(int(val), int(a[4])), int(a[4])] if a[3] != "playtime" else "%d/%d мин" % [int(val / 60.0), int(a[4] / 60.0)]
				it["ri"] = ""
				lock.append(it)
		out.append_array(claim)
		out.append_array(lock)
		out.append_array(done)
	elif tab == 5:
		for s in SHOP:
			var cnt := shop_count(s.id)
			var st := "ok"
			if s.lim > 0 and cnt >= s.lim:
				st = "done"
			elif runes < s.p:
				st = "lock"
			var nm: String = s.n
			if s.lim > 0:
				nm += " %d/%d" % [cnt, s.lim]
			out.append({"a": nm, "b": s.d, "st": st, "ri": "ic_n", "r": "%d" % s.p, "act": func(): buy_shop(s.id)})
	elif tab == 6:
		var gain := rebirth_gain()
		var rk := rank() >= 3
		out.append({"hdr": true, "a": "Рагнарёк: +%d осколков" % gain if rk else "Рагнарёк с титула Херсир", "b": "Мир начнётся заново. Осколки вечны."})
		out.append({"a": "Мой титул: %s" % RANK_NAMES[rank()], "b": "привилегии и следующий титул", "st": "ok", "ri": "", "r": "смотреть", "act": func(): show_rank_info(rank())})
		out.append({"a": "Рагнарёк", "b": "уверены? нажмите ещё раз" if rag_arm else "Сбросить мир, получить осколки", "st": "ok" if rk else "lock", "ri": "ic_s", "r": "+%d" % gain, "act": func(): ragnarok()})
		for m in MUP:
			var lv := mup(m.id)
			var st := "ok"
			if lv >= 5:
				st = "done"
			elif meta.shards < mup_cost(m):
				st = "lock"
			out.append({"a": "%s %d/5" % [m.n, lv], "b": m.d, "st": st, "ri": "ic_s" if lv < 5 else "", "r": "%d" % mup_cost(m) if lv < 5 else "макс.", "act": func(): buy_mup(m.id)})
		out.append({"a": "Звук", "b": "включить или выключить", "st": "ok", "ri": "", "r": "выкл" if muted else "вкл", "act": func(): toggle_mute()})
		out.append({"a": "Полный сброс", "b": "уверены? сотрётся всё!" if reset_arm else "Стереть все данные", "st": "ok", "ri": "", "r": "!", "act": func(): reset_game()})
	return out

const ROW_H := 28.0

func screen_tap(p: Vector2) -> void:
	if tab == 2:
		skills_tap(p)
		return
	var items := list_items()
	var y := float(GY0) + 3.0 - list_scroll
	for it in items:
		var h := ROW_H
		if it.has("hdr"):
			h = 30.0
		if p.y >= y and p.y < y + h - 2.0 and p.y > GY0 and p.y < VH - 68:
			if not it.has("hdr") and it.st != "lock" and it.st != "done":
				it.act.call()
			elif it.has("st") and it.st == "lock":
				msg = "Пока недоступно."
			return
		y += h

func node_rect(i: int) -> Rect2:
	var br: int = SKILLS[i].br
	var row := i % 4
	return Rect2(SKILL_X[br], GY0 + 22 + row * 42, 40, 38)

func skills_tap(p: Vector2) -> void:
	for i in SKILLS.size():
		if node_rect(i).has_point(p):
			if skill_sel == i:
				buy_skill(i)
			else:
				skill_sel = i
			return
	if buy_rect().has_point(p) and skill_sel >= 0:
		buy_skill(skill_sel)

# ---------- рисование ----------
func px(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x, y, w, h), c)

func text(p: Vector2, s: String, size: int, col: Color, maxw := -1.0) -> void:
	var sz := 24 if size >= 8 else 12
	var str := s
	if maxw > 0.0:
		if sz == 24 and font.get_string_size(str, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x / 2.0 > maxw:
			sz = 12
		while str.length() > 1 and font.get_string_size(str, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2.0 > maxw:
			str = str.substr(0, str.length() - 2) + "…"
	var sp := (p + cur_pos) * 2.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_string(font, sp + Vector2(2, 2), str, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(0, 0, 0, 0.6 * col.a))
	draw_string(font, sp, str, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
	set_xf(cur_pos)

func tw(s: String, size := 12) -> float:
	return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0

func fmt(x: float) -> String:
	if x >= 1000000.0:
		return "%.1fM" % (x / 1000000.0)
	if x >= 10000.0:
		return "%.1fK" % (x / 1000.0)
	return "%d" % int(x)

func region(key: String, pos: Vector2, fw: int, fh: int, frame: int, mod := WHITE) -> void:
	draw_texture_rect_region(tex[key], Rect2(pos, Vector2(fw, fh)), Rect2(frame * fw, 0, fw, fh), mod)

func ship_pos_y(x: float) -> float:
	return river_y(x + 20.0) - 24.0 + sin(vt * 2.0) * 1.2

func _draw() -> void:
	if not startup_error.is_empty():
		draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color("0d1316"))
		draw_string(ThemeDB.fallback_font, Vector2(18, 40), "ОШИБКА ЗАГРУЗКИ ПРОЕКТА", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ff6655"))
		draw_string(ThemeDB.fallback_font, Vector2(18, 72), startup_error, HORIZONTAL_ALIGNMENT_LEFT, 320, 14, Color("ffffff"))
		return
	_draw_main()
	set_xf(Vector2.ZERO)
	if not modal.is_empty():
		draw_modal()

func _draw_main() -> void:
	set_xf(Vector2.ZERO)
	px(0, 0, 180, VH, BG)
	var nt := night()
	if not is_screen_tab():
		draw_world(nt)
		set_xf(Vector2.ZERO)
		draw_weather_overlays(nt)
		if mini_t > 0.0:
			draw_minimap()
		draw_home_button()
	else:
		draw_screen()
	draw_hud()
	if not is_screen_tab():
		draw_strip()
	for i in TABS.size():
		var rc := tab_rect(i)
		draw_style_box(sb["ton"] if i == tab else sb["toff"], rc)
		text(rc.position + Vector2(2, 9), TABS[i], 7, TXT if i == tab else MUT, 22)
	if not is_screen_tab():
		var pb := panel_buttons()
		for i in pb.size():
			var rb := btn_rect(i)
			var b: Dictionary = pb[i]
			draw_style_box(sb["on"] if b.ok else sb["off"], rb)
			if b.get("on", false):
				px(rb.position.x, rb.position.y, 42, 1, GOLDC)
				px(rb.position.x, rb.position.y + 23, 42, 1, GOLDC)
			var col := TXT if b.ok else MUT
			text(rb.position + Vector2(3, 7), b.a, 7, col, 38)
			if b.cost.is_empty():
				text(rb.position + Vector2(3, 16), b.b, 7, col, 38)
			else:
				draw_cost(rb.position + Vector2(2, 9), b.cost)
			text(rb.position + Vector2(3, 22), b.c, 6, MUT if not b.ok else GOLDC, 38)

func draw_cost(p: Vector2, costs: Array) -> void:
	var sz := 12
	var total := 0.0
	for c in costs:
		total += 10.0 + tw(fmt(c[1])) + 2.0
	var iw := 9.0
	var gap := 2.0
	if total > 40.0:
		iw = 8.0
		gap = 1.0
	var x := p.x
	for c in costs:
		var res: String = c[0]
		var amt: int = c[1]
		var have := wood
		if res == "i":
			have = iron
		elif res == "f":
			have = food
		draw_texture(tex["ic_" + res], Vector2(x, p.y))
		var s := fmt(amt)
		text(Vector2(x + iw, p.y + 7), s, 7, TXT if have >= amt else BAD)
		x += iw + tw(s) + gap

func draw_hud() -> void:
	draw_texture(tex["ui_hud"], Vector2.ZERO)
	var r := rank()
	var goal: int = RANKS[mini(r + 1, RANKS.size() - 1)]
	var xs := [4.0, 45.0, 86.0, 122.0]
	var ics := ["hw", "hi", "hf", "hg"]
	var vals := [fmt(wood), fmt(iron), fmt(food), "%s/%s" % [fmt(glory), fmt(goal)]]
	var cur := [wood, iron, food, 0.0]
	for i in 4:
		draw_texture(tex[ics[i]], Vector2(xs[i], 5))
		var col := TXT
		if i < 3 and cur[i] >= capc - 0.5:
			col = BAD
		elif i == 2 and hungry:
			col = BAD
		text(Vector2(xs[i] + 8, 12), vals[i], 8, col, 33 if i < 3 else 52)
	var x := 4.0
	for e in [["ic_r", relics, GOLDC], ["ic_n", runes, Color("9ad0ff")], ["ic_s", meta.shards, Color("d09aff")]]:
		draw_texture(tex[e[0]], Vector2(x, 14))
		var s := fmt(e[1])
		text(Vector2(x + 11, 21.5), s, 7, e[2])
		x += 11.0 + tw(s) + 6.0
	var s2 := "%s · Э.%s · %s %dс" % [RANK_NAMES[r], ROMAN[era()], SEASONS[season()], 60 - int(age) % 60]
	var rx := 175.0 - tw(s2)
	text(Vector2(maxf(rx, x + 2.0), 21.5), s2, 7, MUT, 175.0 - maxf(rx, x + 2.0))
	text(Vector2(6, 32), msg, 7, SEL, 170)

func draw_strip() -> void:
	var y := float(VH - 83)
	draw_style_box(sb["panel"], Rect2(2, y, 176, 16))
	var by := y + 5.0
	var label := ""
	var frac := 0.0
	var col := GOLDC
	if raid_phase == 1:
		label = "НАБЕГ! %dс" % int(ceil(raid_t))
		frac = clampf(raid_hp / raid_max, 0.0, 1.0)
		col = BAD
	elif raid_phase == 2:
		label = "ВРАГОВ: %d" % raiders.size()
		frac = float(raiders.size()) / maxf(float(raid_n), 1.0)
		col = BAD
	elif berserk > 0.0:
		label = "ЯРОСТЬ! %dс" % int(ceil(berserk))
		frac = berserk / berserk_time()
		col = Color("f08030")
	else:
		label = "Серия %d/25" % combo
		frac = combo / 25.0
	text(Vector2(8, y + 11), label, 7, TXT, 58)
	px(68, by, 60, 6, Color("0c0806"))
	px(69, by + 1, 58.0 * frac, 4, col)
	if raid_phase == 2:
		var hr := horn_rect()
		draw_style_box(sb["on"] if horn_cd <= 0.0 else sb["off"], hr)
		text(hr.position + Vector2(3, 11), "РОГ" if horn_cd <= 0.0 else "%d" % int(ceil(horn_cd)), 7, TXT if horn_cd <= 0.0 else MUT, 24)
		return
	var info := ""
	if exp_t > 0:
		info = "Поход %dс" % exp_t
	elif feast > 0.0:
		info = "Пир %dс" % int(feast)
	elif mark_mode:
		info = "Метки: %d" % marks.size()
	elif count("d") > 0 and exp_cd == 0:
		info = "Поход готов"
	else:
		info = "Рубщ. %d/%d" % [vill.size(), capacity()]
	text(Vector2(132, y + 11), info, 7, MUT, 44)

func draw_home_button() -> void:
	var r := home_rect()
	draw_style_box(sb["on"], r)
	px(r.position.x + 7, r.position.y + 3, 1, 1, GOLDC)
	px(r.position.x + 6, r.position.y + 4, 3, 1, GOLDC)
	px(r.position.x + 4, r.position.y + 5, 7, 1, GOLDC)
	px(r.position.x + 4, r.position.y + 6, 7, 5, TXT)
	px(r.position.x + 6, r.position.y + 8, 3, 3, Color("4a2f18"))

func draw_minimap() -> void:
	var ox := 180.0 - 2.0 - W * 2.0
	var oy := float(GY0 + 20)
	px(ox - 1, oy - 1, W * 2.0 + 2, H * 2.0 + 2, Color(0, 0, 0, 0.7))
	for k in grid.size():
		var t: String = grid[k].t
		var c := Color(0.10, 0.24, 0.14, 0.9)
		if t == "~":
			c = Color(0.2, 0.42, 0.72, 0.9)
		elif t == "b":
			c = Color(0.8, 0.6, 0.3, 1)
		elif t == "c":
			c = Color(1, 1, 1, 1)
		elif t != "E":
			c = Color(1, 0.85, 0.3, 1)
		elif free.get(k, false):
			c = Color(0.46, 0.36, 0.22, 0.95)
		px(ox + (k % W) * 2.0, oy + (k / W) * 2.0, 2, 2, c)
	if has_skill("c4"):
		for rs in relic_sites:
			if int(vt * 3.0) % 2 == 0:
				px(ox + int(rs.x / TS) * 2.0, oy + int(rs.y / TS) * 2.0, 2, 2, CYAN)
	var vx := ox + scroll.x / TS * 2.0
	var vy := oy + scroll.y / TS * 2.0
	var vw := 180.0 / TS * 2.0
	var vh := view_h() / TS * 2.0
	px(vx, vy, vw, 1, WHITE)
	px(vx, vy + vh, vw, 1, WHITE)
	px(vx, vy, 1, vh, WHITE)
	px(vx + vw, vy, 1, vh + 1, WHITE)

func draw_weather_overlays(nt: float) -> void:
	for w in wx:
		var q: Vector2 = w.p
		match w.k:
			"snow":
				px(q.x, q.y, 1, 1, Color(1, 1, 1, 0.9))
			"rain":
				px(q.x, q.y, 1, 3, Color(0.6, 0.7, 1.0, 0.6))
			"leaf":
				px(q.x, q.y, 2, 1, Color(0.85, 0.45, 0.1, 0.9))
			"fly":
				px(q.x, q.y, 1, 1, Color(1.0, 0.9, 0.3, 0.5 + 0.5 * sin(vt * 6.0 + q.x)))
	var gh := view_h()
	if season() == 2:
		px(0, GY0, 180, gh, Color(0.9, 0.5, 0.1, 0.09))
	elif season() == 3:
		px(0, GY0, 180, gh, Color(0.8, 0.9, 1.0, 0.10))
	if nt > 0.0:
		px(0, GY0, 180, gh, Color(0.04, 0.07, 0.25, nt * 0.45))
	if flash > 0.0:
		px(0, GY0, 180, gh, Color(flash_col.r, flash_col.g, flash_col.b, flash * 0.4))
	if berserk > 0.0:
		var pul := 0.25 + 0.15 * sin(vt * 12.0)
		var bc := Color(0.9, 0.3, 0.1, pul)
		px(0, GY0, 180, 3, bc)
		px(0, GY0 + gh - 3, 180, 3, bc)
		px(0, GY0, 3, gh, bc)
		px(177, GY0, 3, gh, bc)
	for i in 12:
		px(0, GY0 + i, 180, 1, Color(BG.r, BG.g, BG.b, (1.0 - i / 12.0) * 0.75))

# ---------- мир ----------
func draw_world(nt: float) -> void:
	var shk := Vector2.ZERO
	if shake > 0.0:
		shk = Vector2(randi_range(-1, 1), randi_range(-1, 1))
	set_xf(Vector2(OXf + shk.x, OYf + shk.y))
	var vx0 := scroll.x
	var vx1 := scroll.x + 180.0
	var vy0 := scroll.y
	var vy1 := scroll.y + view_h()
	var c0 := maxi(0, int(floor(vx0 / TS)) - 1)
	var c1 := mini(W - 1, int(floor(vx1 / TS)) + 1)
	var r0 := maxi(0, int(floor(vy0 / TS)) - 1)
	var r1 := mini(H - 1, int(floor(vy1 / TS)))
	var winter := season() == 3
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			draw_ground(r * W + c, winter)
	for st in stumps:
		if st.x > vx0 - 12 and st.x < vx1 + 12 and st.y > vy0 and st.y - 18.0 < vy1:
			draw_texture(tex["stump%d" % st.v], Vector2(st.x - 12.0, st.y - 18.0), Color(1.1, 1.15, 1.25) if winter else WHITE)
	if tab == 0:
		for r in range(r0, r1 + 1):
			for c in range(c0, c1 + 1):
				var mk := r * W + c
				if free.get(mk, false):
					draw_marker(mk)
	if exp_t > 0:
		var t := float(exp_total - exp_t)
		var dx := ship_dock_x()
		var sx := -999.0
		if t < 6.0:
			sx = lerpf(dx, -44.0, t / 6.0)
		elif t > exp_total - 6.0:
			sx = lerpf(WORLD_W + 44.0, dx, (t - (exp_total - 6.0)) / 6.0)
		if sx > -900.0:
			draw_texture(tex["ship_mine"], Vector2(sx, ship_pos_y(sx)))
	if raid_on:
		var rp := raid_pos()
		draw_texture(tex["ship_enemy_r"], Vector2(rp.x, rp.y + sin(vt * 2.0) * 1.2))
		if raid_phase == 1:
			var frac := clampf(raid_hp / raid_max, 0.0, 1.0)
			px(rp.x + 4, rp.y - 5, 32, 4, Color(0, 0, 0, 0.7))
			px(rp.x + 5, rp.y - 4, 30.0 * frac, 2, BAD)
	var items: Array = []
	for t in trees_in_cells(c0 - 1, r0, c1 + 1, r1 + 2):
		if t.y > vy0 and t.y - 34.0 < vy1:
			items.append([t.y, 0, t])
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			var k2 := r * W + c
			var tt: String = grid[k2].t
			if tt != "E" and tt != "~" and tt != "b":
				items.append([tile_pos(k2).y + TS - 1.0, 1, k2])
	for v in vill:
		if v.p.x > vx0 - 12 and v.p.x < vx1 + 12 and v.p.y > vy0 and v.p.y - 14.0 < vy1:
			items.append([v.p.y, 2, v])
	for rd in raiders:
		items.append([rd.p.y, 3, rd])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		if it[1] == 0:
			draw_tree(it[2], winter)
		elif it[1] == 1:
			draw_building(it[2], nt)
		elif it[1] == 2:
			draw_worker(it[2])
		else:
			draw_raider(it[2])
	for v in vill:
		if v.p.x > vx0 - 12 and v.p.x < vx1 + 12 and v.p.y > vy0 and v.p.y - 14.0 < vy1:
			draw_worker(v, 0.5)
	for rd in raiders:
		draw_raider(rd, 0.75)
	for rs in relic_sites:
		if rs.x > vx0 - 16 and rs.x < vx1 + 16 and rs.y > vy0 - 16 and rs.y < vy1 + 16:
			var ex := relic_exposed(rs)
			var bob := sin(vt * 3.0 + rs.x) * 1.5 if ex else 0.0
			region("relic", Vector2(rs.x - 8, rs.y - 8 + bob), 16, 16, int(vt * 4.0) % 3, Color(1, 1, 1, 1.0 if ex else 0.4))
	if sel >= 0:
		var so := tile_pos(sel)
		var scol := SEL
		if move_from >= 0:
			scol = CYAN
		px(so.x, so.y, TS, 2, scol)
		px(so.x, so.y + TS - 2, TS, 2, scol)
		px(so.x, so.y, 2, TS, scol)
		px(so.x + TS - 2, so.y, 2, TS, scol)
		var st2: String = grid[sel].t
		if st2 == "E" and is_shore(sel):
			px(so.x + 10, so.y + 10, 4, 4, Color(0.5, 0.8, 1.0, 0.8))
	if move_from >= 0:
		var mo := tile_pos(move_from)
		px(mo.x, mo.y, TS, 1, CYAN)
		px(mo.x, mo.y + TS - 1, TS, 1, CYAN)
	for p in fx:
		var col: Color = p.c
		px(p.p.x, p.p.y, 1.5, 1.5, Color(col.r, col.g, col.b, clampf(p.l * 2.0, 0.0, 1.0)))
	for p in popups:
		var a: float = clampf(p.life, 0.0, 1.0)
		var pc: Color = p.c
		text(p.p + Vector2(-6, -(1.0 - p.life) * 14), p.s, 8, Color(pc.r, pc.g, pc.b, a))

func draw_ground(k: int, winter: bool) -> void:
	var c: Dictionary = grid[k]
	var o := tile_pos(k)
	var t: String = c.t
	if t == "~" or t == "b":
		var fr := (int(vt * 2.5) + (k % W) + (k / W)) % 4
		region("water", o, 24, 24, fr)
		for j in nbrs(k):
			var tj: String = grid[j].t
			if tj != "~" and tj != "b":
				var d: int = j - k
				var ph := int(vt * 3.0)
				for i in 24:
					if (i + ph) % 5 < 2:
						var fc := Color(0.88, 0.96, 1.0, 0.85)
						if d == -W:
							px(o.x + i, o.y, 1, 1, fc)
						elif d == W:
							px(o.x + i, o.y + 23, 1, 1, fc)
						elif d == 1:
							px(o.x + 23, o.y + i, 1, 1, fc)
						elif d == -1:
							px(o.x, o.y + i, 1, 1, fc)
		if t == "b":
			var vert := true
			if k - W >= 0 and k + W < grid.size():
				vert = grid[k - W].t != "~" or grid[k + W].t != "~"
			draw_texture(tex["bridge_v" if vert else "bridge_h"], o)
		return
	var mod := WHITE if not winter else Color(1.18, 1.22, 1.35)
	draw_texture(tex["floor%d" % (k % 3)], o, mod)
	if t != "E":
		draw_texture(tex["plot%d" % (k % 3)], o, mod)

func draw_marker(k: int) -> void:
	var o := tile_pos(k)
	var mc := Color(1, 1, 1, 0.30)
	if move_from >= 0:
		mc = Color(0.5, 0.95, 1.0, 0.55)
	for e in [[1, 1], [TS - 6, 1], [1, TS - 2], [TS - 6, TS - 2]]:
		px(o.x + e[0], o.y + e[1], 5, 1, mc)
	for e in [[1, 1], [TS - 2, 1], [1, TS - 6], [TS - 2, TS - 6]]:
		px(o.x + e[0], o.y + e[1], 1, 5, mc)

func draw_tree(t: Dictionary, winter: bool) -> void:
	var ty: String = t.t
	var spr := ""
	var dy := 30.0
	if ty == "T":
		spr = "t_pine%d%s" % [t.v, "s" if winter else ""]
	elif ty == "O":
		spr = "t_oak"
	else:
		spr = "t_rocks" if winter else "t_rock"
		dy = 22.0
	var sway := 0.0
	if ty != "M":
		sway = float(int(round(sin(vt * 1.6 + t.x * 0.37) * 0.7)))
	draw_texture(tex[spr], Vector2(t.x - 12.0 + sway, t.y - dy))
	if t.hp < t.mx:
		px(t.x - 8, t.y + 1, 16, 3, Color(0, 0, 0, 0.7))
		px(t.x - 7, t.y + 2, 14.0 * maxf(t.hp, 0.0) / t.mx, 1, RED)
	if t.m:
		px(t.x - 1, t.y - 40, 1, 8, Color("4a2f18"))
		px(t.x, t.y - 40, 5, 3, RED)
		px(t.x, t.y - 38, 3, 1, Color("d0583a"))

func draw_worker(v: Dictionary, a := 1.0) -> void:
	var q: Vector2 = v.p
	var fr := 0
	var left := false
	if v.st == "walk" and not v.wp.is_empty():
		fr = int(vt * 7.0 + v.col) % 2
		left = v.wp[0].x < v.p.x
	elif v.st == "chop":
		fr = 2 + (1 if v.sw > 0.6 else 0)
	region("vill%d%s" % [v.col, "_f" if left else ""], Vector2(q.x - 5, q.y - 14), 10, 14, fr, Color(1, 1, 1, a))

func draw_raider(r: Dictionary, a := 1.0) -> void:
	var q: Vector2 = r.p
	var moving: bool = r.stun <= 0.0
	var fr := 0
	if moving:
		fr = int(vt * 7.0 + r.col) % 2
	var left: bool = r.tg.x < r.p.x
	var mod := Color(1, 1, 1, a) if moving else Color(0.6, 0.75, 1.0, a)
	region("raider%s" % ("_f" if left else ""), Vector2(q.x - 5, q.y - 14), 10, 14, fr, mod)
	px(q.x - 6, q.y - 17, 12, 3, Color(0, 0, 0, 0.7))
	px(q.x - 5, q.y - 16, 10.0 * clampf(r.hp / r.mx, 0.0, 1.0), 1, BAD)

func draw_modal() -> void:
	px(0, 0, 180, VH, Color(0, 0, 0, 0.6))
	var lay := modal_layout()
	var r: Rect2 = lay.r
	draw_style_box(sb["panel"], r)
	text(Vector2(r.position.x + 8, r.position.y + 15), modal.title, 8, GOLDC, 144)
	px(r.position.x + 8, r.position.y + 19, 144, 1, Color(0.88, 0.72, 0.28, 0.5))
	var ly := r.position.y + 30.0
	for l in lay.lines:
		text(Vector2(r.position.x + 9, ly), l, 7, TXT)
		ly += 8.5
	var btns: Array = lay.btns
	if modal.has("need"):
		var fr := clampf(float(modal.got) / float(modal.need), 0.0, 1.0)
		px(r.position.x + 8, r.position.y + r.size.y - 40, 144, 5, Color("0c0806"))
		px(r.position.x + 9, r.position.y + r.size.y - 39, 142.0 * fr, 3, Color("f08030"))
		draw_style_box(sb["on"], btns[0])
		text(btns[0].position + Vector2(36, 17), "РУБИТЬ!", 7, TXT)
		text(Vector2(r.position.x + 9, r.position.y + r.size.y - 43), "%.1f с" % maxf(modal.ft, 0.0), 6, MUT)
	else:
		var bl: Array = modal.buttons
		for i in btns.size():
			draw_style_box(sb["on"], btns[i])
			var lab: String = bl[i][0]
			text(btns[i].position + Vector2(maxf(4.0, (btns[i].size.x - tw(lab)) / 2.0), 12), lab, 7, TXT, btns[i].size.x - 6)
		if modal.t > 0.0:
			px(r.position.x + 8, r.position.y + r.size.y - 5, 144.0 * modal.t / modal.tt, 2, GOLDC)

func draw_building(k: int, nt: float) -> void:
	var ty: String = grid[k].t
	var o := tile_pos(k)
	var hh: int = SPRH.get(ty, 24)
	var off := 0.0
	if anim.has(k):
		off = -float(int(sin(float(anim[k]) / 0.35 * PI) * 5.0))
	elif ty == "d":
		off = float(int(round(sin(vt * 2.0 + k))))
	var pos := o + Vector2(0, TS - hh + off)
	if ty == "r":
		var fr := (int(vt * 1.6) + k) % 2
		if nt > 0.3:
			fr = 1
		region("b_r", pos, 24, 32, fr)
	else:
		draw_texture(tex["b_" + ty], pos)
	if ty == "f":
		draw_texture_rect_region(tex["fire"], Rect2(pos + Vector2(6, 14), Vector2(6, 8)), Rect2(int(vt * 7.0 + k) % 3 * 8 + 1, 0, 6, 8))
	if nt > 0.3:
		var glows := {"h": [Vector2(7, 16)], "l": [Vector2(5, 21), Vector2(18, 21)], "c": [Vector2(8, 21), Vector2(15, 21)], "t": [Vector2(11, 24)], "s": [Vector2(7, 18)], "f": [Vector2(9, 19)]}
		if glows.has(ty):
			for gp in glows[ty]:
				draw_circle(pos + gp, 5.0, Color(1.0, 0.8, 0.3, 0.2 * nt))
				px(pos.x + gp.x - 1, pos.y + gp.y - 1, 2, 2, Color(1.0, 0.9, 0.5, 0.95))
	var n := adj(k, ty)
	for i in n:
		px(o.x + 2 + i * 3, o.y + TS - 3, 2, 2, GOLDC)
	var lv: int = grid[k].lv
	for i in lv - 1:
		px(o.x + TS - 4 - i * 3, o.y + TS - 3, 2, 2, CYAN)

# ---------- экраны ----------
func draw_screen() -> void:
	var area := screen_rect()
	draw_style_box(sb["panel"], Rect2(2, area.position.y, 176, area.size.y))
	if tab == 2:
		draw_skills()
	else:
		draw_list()
	draw_bottom_info()

func buy_rect() -> Rect2:
	return Rect2(118, VH - 49, 58, 21)

func draw_bottom_info() -> void:
	var y := float(VH - 53)
	draw_style_box(sb["panel"], Rect2(2, y, 176, 51))
	if tab == 2:
		if skill_sel >= 0:
			var s2: Dictionary = SKILLS[skill_sel]
			var nm: String = s2.n.replace("|", " ").replace("- ", "")
			text(Vector2(7, y + 12), nm, 7, GOLDC, 108)
			var ds: PackedStringArray = s2.d.split("|")
			text(Vector2(7, y + 24), ds[0], 7, TXT, 108)
			text(Vector2(7, y + 36), ds[1] if ds.size() > 1 else "", 7, MUT, 108)
			var okb: bool = (not skills.has(s2.id)) and skill_prereq_ok(skill_sel) and relics >= s2.c
			draw_style_box(sb["on"] if okb else sb["off"], buy_rect())
			var lab := "Изучить"
			if skills.has(s2.id):
				lab = "Изучено"
			text(buy_rect().position + Vector2(6, 14), lab, 7, TXT if okb else MUT, 48)
		else:
			text(Vector2(7, y + 14), "Реликвии скрыты в глубине леса.", 7, TXT, 166)
			text(Vector2(7, y + 26), "Вырубайте чащу к мерцающим", 7, MUT, 166)
			text(Vector2(7, y + 38), "огонькам и тапайте по ним.", 7, MUT, 166)
	elif tab == 4:
		var nclaim := 0
		for a in ACH:
			if ach_state(a) == "claim":
				nclaim += 1
		text(Vector2(7, y + 14), "Подвигов: %d из %d" % [meta.claimed.size(), ACH.size()], 7, TXT)
		text(Vector2(7, y + 26), "Ждут награды: %d" % nclaim, 7, GOLDC if nclaim > 0 else MUT)
		text(Vector2(7, y + 38), "Руны тратятся в Лавке.", 7, MUT)
		draw_texture(tex["ic_n"], Vector2(150, y + 6))
		text(Vector2(160, y + 13), "%d" % runes, 7, CYAN, 16)
	elif tab == 5:
		draw_texture(tex["ic_n"], Vector2(7, y + 6))
		text(Vector2(18, y + 14), "Рун: %d" % runes, 7, CYAN)
		text(Vector2(7, y + 27), "Руны даются только за подвиги.", 7, MUT, 166)
		text(Vector2(7, y + 39), "Настоящих денег игра не просит.", 7, MUT, 166)
	else:
		draw_texture(tex["ic_s"], Vector2(7, y + 6))
		text(Vector2(18, y + 14), "Осколков: %d" % meta.shards, 7, CYAN)
		text(Vector2(7, y + 27), "Перерождений: %d" % meta.rebirths, 7, MUT)
		text(Vector2(7, y + 39), "Усиления сохраняются навсегда.", 7, MUT, 166)

func draw_skills() -> void:
	text(Vector2(7, GY0 + 11), "Древо навыков", 7, TXT)
	draw_texture(tex["ic_r"], Vector2(120, GY0 + 4))
	text(Vector2(130, GY0 + 11), "Реликвий: %d" % relics, 7, GOLDC, 46)
	for b in 4:
		text(Vector2(SKILL_X[b] + 2, GY0 + 20), SKILL_BR[b], 7, MUT, 38)
	for i in SKILLS.size():
		var s: Dictionary = SKILLS[i]
		var r := node_rect(i)
		var owned := skills.has(s.id)
		var avail := skill_prereq_ok(i) and not owned
		var can: bool = avail and relics >= s.c
		draw_style_box(sb["on"] if (owned or can) else sb["off"], r)
		var parts: PackedStringArray = s.n.split("|")
		var col := GOLDC if owned else (TXT if avail else MUT)
		text(r.position + Vector2(3, 8), parts[0], 7, col, 36)
		text(r.position + Vector2(3, 16), parts[1], 7, col, 36)
		if owned:
			text(r.position + Vector2(3, 29), "изучено", 6, GOLDC, 36)
		else:
			draw_texture(tex["ic_r"], r.position + Vector2(3, 22))
			text(r.position + Vector2(13, 29), "%d" % s.c, 7, (TXT if relics >= s.c else BAD) if avail else MUT)
		if i == skill_sel:
			px(r.position.x, r.position.y, 40, 1, SEL)
			px(r.position.x, r.position.y + 37, 40, 1, SEL)
			px(r.position.x, r.position.y, 1, 38, SEL)
			px(r.position.x + 39, r.position.y, 1, 38, SEL)
		if i % 4 < 3:
			px(r.position.x + 19, r.position.y + 38, 2, 4, GOLDC if owned else MUT)

func draw_list() -> void:
	var items := list_items()
	var y := float(GY0) + 3.0 - list_scroll
	var total := 3.0
	for it in items:
		var h := ROW_H
		if it.has("hdr"):
			h = 30.0
		total += h
		if y + h > GY0 and y < VH - 68:
			if it.has("hdr"):
				var hr := Rect2(3, y, 174, h - 2)
				draw_style_box(sb["off"], hr)
				draw_texture(tex["ic_s"], Vector2(8, y + 4))
				text(Vector2(19, y + 12), it.a, 7, CYAN, 150)
				text(Vector2(8, y + 24), it.b, 7, MUT, 164)
			else:
				var st: String = it.st
				var rr := Rect2(3, y, 174, h - 2)
				draw_style_box(sb["on"] if (st == "ok" or st == "claim") else sb["off"], rr)
				if st == "claim":
					px(3, y, 174, 1, GOLDC)
					px(3, y + h - 3, 174, 1, GOLDC)
				var rt: String = it.r
				var rw := tw(rt) + (10.0 if it.ri != "" else 0.0)
				var col := TXT if (st == "ok" or st == "claim") else MUT
				if st == "done":
					col = Color(0.5, 0.7, 0.5)
				text(Vector2(8, y + 11), it.a, 7, col, 172.0 - rw - 12.0)
				text(Vector2(8, y + 22), it.b, 7, MUT if st != "claim" else TXT, 172.0 - rw - 12.0)
				var rx := 172.0 - rw
				if it.ri != "":
					draw_texture(tex[it.ri], Vector2(rx, y + 8))
					rx += 10.0
				var can := st == "ok" or st == "claim"
				text(Vector2(rx, y + 16), rt, 7, (CYAN if it.ri != "" else GOLDC) if can else MUT)
				if st == "claim":
					text(Vector2(rx - 8, y + 24), "забрать", 6, GOLDC, 40)
		y += h
	list_max = maxf(0.0, total - (float(VH - 68 - GY0)))

# ---------- звук ----------
func snd(id: String, db: float) -> void:
	if silent:
		return
	var p: AudioStreamPlayer = sfx_players.get(id)
	if p:
		p.volume_db = db - 4.0
		p.play()

func add_player(id: String, stream: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	sfx_players[id] = p
	return p

func wav(data: PackedFloat32Array, rate: int, loop: bool) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	var b := PackedByteArray()
	b.resize(data.size() * 2)
	for i in data.size():
		b.encode_s16(i * 2, int(clampf(data[i], -1.0, 1.0) * 30000.0))
	s.data = b
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = data.size()
	return s

func add_note(arr: PackedFloat32Array, freq: float, dur: float, decay: float, vol: float) -> void:
	var n := int(RATE * dur)
	for i in n:
		var t := float(i) / RATE
		arr.append((sin(TAU * freq * t) + 0.3 * sin(TAU * freq * 2.0 * t)) * exp(-t * decay) * vol)

func make_audio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var d := PackedFloat32Array()
	# удар топора
	for i in int(RATE * 0.12):
		var t := float(i) / RATE
		d.append((rng.randf_range(-1.0, 1.0) * exp(-t * 45.0) * 0.5 + sin(TAU * 150.0 * t) * exp(-t * 28.0) * 0.8) * 0.8)
	add_player("chop", wav(d, RATE, false))
	# падение дерева
	d = PackedFloat32Array()
	var lp := 0.0
	for i in int(RATE * 0.4):
		var t := float(i) / RATE
		lp = lp * 0.85 + rng.randf_range(-1.0, 1.0) * 0.15
		d.append(sin(TAU * 70.0 * t) * exp(-t * 9.0) * 0.7 + lp * exp(-t * 8.0) * 2.0)
	add_player("fall", wav(d, RATE, false))
	# постройка
	d = PackedFloat32Array()
	add_note(d, 262.0, 0.12, 12.0, 0.5)
	add_note(d, 392.0, 0.25, 8.0, 0.5)
	add_player("build", wav(d, RATE, false))
	# благословение / победа
	d = PackedFloat32Array()
	for f in [523.0, 659.0, 784.0, 1047.0]:
		add_note(d, f, 0.1, 10.0, 0.4)
	add_note(d, 1047.0, 0.3, 6.0, 0.4)
	add_player("bless", wav(d, RATE, false))
	# монета / удача
	d = PackedFloat32Array()
	add_note(d, 988.0, 0.07, 14.0, 0.35)
	add_note(d, 1319.0, 0.2, 10.0, 0.35)
	add_player("coin", wav(d, RATE, false))
	# рог
	d = PackedFloat32Array()
	for i in int(RATE * 0.8):
		var t := float(i) / RATE
		var saw := fmod(110.0 * t, 1.0) * 2.0 - 1.0
		var env := minf(t / 0.06, 1.0) * exp(-maxf(t - 0.3, 0.0) * 4.0)
		d.append((saw * 0.35 + sin(TAU * 110.0 * t) * 0.3) * env)
	add_player("horn", wav(d, RATE, false))
	# музыка — в отдельном потоке
	music = AudioStreamPlayer.new()
	music.volume_db = -16.0
	add_child(music)
	mthread = Thread.new()
	mthread.start(gen_music)

func gen_music() -> void:
	var step := int(MRATE * 0.3)
	var total := step * MEL.size()
	var d := PackedFloat32Array()
	d.resize(total)
	for i in total:
		var t := float(i) / MRATE
		d[i] = sin(TAU * 110.0 * t) * 0.05 + sin(TAU * 165.0 * t) * 0.03
	var nl := step * 2
	for s in MEL.size():
		if MEL[s] < 0:
			continue
		var f: float = SCALE[MEL[s]]
		for j in nl:
			var t := float(j) / MRATE
			var v := (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * exp(-t * 4.0) * 0.18
			var idx := (s * step + j) % total
			d[idx] += v
	call_deferred("music_ready", wav(d, MRATE, true))

func music_ready(stream: AudioStreamWAV) -> void:
	mthread.wait_to_finish()
	music.stream = stream
	music.play()


# ---------- сохранение ----------
func pack_trees() -> Array:
	var out: Array = []
	for b in tb.values():
		for t in b:
			out.append([snappedf(t.x, 0.1), snappedf(t.y, 0.1), t.t, snappedf(t.hp, 0.01), snappedf(t.mx, 0.01), t.v, 1 if t.m else 0])
	return out

func pack_grid() -> Array:
	var out: Array = []
	for c in grid:
		out.append([c.t, c.lv])
	return out

func save_game() -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if not f:
		return
	var mk: Array = []
	for t in marks:
		mk.append([snappedf(t.x, 0.1), snappedf(t.y, 0.1)])
	f.store_string(JSON.stringify({
		"ver": VER, "w": wood, "i": iron, "fd": food, "g": glory, "rl": relics, "rn": runes,
		"grid": pack_grid(), "trees": pack_trees(), "sites": relic_sites, "marks": mk,
		"workers": vill.size(), "skills": skills.keys(), "upg": upg, "stats": stats, "meta": meta,
		"age": age, "enemy_t": enemy_t, "ev_t": ev_t, "exp_cd": exp_cd, "exp_t": exp_t, "exp_kind": exp_kind, "exp_total": exp_total, "exp_mult": exp_mult, "exp_events": exp_events, "feast": feast,
		"bless": bless, "muted": muted, "won": won, "run_shop": run_shop, "ts": Time.get_unix_time_from_system(),
	}))

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE):
		return false
	var f := FileAccess.open(SAVE, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY or int(d.get("ver", 0)) != VER:
		return false
	var gl: Array = d.get("grid", [])
	if gl.size() != W * H:
		return false
	grid = []
	for e in gl:
		grid.append({"t": str(e[0]), "lv": int(e[1])})
	hall_k = HALL_Y * W + HALL_X
	tb.clear()
	tree_n = 0
	for e in d.get("trees", []):
		var t := {"x": float(e[0]), "y": float(e[1]), "t": str(e[2]), "hp": float(e[3]), "mx": float(e[4]), "df": 1.0, "v": int(e[5]), "k": 0, "c": -1, "m": int(e[6]) == 1, "dead": false, "nr": false}
		t.df = 1.0 + depth_of(t.x, t.y) / 14.0
		add_tree(t)
		if t.m:
			marks.append(t)
	relic_sites = d.get("sites", [])
	for rs in relic_sites:
		rs["n"] = int(rs.get("n", 0))
	wood = d.w
	iron = d.i
	food = d.get("fd", 0.0)
	glory = d.g
	relics = int(d.get("rl", 0))
	runes = int(d.get("rn", 0))
	won = d.get("won", false)
	muted = d.get("muted", false)
	age = d.get("age", 0.0)
	enemy_t = int(d.get("enemy_t", 160))
	ev_t = int(d.get("ev_t", 60))
	exp_cd = int(d.get("exp_cd", 0))
	exp_t = int(d.get("exp_t", 0))
	exp_kind = int(d.get("exp_kind", 0))
	exp_total = int(d.get("exp_total", 28))
	exp_mult = float(d.get("exp_mult", 1.0))
	exp_events = []
	for ev in d.get("exp_events", []):
		exp_events.append(int(ev))
	feast = float(d.get("feast", 0.0))
	skills = {}
	for sid in d.get("skills", []):
		skills[str(sid)] = true
	var ul = d.get("upg", {})
	for key in upg:
		upg[key] = int(ul.get(key, 0))
	var bl = d.get("bless", {})
	for key in bless:
		bless[key] = float(bl.get(key, 0.0))
	stats = {"felled": int(d.get("stats", {}).get("felled", 0))}
	var ml = d.get("meta", {})
	meta = {"shards": int(ml.get("shards", 0)), "rebirths": int(ml.get("rebirths", 0)), "mup": ml.get("mup", {}), "shop": ml.get("shop", {}), "ach": ml.get("ach", []), "claimed": ml.get("claimed", []), "st": ml.get("st", {}), "rankgift": ml.get("rankgift", [])}
	run_shop = d.get("run_shop", {})
	update_layout()
	refresh_reach()
	refresh_all_free()
	refresh_vc()
	vill.clear()
	for i in int(d.get("workers", 0)):
		vill.append(new_worker())
	last_rank = rank()
	last_era = era()
	refresh_cap()
	raid_phase = 0
	raid_on = false
	center_on(tile_center(hall_k))
	var now := Time.get_unix_time_from_system()
	var away := mini(int(now - float(d.get("ts", now))), 3600)
	if away > 10:
		silent = true
		offline_gain(away)
		silent = false
	return true
