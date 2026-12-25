--!strict
-- ============================================================
--  LEET CHEATS | Orbit Tech v3.9 + Crimson Engine Logic (Full)
-- ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

local existingGui = PlayerGui:FindFirstChild("LeetCheatsOrbitUI")
if existingGui then
	existingGui:Destroy()
end

type ColorRGBA = { number }
type ValueEntry = {
	on: boolean,
	amount: number,
	key: Enum.KeyCode?,
	color: ColorRGBA,
	_langInit: boolean?,
}
type LibraryMap = {
	[string]: { [string]: any },
}
type PlaceItem = {
	id: string,
	name: string,
	remaining: string,
	accent: Color3,
	owned: boolean,
	defaultPage: number,
}

local Theme = {
	Void = Color3.fromRGB(9, 10, 13),
	Rail = Color3.fromRGB(8, 9, 12),
	Panel = Color3.fromRGB(11, 12, 15),
	Card = Color3.fromRGB(20, 21, 24),
	CardHover = Color3.fromRGB(28, 30, 34),
	CardActive = Color3.fromRGB(22, 66, 178),
	TabActive = Color3.fromRGB(38, 40, 45),
	Blue = Color3.fromRGB(24, 88, 224),
	BlueGlow = Color3.fromRGB(64, 132, 255),
	Amber = Color3.fromRGB(238, 168, 24),
	Stroke = Color3.fromRGB(42, 45, 52),
	FrameLine = Color3.fromRGB(62, 66, 74),
	Text = Color3.fromRGB(238, 241, 246),
	Muted = Color3.fromRGB(154, 160, 170),
	Gear = Color3.fromRGB(112, 117, 126),
	PillOff = Color3.fromRGB(52, 54, 59),
	BindBg = Color3.fromRGB(32, 34, 39),
	CircleBtn = Color3.fromRGB(37, 45, 62),
}

local function pickTechFont(weight: string): Enum.Font
	if weight == "black" then
		return Enum.Font.GothamBlack
	elseif weight == "bold" then
		return Enum.Font.GothamBold
	end
	return Enum.Font.GothamMedium
end

local TechFont = {
	Brand = pickTechFont("black"),
	Bold = pickTechFont("bold"),
	Medium = pickTechFont("medium"),
}

local Places: { PlaceItem } = {
	{
		id = "gta5rp",
		name = "GTA5RP",
		remaining = "0 ч. (~ 0 дн.)",
		accent = Color3.fromRGB(196, 108, 24),
		owned = false,
		defaultPage = 0,
	},
	{
		id = "roblox_fps",
		name = "RBLX ARENA",
		remaining = "148 ч. (~ 6 дн.)",
		accent = Color3.fromRGB(24, 88, 224),
		owned = true,
		defaultPage = 0,
	},
	{
		id = "orbit_hub",
		name = "ORBIT HUB",
		remaining = "360 ч. (~ 15 дн.)",
		accent = Color3.fromRGB(48, 148, 214),
		owned = true,
		defaultPage = 1,
	},
}

local State = {
	Authenticated = false,
	SelectedPlace = 1,
	Visible = true,
	Binding = nil :: string?,
	ToggleKey = Enum.KeyCode.RightControl,
	Ru = true,
	Page = 0,
	Sub = { [0] = 0, [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 0, [7] = 0 },
	Section = "0/0/",
	Values = {} :: { [string]: ValueEntry },
	Library = {
		["6/1/"] = {},
		["6/7/"] = {},
		["6/8/"] = {},
	} :: LibraryMap,
	LibraryLoaded = false,
	SaveHook = nil :: ((LibraryMap) -> ())?,
	LoadHook = nil :: (() -> LibraryMap?)?,
	UnloadHook = nil :: (() -> ())?,
}

local Titles = { "SHOOTING", "VISUAL", "ACTOR", "VEHICLE", "WORLD", "WEAPON", "FILTERS", "SETTINGS" }
local RailOrder = { 0, 1, 2, 3, 4, 5, 6, 7 }

local Tabs: { [number]: { string } } = {
	[0] = { "VECTOR AIMBOT", "SILENT AIMBOT", "TRIGGER", "DAMAGER" },
	[1] = { "PLAYERS", "FRIENDS", "ADMINS", "NPC", "VEHICLES", "OBJECTS", "RADAR", "MISC" },
	[2] = {},
	[3] = {},
	[4] = {},
	[5] = {},
	[6] = { "FRIENDS", "FRACTIONS", "OBJECTS", "ANIMALS", "ITEMS", "COORDINATES" },
	[7] = { "MAIN", "CONFIGS", "SCRIPTS" },
}

local Headers: { [number]: { string } } = {
	[0] = { "Vector aimbot", "Silent aimbot", "Trigger", "Damager" },
	[1] = { "On the players", "On the friends", "On the admins", "On the NPC", "On the vehicles", "On the objects", "Radar", "Misc" },
}

local Words: { [string]: string } = {
	SHOOTING = "СТРЕЛЬБА",
	VISUAL = "ВИЗУАЛ",
	ACTOR = "ИГРОК",
	VEHICLE = "ТРАНСПОРТ",
	WORLD = "МИР",
	WEAPON = "ОРУЖИЕ",
	FILTERS = "ФИЛЬТРЫ",
	SETTINGS = "НАСТРОЙКИ",
	["VECTOR AIMBOT"] = "ВЕКТОРНЫЙ АИМБОТ",
	["SILENT AIMBOT"] = "САЙЛЕНТ АИМБОТ",
	TRIGGER = "ТРИГГЕР",
	DAMAGER = "ДАМАГЕР",
	PLAYERS = "ИГРОКИ",
	FRIENDS = "ДРУЗЬЯ",
	ADMINS = "АДМИНЫ",
	NPC = "НПС",
	VEHICLES = "НА МАШИНЫ",
	OBJECTS = "НА ОБЪЕКТЫ",
	RADAR = "РАДАР",
	MISC = "ПРОЧЕЕ",
	FRACTIONS = "ФРАКЦИИ",
	ANIMALS = "ЖИВОТНЫЕ",
	ITEMS = "ПРЕДМЕТЫ",
	COORDINATES = "КООРДИНАТЫ",
	MAIN = "ОСНОВНОЕ",
	CONFIGS = "КОНФИГИ",
	SCRIPTS = "СКРИПТЫ",
	["Vector aimbot"] = "Векторный аимбот",
	["Silent aimbot"] = "Сайлент аимбот",
	Trigger = "Триггер",
	Damager = "Дамагер",
	["On the players"] = "На игроков",
	["On the friends"] = "На друзей",
	["On the admins"] = "На админов",
	["On the NPC"] = "На НПС",
	["On the vehicles"] = "На машины",
	["On the objects"] = "На объекты",
	Head = "Голова",
	Neck = "Шея",
	Body = "Тело",
	Nearest = "Ближайшая",
	General = "Общий",
	Pistol = "Пистолеты",
	SMG = "ПП",
	Rifle = "Винтовки",
	Sniper = "Снайперские",
	Phantom = "Фантом",
	None = "Нет",
	["Disable: "] = "Выключить: ",
	["Enable: "] = "Включить: ",
	["ENTER NICKNAME"] = "ВВЕДИТЕ НИК",
	["ENTER NAME"] = "ВВЕДИТЕ НАЗВАНИЕ",
	APPLY = "ПРИМЕНИТЬ",
	OPEN = "ОТКРЫТЬ",
	REWRITE = "ПЕРЕЗАПИСАТЬ",
	EDIT = "ИЗМЕНИТЬ",
	SAVE = "СОХРАНИТЬ",
	CANCEL = "ОТМЕНА",
	DELETE = "УДАЛИТЬ",
	BIND = "БИНД",
	COLOR = "ЦВЕТ",
	VALUE = "ЗНАЧЕНИЕ",
	["Selected type: "] = "Выбранный тип: ",
	RADIUS = "РАДИУС",
	CHANCE = "ШАНС",
	DISTANCE = "ДИСТАНЦИЯ",
	["SMOOTH X-AXIS"] = "ПЛАВНОСТЬ ПО ГОРИЗОНТАЛИ",
	["SMOOTH Y-AXIS"] = "ПЛАВНОСТЬ ПО ВЕРТИКАЛИ",
	DELAY = "ЗАДЕРЖКА",
	DAMAGE = "УРОН",
	["BONES SETTINGS"] = "НАСТРОЙКА КОСТЕЙ",
	["IGNORED FRACTIONS: "] = "ИГНОР ФРАКЦИЙ: ",
	["BACKGROUND ALPHA"] = "ПРОЗРАЧНОСТЬ ФОНА",
	ZOOM = "ПРИБЛИЖЕНИЕ",
	["OPEN MENU"] = "ОТКРЫТЬ МЕНЮ",
	["UNLOAD CHEAT"] = "ВЫГРУЗИТЬ ЧИТ",
	["LANGUAGE: "] = "ЯЗЫК: ",
	["PROTECTION MODE: "] = "РЕЖИМ ЗАЩИТЫ: ",
	["PHANTOM REFRESH RATE: "] = "ЧАСТОТА ФАНТОМА: ",
	["WARP TO PLAYER"] = "ТЕЛЕПОРТ К ИГРОКУ",
	["DRAW RADIUS"] = "РИСОВАТЬ РАДИУС",
	["IS VISIBLE"] = "ЕСЛИ ВИДИМ",
	["INVISIBLE BULLETS"] = "НЕВИДИМЫЕ ПУЛИ",
	GUNSHOTS = "ВЫСТРЕЛЫ",
	WALLSHOT = "ПРОСТРЕЛ СТЕН",
	["LOCK AT LAST"] = "ЗАКРЕПИТЬСЯ НА ПОСЛЕДНЕМ",
	["IGNORE PLAYERS"] = "ИГНОРИРОВАТЬ ИГРОКОВ",
	["IGNORE VEHICLES"] = "ИГНОР ТРАНСПОРТА",
	["IGNORE PEDS"] = "ИГНОР ПЕДОВ",
	["IGNORE SAME FRACTION"] = "ИГНОР СВОЕЙ ФРАКЦИИ",
	["IGNORE SAME FAMILY"] = "ИГНОР СВОЕЙ СЕМЬИ",
	["IGNORE ADMINS"] = "ИГНОР АДМИНОВ",
	["IGNORE FRIENDS"] = "ИГНОР ДРУЗЕЙ",
	["IGNORE DEAD"] = "ИГНОР МЁРТВЫХ",
	["IGNORE IN VEHICLE"] = "ИГНОР В ТРАНСПОРТЕ",
	["IS RELOADING"] = "ПЕРЕЗАРЯДКА",
	["IS AIMING"] = "ПРИЦЕЛИВАНИЕ",
	["PLAYERS AROUND"] = "ИГРОКИ РЯДОМ",
	["ADMINS AROUND"] = "АДМИНЫ РЯДОМ",
	["ADMIN MONITOR"] = "МОНИТОР АДМИНОВ",
	["ENABLED FUNCTIONS"] = "АКТИВНЫЕ ФУНКЦИИ",
	CROSSHAIR = "ПРИЦЕЛ",
	["DISPLAY HEADING"] = "НАПРАВЛЕНИЕ",
	BACKGROUND = "ФОН",
	["GLOW AND CHAMS"] = "ОБВОДКА И ЗАЛИВКА",
	NAMES = "ИМЕНА",
	["ONLY FILTERED"] = "ТОЛЬКО ФИЛЬТРЫ",
	["2D BOX"] = "2Д БОКС",
	["3D BOX"] = "3Д БОКС",
	STATUS = "СТАТУС",
	HEALTH = "ЗДОРОВЬЕ",
	LINES = "ЛИНИИ",
	["HEALTH BAR"] = "ПОЛОСА ЗДОРОВЬЯ",
	["ARMOR BAR"] = "ПОЛОСА БРОНИ",
	SKELETON = "СКЕЛЕТ",
	ID = "ID",
	["WEAPON NAMES"] = "НАЗВАНИЯ ОРУЖИЯ",
	["IN GREEN ZONE"] = "В ЗЕЛЁНОЙ ЗОНЕ",
	ARMOR = "БРОНЯ",
	GODMODE = "БЕССМЕРТИЕ",
	["SUPER JUMP"] = "СУПЕР ПРЫЖОК",
	["REGENERATE HEALTH"] = "РЕГЕНЕРАЦИЯ ЗДОРОВЬЯ",
	["REGENERATE ARMOR"] = "РЕГЕНЕРАЦИЯ БРОНИ",
	["UNLIMITED STAMINA"] = "БЕСКОНЕЧНАЯ ВЫНОСЛИВОСТЬ",
	["FREEZE POSITION"] = "ЗАМОРОЗИТЬ ПОЗИЦИЮ",
	["NO RAGDOLL"] = "АНТИ-РЭГДОЛЛ",
	["NO FALL"] = "БЕЗ УРОНА ОТ ПАДЕНИЯ",
	SEATBELT = "РЕМЕНЬ БЕЗОПАСНОСТИ",
	["NO COLLISION DAMAGE"] = "БЕЗ УРОНА ОТ СТОЛКНОВЕНИЙ",
	["CLEAR TASKS"] = "ОЧИСТИТЬ ЗАДАЧИ",
	SUICIDE = "СУИЦИД",
	["ENABLE ENGINE"] = "ЗАВЕСТИ ДВИГАТЕЛЬ",
	SPEEDHACK = "СПИДХАК",
	["INSTANT SPEED"] = "МГНОВЕННАЯ СКОРОСТЬ",
	["SKIP ENTER ANIM"] = "ПРОПУСК АНИМАЦИИ ВХОДА",
	["SKIP EXIT ANIM"] = "ПРОПУСК АНИМАЦИИ ВЫХОДА",
	AUTOPILOT = "АВТОПИЛОТ",
	FLY = "ПОЛЁТ",
	SLAPPER = "СЛАППЕР",
	CARSHOT = "КАРШОТ",
	["NO DIRT"] = "БЕЗ ГРЯЗИ",
	REPAIR = "ПОЧИНКА",
	FLIP = "ПЕРЕВОРОТ",
	STOP = "ОСТАНОВИТЬ",
	CRASH = "СЛОМАТЬ",
	UPGRADE = "ПРОКАЧКА",
	["NO CLIP"] = "НОУКЛИП",
	["FREE CAMERA"] = "СВОБОДНАЯ КАМЕРА",
	["CLICK WARP"] = "ТЕЛЕПОРТ ПО КЛИКУ",
	["NO COLLISION"] = "БЕЗ КОЛЛИЗИИ",
	["CHANGE WEATHER"] = "СМЕНА ПОГОДЫ",
	["CHANGE TIME"] = "СМЕНА ВРЕМЕНИ",
	["NO FOG"] = "БЕЗ ТУМАНА",
	["LOW GRAPHICS"] = "НИЗКАЯ ГРАФИКА",
	["ANTI AFK"] = "АНТИ-АФК",
	["DISABLE IDLE CAMERA"] = "ОТКЛЮЧИТЬ КАМЕРУ ПРОСТОЯ",
	["FAKE LAGS"] = "ФЕЙК-ЛАГИ",
	["FREEZE TIME"] = "ЗАМОРОЗИТЬ ВРЕМЯ",
	["TELEPORT TO WAYPOINT"] = "ТЕЛЕПОРТ К МЕТКЕ",
	["NO FRIEND DAMAGE"] = "БЕЗ УРОНА ПО СВОИМ",
	["AUTO LOOT"] = "АВТО-ЛУТ",
	["NO RELOAD"] = "БЕЗ ПЕРЕЗАРЯДКИ",
	["INFINITY AMMO"] = "БЕСКОНЕЧНЫЕ ПАТРОНЫ",
	["NO RECOIL"] = "БЕЗ ОТДАЧИ",
	["NO SPREAD"] = "БЕЗ РАЗБРОСА",
	["INFINITY CLIP AMMO"] = "БЕСКОНЕЧНЫЙ МАГАЗИН",
}

local function tr(s: string): string
	if not State.Ru then
		return s
	end
	local exact = Words[s]
	if exact then
		return exact
	end
	local trimmed = s:match("^%s*(.-)%s*$")
	if trimmed and Words[trimmed] then
		return Words[trimmed]
	end
	return s
end

local function normalizeColor(raw: any): ColorRGBA
	if type(raw) == "table" then
		local r: number = if type(raw[1]) == "number" then raw[1] else 0.063
		local g: number = if type(raw[2]) == "number" then raw[2] else 0.27
		local b: number = if type(raw[3]) == "number" then raw[3] else 0.78
		local a: number = if type(raw[4]) == "number" then raw[4] else 1
		return { r, g, b, a }
	end
	return { 0.063, 0.27, 0.78, 1 }
end

local function cloneValues(src: { [string]: ValueEntry }): { [string]: ValueEntry }
	local out: { [string]: ValueEntry } = {}
	for k, v in pairs(src) do
		out[k] = {
			on = v.on == true,
			amount = v.amount or 0,
			key = v.key,
			color = normalizeColor(v.color),
			_langInit = v._langInit,
		}
	end
	return out
end

local function getValue(id: string): ValueEntry
	local v = State.Values[id]
	if not v then
		v = {
			on = false,
			amount = 0,
			key = nil,
			color = { 0.063, 0.27, 0.78, 1 },
			_langInit = nil,
		}
		State.Values[id] = v
	end
	return v
end

local function saveLibrary()
	local loadHook = State.LoadHook
	if loadHook and not State.LibraryLoaded then
		local ok, loaded = pcall(loadHook)
		if ok and type(loaded) == "table" then
			State.Library = loaded
		end
		State.LibraryLoaded = true
	end
	local saveHook = State.SaveHook
	if saveHook then
		pcall(saveHook, State.Library)
	end
end

local function getRows(pageIdx: number, subIdx: number): { string }
	if pageIdx == 0 then
		local r: { string } = {}
		if subIdx < 2 then
			table.insert(r, "?Selected type: ")
			table.insert(r, "#RADIUS")
			table.insert(r, if subIdx ~= 0 then "#CHANCE" else "#DISTANCE")
			table.insert(r, if subIdx ~= 0 then "#DISTANCE" else "#SMOOTH X-AXIS")
		end
		if subIdx == 0 then
			table.insert(r, "#SMOOTH Y-AXIS")
		end
		if subIdx == 2 then
			return { "#DELAY" }
		end
		if subIdx == 3 then
			return {
				"#RADIUS", "#DAMAGE", "#DISTANCE", "#DELAY", "IGNORE PLAYERS", "IGNORE VEHICLES",
				"IGNORE PEDS", "WARP TO PLAYER", "DRAW RADIUS", "IS VISIBLE", "INVISIBLE BULLETS",
				"GUNSHOTS", "IGNORE SAME FRACTION", "IGNORE SAME FAMILY", "IGNORE ADMINS",
				"IGNORE FRIENDS", "IGNORE DEAD",
			}
		end
		if subIdx < 2 then
			for _, v in ipairs({
				"DRAW RADIUS",
				"?BONES SETTINGS",
				if subIdx ~= 0 then "WALLSHOT" else "LOCK AT LAST",
				"IS VISIBLE",
				"IGNORE PLAYERS",
				"IGNORE PEDS",
			}) do
				table.insert(r, v)
			end
		end
		for _, v in ipairs({
			"IGNORE ADMINS", "IGNORE FRIENDS", "IGNORE SAME FRACTION", "?IGNORED FRACTIONS: ",
			"IGNORE SAME FAMILY", "IGNORE IN VEHICLE", "IGNORE DEAD", "IS RELOADING", "IS AIMING",
		}) do
			table.insert(r, v)
		end
		return r
	elseif pageIdx == 1 then
		if subIdx == 7 then
			return { "PLAYERS AROUND", "ADMINS AROUND", "ADMIN MONITOR", "ENABLED FUNCTIONS", "#BACKGROUND ALPHA", "CROSSHAIR" }
		end
		if subIdx == 6 then
			return { "#ZOOM", "#BACKGROUND ALPHA", "DISPLAY HEADING", "BACKGROUND" }
		end
		if subIdx == 5 then
			return { "GLOW AND CHAMS", "NAMES", "DISTANCE", "ONLY FILTERED" }
		end
		if subIdx == 4 then
			return { "2D BOX", "3D BOX", "GLOW AND CHAMS", "NAMES", "DISTANCE", "STATUS", "HEALTH", "LINES" }
		end
		local r: { string } = { "HEALTH BAR", "ARMOR BAR", "2D BOX", "3D BOX", "GLOW AND CHAMS", "SKELETON", "LINES", "NAMES" }
		if subIdx ~= 3 then
			for _, v in ipairs({ "ID", "FRACTIONS", "WEAPON NAMES" }) do
				table.insert(r, v)
			end
		end
		table.insert(r, "DISTANCE")
		if subIdx == 0 then
			table.insert(r, "IN GREEN ZONE")
		end
		return r
	elseif pageIdx == 2 then
		return {
			"#HEALTH", "#ARMOR", "GODMODE", "SUPER JUMP", "REGENERATE HEALTH", "REGENERATE ARMOR",
			"UNLIMITED STAMINA", "FREEZE POSITION", "NO RAGDOLL", "NO FALL", "SEATBELT",
			"NO COLLISION DAMAGE", "CLEAR TASKS", "SUICIDE",
		}
	elseif pageIdx == 3 then
		return {
			"GODMODE", "ENABLE ENGINE", "SPEEDHACK", "INSTANT SPEED", "SKIP ENTER ANIM", "SKIP EXIT ANIM",
			"AUTOPILOT", "FLY", "SLAPPER", "CARSHOT", "NO DIRT", "REPAIR", "FLIP", "STOP", "CRASH", "UPGRADE",
		}
	elseif pageIdx == 4 then
		return {
			"NO CLIP", "FREE CAMERA", "CLICK WARP", "NO COLLISION", "CHANGE WEATHER", "CHANGE TIME",
			"NO FOG", "LOW GRAPHICS", "ANTI AFK", "DISABLE IDLE CAMERA", "FAKE LAGS", "FREEZE TIME",
			"TELEPORT TO WAYPOINT", "NO FRIEND DAMAGE", "AUTO LOOT",
		}
	elseif pageIdx == 5 then
		return { "NO RELOAD", "INFINITY AMMO", "NO RECOIL", "NO SPREAD", "INFINITY CLIP AMMO" }
	elseif pageIdx == 7 then
		return { "@OPEN MENU", "@UNLOAD CHEAT", "?LANGUAGE: ", "?PROTECTION MODE: ", "#PHANTOM REFRESH RATE: " }
	end
	return {}
end

local function getSliderMax(name: string): number
	if name == "DISTANCE" then
		return 500
	end
	if name == "RADIUS" then
		return 350
	end
	if name == "DELAY" then
		return 1000
	end
	if name == "PHANTOM REFRESH RATE: " then
		return 240
	end
	return 100
end

local function New(class: string, props: { [string]: any }): Instance
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		(inst :: any)[k] = v
	end
	return inst
end

local function Corner(p: GuiObject, r: number?)
	return New("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = p })
end

local function Stroke(p: GuiObject, c: Color3?, t: number?, tr: number?)
	return New("UIStroke", {
		Color = c or Theme.Stroke,
		Thickness = t or 1,
		Transparency = tr or 0.35,
		Parent = p,
	})
end

local function Tween(
	o: Instance,
	t: number?,
	p: { [string]: any },
	style: Enum.EasingStyle?,
	dir: Enum.EasingDirection?
): Tween
	local tw = TweenService:Create(
		o,
		TweenInfo.new(t or 0.24, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		p
	)
	tw:Play()
	return tw
end

local ScreenGui = New("ScreenGui", {
	Name = "LeetCheatsOrbitUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = PlayerGui,
}) :: ScreenGui

local function buildCrownLogo(parent: GuiObject, zBase: number): Frame
	local holder = New("Frame", {
		Size = UDim2.new(0, 62, 0, 48),
		BackgroundTransparency = 1,
		ZIndex = zBase,
		Parent = parent,
	}) :: Frame
	local c = Color3.new(1, 1, 1)
	local base = New("Frame", { Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 1, -10), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = zBase, Parent = holder }) :: Frame
	Corner(base, 2)
	local left = New("Frame", { Size = UDim2.new(0, 14, 0, 28), Position = UDim2.new(0, 2, 0, 10), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = zBase, Parent = holder }) :: Frame
	Corner(left, 2)
	local right = New("Frame", { Size = UDim2.new(0, 14, 0, 28), Position = UDim2.new(1, -16, 0, 10), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = zBase, Parent = holder }) :: Frame
	Corner(right, 2)
	local mid = New("Frame", { Size = UDim2.new(0, 16, 0, 34), Position = UDim2.new(0.5, -8, 0, 4), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = zBase, Parent = holder }) :: Frame
	Corner(mid, 2)
	return holder
end

local function buildStarIcon(parent: GuiObject, color: Color3, zBase: number): Frame
	local star = New("Frame", {
		Size = UDim2.new(0, 28, 0, 28),
		BackgroundTransparency = 1,
		ZIndex = zBase,
		Parent = parent,
	}) :: Frame
	local h = New("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 0.5, -4), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = zBase, Parent = star }) :: Frame
	Corner(h, 3)
	local v = New("Frame", { Size = UDim2.new(0, 8, 1, 0), Position = UDim2.new(0.5, -4, 0, 0), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = zBase, Parent = star }) :: Frame
	Corner(v, 3)
	local d1 = New("Frame", { Size = UDim2.new(0, 24, 0, 6), Position = UDim2.new(0.5, -12, 0.5, -3), Rotation = 45, BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = zBase, Parent = star }) :: Frame
	Corner(d1, 2)
	local d2 = New("Frame", { Size = UDim2.new(0, 24, 0, 6), Position = UDim2.new(0.5, -12, 0.5, -3), Rotation = -45, BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = zBase, Parent = star }) :: Frame
	Corner(d2, 2)
	return star
end

local ShellCard = New("Frame", {
	Name = "AuthAndPlaceCard",
	Size = UDim2.new(0, 430, 0, 560),
	Position = UDim2.new(0.5, -215, 0.5, -280),
	BackgroundColor3 = Theme.Void,
	ClipsDescendants = true,
	ZIndex = 40,
	Parent = ScreenGui,
}) :: Frame
Corner(ShellCard, 22)
local shellStroke = Stroke(ShellCard, Color3.fromRGB(30, 58, 118), 1.5, 0.25) :: UIStroke

local PlanetStage = New("Frame", {
	Size = UDim2.new(1.45, 0, 1.35, 0),
	Position = UDim2.new(-0.175, 0, -0.175, 0),
	BackgroundTransparency = 1,
	ZIndex = 41,
	Parent = ShellCard,
}) :: Frame
local planetScale = New("UIScale", { Scale = 0.78, Parent = PlanetStage }) :: UIScale

local atmosGlow = New("Frame", {
	Size = UDim2.new(0, 560, 0, 560),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.36, 0, 0.58, 0),
	BackgroundColor3 = Color3.fromRGB(24, 78, 210),
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
	ZIndex = 41,
	Parent = PlanetStage,
}) :: Frame
Corner(atmosGlow, 280)

local planetDisc = New("Frame", {
	Size = UDim2.new(0, 450, 0, 450),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.34, 0, 0.58, 0),
	BackgroundColor3 = Color3.fromRGB(10, 22, 46),
	BorderSizePixel = 0,
	ZIndex = 42,
	Parent = PlanetStage,
}) :: Frame
Corner(planetDisc, 225)
local planetGrad = New("UIGradient", {
	Rotation = 135,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 118, 245)),
		ColorSequenceKeypoint.new(0.42, Color3.fromRGB(14, 34, 76)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 7, 14)),
	}),
	Parent = planetDisc,
}) :: UIGradient

local starRng = Random.new(2026)
local stars: { { ui: Frame, phase: number } } = {}
for i = 1, 52 do
	local sz = starRng:NextInteger(1, 3)
	local st = New("Frame", {
		Size = UDim2.new(0, sz, 0, sz),
		Position = UDim2.new(starRng:NextNumber(0.03, 0.97), 0, starRng:NextNumber(0.03, 0.97), 0),
		BackgroundColor3 = if i % 5 == 0 then Theme.BlueGlow else Color3.fromRGB(220, 232, 255),
		BackgroundTransparency = starRng:NextNumber(0.2, 0.75),
		BorderSizePixel = 0,
		ZIndex = 43,
		Parent = PlanetStage,
	}) :: Frame
	Corner(st, sz)
	table.insert(stars, { ui = st, phase = starRng:NextNumber(0, math.pi * 2) })
end

for _, side in ipairs({ 0, 1 }) do
	for i = 0, 4 do
		local tick = New("Frame", {
			Size = UDim2.new(0, 28, 0, 4),
			Position = UDim2.new(0.16 + i * 0.16, -14, side, if side == 0 then 6 else -10),
			BackgroundColor3 = Theme.BlueGlow,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 46,
			Parent = ShellCard,
		}) :: Frame
		Corner(tick, 2)
	end
end

local BrandHeader = New("Frame", {
	Size = UDim2.new(0, 320, 0, 92),
	Position = UDim2.new(0.5, -160, 0.5, -46),
	BackgroundTransparency = 1,
	ZIndex = 54,
	Parent = ShellCard,
}) :: Frame
local brandCrown = buildCrownLogo(BrandHeader, 55)
brandCrown.Position = UDim2.new(0, 8, 0.5, -24)

local BrandTitle = New("TextLabel", {
	Size = UDim2.new(1, -80, 1, 0),
	Position = UDim2.new(0, 78, 0, 0),
	BackgroundTransparency = 1,
	Text = "LEET\nCHEATS",
	TextColor3 = Theme.Text,
	Font = TechFont.Brand,
	TextSize = 35,
	LineHeight = 0.9,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 55,
	Parent = BrandHeader,
}) :: TextLabel
local brandStroke = Stroke(BrandTitle, Theme.BlueGlow, 1.2, 0.72) :: UIStroke
local brandScale = New("UIScale", { Scale = 1.16, Parent = BrandHeader }) :: UIScale

local AvatarBtn = New("TextButton", {
	Size = UDim2.new(0, 56, 0, 56),
	Position = UDim2.new(1, -80, 0, 38),
	BackgroundColor3 = Color3.fromRGB(52, 68, 108),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	Visible = false,
	ZIndex = 54,
	Parent = ShellCard,
}) :: TextButton
Corner(AvatarBtn, 28)
local avatarHead = New("Frame", {
	Size = UDim2.new(0, 18, 0, 18),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.22, 0),
	BackgroundColor3 = Color3.fromRGB(28, 36, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 55,
	Parent = AvatarBtn,
}) :: Frame
Corner(avatarHead, 9)
local avatarBody = New("Frame", {
	Size = UDim2.new(0, 34, 0, 18),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.58, 0),
	BackgroundColor3 = Color3.fromRGB(28, 36, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 55,
	Parent = AvatarBtn,
}) :: Frame
Corner(avatarBody, 12)

local AuthForm = New("Frame", {
	Size = UDim2.new(1, -60, 0, 310),
	Position = UDim2.new(0, 30, 0, 224),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 49,
	Parent = ShellCard,
}) :: Frame
local formCanvas = New("UIScale", { Scale = 0.94, Parent = AuthForm }) :: UIScale

New("TextLabel", {
	Size = UDim2.new(1, 0, 0, 28),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "Стань элитой.",
	TextColor3 = Theme.Text,
	Font = TechFont.Bold,
	TextSize = 18,
	ZIndex = 50,
	Parent = AuthForm,
})

local LoginBox = New("TextBox", {
	Size = UDim2.new(1, 0, 0, 46),
	Position = UDim2.new(0, 0, 0, 46),
	BackgroundColor3 = Theme.Card,
	BackgroundTransparency = 0.15,
	Text = "",
	PlaceholderText = "Логин",
	PlaceholderColor3 = Theme.Muted,
	TextColor3 = Theme.Text,
	Font = TechFont.Medium,
	TextSize = 14,
	ClearTextOnFocus = false,
	ZIndex = 50,
	Parent = AuthForm,
}) :: TextBox
Corner(LoginBox, 12); Stroke(LoginBox, Theme.Stroke, 1.1, 0.35)

local PassBox = New("TextBox", {
	Size = UDim2.new(1, 0, 0, 46),
	Position = UDim2.new(0, 0, 0, 102),
	BackgroundColor3 = Theme.Card,
	BackgroundTransparency = 0.15,
	Text = "",
	PlaceholderText = "Пароль",
	PlaceholderColor3 = Theme.Muted,
	TextColor3 = Theme.Text,
	Font = TechFont.Medium,
	TextSize = 14,
	ClearTextOnFocus = false,
	ZIndex = 50,
	Parent = AuthForm,
}) :: TextBox
Corner(PassBox, 12); Stroke(PassBox, Theme.Stroke, 1.1, 0.35)

local AuthErr = New("TextLabel", {
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.new(0, 0, 0, 154),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 95, 118),
	Font = TechFont.Medium,
	TextSize = 12,
	ZIndex = 50,
	Parent = AuthForm,
}) :: TextLabel

local AuthBtn = New("TextButton", {
	Size = UDim2.new(1, 0, 0, 50),
	Position = UDim2.new(0, 0, 0, 182),
	BackgroundColor3 = Theme.Blue,
	Text = "Войти",
	TextColor3 = Color3.new(1, 1, 1),
	Font = TechFont.Bold,
	TextSize = 15,
	AutoButtonColor = false,
	ZIndex = 50,
	Parent = AuthForm,
}) :: TextButton
Corner(AuthBtn, 25)
AuthBtn.MouseEnter:Connect(function() Tween(AuthBtn, 0.18, { BackgroundColor3 = Theme.BlueGlow }) end)
AuthBtn.MouseLeave:Connect(function() Tween(AuthBtn, 0.18, { BackgroundColor3 = Theme.Blue }) end)

local BrowserBtn = New("TextButton", {
	Size = UDim2.new(1, 0, 0, 32),
	Position = UDim2.new(0, 0, 0, 244),
	BackgroundTransparency = 1,
	Text = "Войти по ключу / браузеру",
	TextColor3 = Theme.Muted,
	Font = TechFont.Medium,
	TextSize = 13,
	ZIndex = 50,
	Parent = AuthForm,
}) :: TextButton
BrowserBtn.MouseEnter:Connect(function() Tween(BrowserBtn, 0.15, { TextColor3 = Theme.Text }) end)
BrowserBtn.MouseLeave:Connect(function() Tween(BrowserBtn, 0.15, { TextColor3 = Theme.Muted }) end)
BrowserBtn.MouseButton1Click:Connect(function()
	LoginBox.Text = "ELITE_USER"
	PassBox.Text = "SESSION_TOKEN"
	AuthErr.Text = "Токен подставлен — нажмите Войти"
end)

local PlaceStage = New("Frame", {
	Name = "PlaceSelector",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = 48,
	Parent = ShellCard,
}) :: Frame
local placeScale = New("UIScale", { Scale = 0.94, Parent = PlaceStage }) :: UIScale

local CarouselClip = New("Frame", {
	Size = UDim2.new(1, 0, 0, 286),
	Position = UDim2.new(0, 0, 0, 128),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 49,
	Parent = PlaceStage,
}) :: Frame

local PreviewCard = New("Frame", {
	Size = UDim2.new(0, 276, 0, 276),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundColor3 = Color3.fromRGB(13, 15, 22),
	ClipsDescendants = true,
	ZIndex = 50,
	Parent = CarouselClip,
}) :: Frame
Corner(PreviewCard, 18)
local previewStroke = Stroke(PreviewCard, Color3.fromRGB(28, 34, 48), 2, 0.15) :: UIStroke

local SidePeekRight = New("Frame", {
	Size = UDim2.new(0, 210, 0, 228),
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(1, -68, 0.5, 0),
	BackgroundColor3 = Color3.fromRGB(12, 14, 20),
	BackgroundTransparency = 0.25,
	ClipsDescendants = true,
	ZIndex = 49,
	Parent = CarouselClip,
}) :: Frame
Corner(SidePeekRight, 16)
Stroke(SidePeekRight, Color3.fromRGB(28, 34, 48), 1.2, 0.55)

local mockTopTabs = New("Frame", { Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 0, 8), BackgroundColor3 = Color3.fromRGB(19, 22, 31), ZIndex = 51, Parent = PreviewCard }) :: Frame
Corner(mockTopTabs, 6)
for i = 0, 3 do
	local pill = New("Frame", {
		Size = UDim2.new(0.22, 0, 0, 14),
		Position = UDim2.new(0.02 + i * 0.24, 0, 0.5, -7),
		BackgroundColor3 = if i == 0 then Color3.fromRGB(36, 72, 146) else Color3.fromRGB(28, 31, 42),
		BorderSizePixel = 0,
		ZIndex = 52,
		Parent = mockTopTabs,
	}) :: Frame
	Corner(pill, 4)
end
local mockSide = New("Frame", { Size = UDim2.new(0, 34, 1, -46), Position = UDim2.new(0, 8, 0, 38), BackgroundColor3 = Color3.fromRGB(18, 20, 28), BorderSizePixel = 0, ZIndex = 51, Parent = PreviewCard }) :: Frame
Corner(mockSide, 6)
for i = 0, 6 do
	local row = New("Frame", {
		Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0.5, -9, 0, 8 + i * 28),
		BackgroundColor3 = if i == 1 then Theme.Blue else Color3.fromRGB(32, 36, 48),
		BorderSizePixel = 0,
		ZIndex = 52,
		Parent = mockSide,
	}) :: Frame
	Corner(row, 4)
end
local mockBody = New("Frame", { Size = UDim2.new(1, -56, 1, -46), Position = UDim2.new(0, 48, 0, 38), BackgroundColor3 = Color3.fromRGB(17, 19, 27), BorderSizePixel = 0, ZIndex = 51, Parent = PreviewCard }) :: Frame
Corner(mockBody, 8)
local mockBanner = New("Frame", { Size = UDim2.new(1, -16, 0, 26), Position = UDim2.new(0, 8, 0, 8), BackgroundColor3 = Color3.fromRGB(27, 32, 46), BorderSizePixel = 0, ZIndex = 52, Parent = mockBody }) :: Frame
Corner(mockBanner, 6)
for i = 0, 4 do
	local line = New("Frame", {
		Size = UDim2.new(1, -16, 0, 24),
		Position = UDim2.new(0, 8, 0, 42 + i * 32),
		BackgroundColor3 = if i == 2 then Color3.fromRGB(28, 56, 112) else Color3.fromRGB(24, 27, 38),
		BorderSizePixel = 0,
		ZIndex = 52,
		Parent = mockBody,
	}) :: Frame
	Corner(line, 6)
end

local PrevBtn = New("TextButton", {
	Size = UDim2.new(0, 56, 0, 56),
	Position = UDim2.new(0, 18, 0, 244),
	BackgroundColor3 = Color3.fromRGB(24, 27, 36),
	BackgroundTransparency = 0.25,
	Text = "‹",
	TextColor3 = Theme.Text,
	Font = TechFont.Bold,
	TextSize = 28,
	AutoButtonColor = false,
	ZIndex = 53,
	Parent = PlaceStage,
}) :: TextButton
Corner(PrevBtn, 28)

local NextBtn = New("TextButton", {
	Size = UDim2.new(0, 56, 0, 56),
	Position = UDim2.new(1, -74, 0, 244),
	BackgroundColor3 = Color3.fromRGB(24, 27, 36),
	BackgroundTransparency = 0.25,
	Text = "›",
	TextColor3 = Theme.Text,
	Font = TechFont.Bold,
	TextSize = 28,
	AutoButtonColor = false,
	ZIndex = 53,
	Parent = PlaceStage,
}) :: TextButton
Corner(NextBtn, 28)

local PlaceTitleRow = New("Frame", {
	Size = UDim2.new(1, -40, 0, 40),
	Position = UDim2.new(0, 20, 0, 424),
	BackgroundTransparency = 1,
	ZIndex = 52,
	Parent = PlaceStage,
}) :: Frame
local PlaceStarHolder = New("Frame", { Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(0.5, -118, 0.5, -16), BackgroundTransparency = 1, ZIndex = 53, Parent = PlaceTitleRow }) :: Frame
local PlaceStar = buildStarIcon(PlaceStarHolder, Theme.Amber, 53)
PlaceStar.Position = UDim2.new(0.5, -14, 0.5, -14)

local PlaceNameLbl = New("TextLabel", {
	Size = UDim2.new(0, 220, 1, 0),
	Position = UDim2.new(0.5, -78, 0, 0),
	BackgroundTransparency = 1,
	Text = "GTA5RP",
	TextColor3 = Theme.Text,
	Font = TechFont.Brand,
	TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 53,
	Parent = PlaceTitleRow,
}) :: TextLabel

local RemainCaption = New("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24),
	Position = UDim2.new(0, 0, 0, 470),
	BackgroundTransparency = 1,
	Text = "Осталось:",
	TextColor3 = Color3.fromRGB(178, 184, 196),
	Font = TechFont.Bold,
	TextSize = 17,
	ZIndex = 52,
	Parent = PlaceStage,
}) :: TextLabel

local RemainValueLbl = New("TextLabel", {
	Size = UDim2.new(1, 0, 0, 36),
	Position = UDim2.new(0, 0, 0, 496),
	BackgroundTransparency = 1,
	Text = "0 ч. (~ 0 дн.)",
	TextColor3 = Theme.Text,
	Font = TechFont.Brand,
	TextSize = 26,
	ZIndex = 52,
	Parent = PlaceStage,
}) :: TextLabel

local BottomBar = New("Frame", {
	Size = UDim2.new(1, -60, 0, 68),
	Position = UDim2.new(0, 30, 0, 548),
	BackgroundTransparency = 1,
	ZIndex = 52,
	Parent = PlaceStage,
}) :: Frame

local GlobeBtn = New("TextButton", {
	Size = UDim2.new(0, 64, 0, 64),
	Position = UDim2.new(0.5, -158, 0.5, -32),
	BackgroundColor3 = Theme.CircleBtn,
	Text = "🌐",
	TextColor3 = Theme.Text,
	Font = TechFont.Bold,
	TextSize = 24,
	AutoButtonColor = false,
	ZIndex = 53,
	Parent = BottomBar,
}) :: TextButton
Corner(GlobeBtn, 32)

local ActionPlaceBtn = New("TextButton", {
	Size = UDim2.new(0, 152, 0, 64),
	Position = UDim2.new(0.5, -76, 0.5, -32),
	BackgroundColor3 = Theme.Blue,
	Text = "Купить",
	TextColor3 = Color3.new(1, 1, 1),
	Font = TechFont.Bold,
	TextSize = 18,
	AutoButtonColor = false,
	ZIndex = 53,
	Parent = BottomBar,
}) :: TextButton
Corner(ActionPlaceBtn, 32)

local BoltBtn = New("TextButton", {
	Size = UDim2.new(0, 64, 0, 64),
	Position = UDim2.new(0.5, 94, 0.5, -32),
	BackgroundColor3 = Theme.CircleBtn,
	Text = "⚡",
	TextColor3 = Theme.Text,
	Font = TechFont.Bold,
	TextSize = 24,
	AutoButtonColor = false,
	ZIndex = 53,
	Parent = BottomBar,
}) :: TextButton
Corner(BoltBtn, 32)

local function syncPlaceUI(animateCard: boolean)
	local item = Places[State.SelectedPlace] or Places[1]
	PlaceNameLbl.Text = item.name
	RemainValueLbl.Text = item.remaining
	ActionPlaceBtn.Text = if item.owned then "Запустить" else "Купить"
	previewStroke.Color = item.accent
	atmosGlow.BackgroundColor3 = item.accent
	planetGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, item.accent),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(22, 26, 38)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 7, 11)),
	})
	if animateCard then
		PreviewCard.Position = UDim2.new(0.5, 36, 0.5, 0)
		Tween(PreviewCard, 0.26, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quint)
	end
end

PrevBtn.MouseButton1Click:Connect(function()
	State.SelectedPlace = if State.SelectedPlace <= 1 then #Places else State.SelectedPlace - 1
	syncPlaceUI(true)
end)
NextBtn.MouseButton1Click:Connect(function()
	State.SelectedPlace = if State.SelectedPlace >= #Places then 1 else State.SelectedPlace + 1
	syncPlaceUI(true)
end)
GlobeBtn.MouseButton1Click:Connect(function()
	State.Ru = not State.Ru
	RemainCaption.Text = if State.Ru then "Осталось:" else "Remaining:"
end)
BoltBtn.MouseButton1Click:Connect(function()
	local item = Places[State.SelectedPlace] or Places[1]
	item.owned = true
	item.remaining = "24 ч. (~ 1 дн.)"
	syncPlaceUI(false)
end)

local authClock = 0
local planetDriftX = 0.34
local planetDriftY = 0.58
local planetConn: RBXScriptConnection? = RunService.RenderStepped:Connect(function(dt: number)
	if not ShellCard.Parent then
		return
	end
	authClock += dt
	local m = UserInputService:GetMouseLocation()
	local cam = workspace.CurrentCamera
	local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
	local px = (m.X / math.max(vp.X, 1) - 0.5) * -0.04
	local py = (m.Y / math.max(vp.Y, 1) - 0.5) * -0.04
	local bob = math.sin(authClock * 0.6) * 0.015
	planetDisc.Position = UDim2.new(planetDriftX + px, 0, planetDriftY + py + bob, 0)
	atmosGlow.Position = planetDisc.Position
	for i, s in ipairs(stars) do
		s.ui.BackgroundTransparency = 0.25 + (math.sin(authClock * 2.4 + s.phase) + 1) * 0.32
		if i % 7 == 0 then
			s.ui.Position = UDim2.new(s.ui.Position.X.Scale, s.ui.Position.X.Offset, s.ui.Position.Y.Scale + dt * 0.004, 0)
		end
	end
end)

task.spawn(function()
	Tween(planetScale, 2.0, { Scale = 1.24 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	Tween(brandScale, 0.55, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.wait(2.0)
	if not ShellCard.Parent or State.Authenticated then
		return
	end
	Tween(BrandHeader, 0.65, { Position = UDim2.new(0.5, -160, 0, 56) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	Tween(brandScale, 0.65, { Scale = 0.88 }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	Tween(brandStroke, 0.5, { Transparency = 0.92 })
	task.wait(0.35)
	if not ShellCard.Parent or State.Authenticated then
		return
	end
	AuthForm.Visible = true
	Tween(formCanvas, 0.45, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end)

local MainShell = New("Frame", {
	Name = "MainShell",
	Size = UDim2.new(0, 912, 0, 720),
	Position = UDim2.new(0.5, -456, 0.5, -360),
	BackgroundColor3 = Theme.Void,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 10,
	Parent = ScreenGui,
}) :: Frame
Stroke(MainShell, Theme.Stroke, 1, 0.4)
local mainScale = New("UIScale", { Scale = 0.96, Parent = MainShell }) :: UIScale

local LeftRail = New("Frame", { Size = UDim2.new(0, 78, 1, 0), BackgroundColor3 = Theme.Rail, BorderSizePixel = 0, ZIndex = 15, Parent = MainShell }) :: Frame
local railCrown = buildCrownLogo(LeftRail, 16)
railCrown.Size = UDim2.new(0, 42, 0, 32)
railCrown.Position = UDim2.new(0.5, -21, 0, 22)

local function addAimBrackets(parent: GuiObject, color: Color3, zBase: number)
	local len = 6
	local thick = 2
	local corners = {
		{ 0, 0, 1, 1 },
		{ 1, 0, -1, 1 },
		{ 0, 1, 1, -1 },
		{ 1, 1, -1, -1 },
	}
	for _, c in ipairs(corners) do
		local ax, ay, dx, dy = c[1], c[2], c[3], c[4]
		local h = New("Frame", {
			Size = UDim2.new(0, len, 0, thick),
			Position = UDim2.new(ax, if dx > 0 then 0 else -len, ay, if dy > 0 then 0 else -thick),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = zBase,
			Parent = parent,
		}) :: Frame
		Corner(h, 1)
		local v = New("Frame", {
			Size = UDim2.new(0, thick, 0, len),
			Position = UDim2.new(ax, if dx > 0 then 0 else -thick, ay, if dy > 0 then 0 else -len),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = zBase,
			Parent = parent,
		}) :: Frame
		Corner(v, 1)
	end
end

local function drawRailIcon(parent: GuiObject, pageIdx: number)
	local g = New("Frame", {
		Size = UDim2.new(0, 30, 0, 30),
		Position = UDim2.new(0.5, -15, 0.5, -15),
		BackgroundTransparency = 1,
		ZIndex = 18,
		Parent = parent,
	}) :: Frame
	local c = Color3.new(1, 1, 1)

	if pageIdx == 0 then
		local outer = New("Frame", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(0.5, -12, 0.5, -12), BackgroundTransparency = 1, ZIndex = 18, Parent = g }) :: Frame
		Corner(outer, 12); Stroke(outer, c, 2.2, 0)
		local inner = New("Frame", { Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0.5, -8, 0.5, -8), BackgroundTransparency = 1, ZIndex = 18, Parent = g }) :: Frame
		Corner(inner, 8); Stroke(inner, c, 1.4, 0.25)
		local head = New("Frame", { Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0.5, -3, 0, 7), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(head, 3)
		local shoulders = New("Frame", { Size = UDim2.new(0, 12, 0, 5), Position = UDim2.new(0.5, -6, 0, 14), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(shoulders, 3)
		for _, pos in ipairs({
			{ UDim2.new(0, 5, 0, 2), UDim2.new(0.5, -1, 0, 0) },
			{ UDim2.new(0, 5, 0, 2), UDim2.new(0.5, -1, 1, -5) },
			{ UDim2.new(0, 2, 0, 5), UDim2.new(0, 0, 0.5, -1) },
			{ UDim2.new(0, 2, 0, 5), UDim2.new(1, -5, 0.5, -1) },
		}) do
			New("Frame", { Size = pos[1], Position = pos[2], BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g })
		end
		return
	end

	addAimBrackets(g, c, 18)

	if pageIdx == 1 then
		local eye = New("Frame", { Size = UDim2.new(0, 18, 0, 10), Position = UDim2.new(0.5, -9, 0.5, -5), BackgroundTransparency = 1, ZIndex = 19, Parent = g }) :: Frame
		Corner(eye, 6); Stroke(eye, c, 2, 0)
		local pupil = New("Frame", { Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0.5, -3, 0.5, -3), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 20, Parent = g }) :: Frame
		Corner(pupil, 3)
	elseif pageIdx == 2 then
		local head = New("Frame", { Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0.5, -3, 0, 7), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(head, 3)
		local torso = New("Frame", { Size = UDim2.new(0, 10, 0, 7), Position = UDim2.new(0.5, -5, 0, 14), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(torso, 2)
		New("Frame", { Size = UDim2.new(0, 3, 0, 5), Position = UDim2.new(0.5, -4.5, 0, 20), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g })
		New("Frame", { Size = UDim2.new(0, 3, 0, 5), Position = UDim2.new(0.5, 1.5, 0, 20), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g })
	elseif pageIdx == 3 then
		local cabin = New("Frame", { Size = UDim2.new(0, 12, 0, 5), Position = UDim2.new(0.5, -6, 0, 10), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(cabin, 2)
		local body = New("Frame", { Size = UDim2.new(0, 18, 0, 6), Position = UDim2.new(0.5, -9, 0, 14), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(body, 2)
		local lLight = New("Frame", { Size = UDim2.new(0, 3, 0, 2), Position = UDim2.new(0.5, -7, 0, 16), BackgroundColor3 = Theme.Void, BorderSizePixel = 0, ZIndex = 20, Parent = g }) :: Frame
		local rLight = New("Frame", { Size = UDim2.new(0, 3, 0, 2), Position = UDim2.new(0.5, 4, 0, 16), BackgroundColor3 = Theme.Void, BorderSizePixel = 0, ZIndex = 20, Parent = g }) :: Frame
		Corner(lLight, 1); Corner(rLight, 1)
	elseif pageIdx == 4 then
		local peak1 = New("Frame", { Size = UDim2.new(0, 11, 0, 11), Position = UDim2.new(0.5, -10, 0, 12), Rotation = 45, BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(peak1, 2)
		local peak2 = New("Frame", { Size = UDim2.new(0, 9, 0, 9), Position = UDim2.new(0.5, 0, 0, 14), Rotation = 45, BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(peak2, 2)
		local base = New("Frame", { Size = UDim2.new(0, 18, 0, 4), Position = UDim2.new(0.5, -9, 0, 19), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 20, Parent = g }) :: Frame
		Corner(base, 1)
	elseif pageIdx == 5 then
		local slide = New("Frame", { Size = UDim2.new(0, 18, 0, 5), Position = UDim2.new(0.5, -9, 0, 11), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(slide, 1)
		local grip = New("Frame", { Size = UDim2.new(0, 5, 0, 7), Position = UDim2.new(0.5, -5, 0, 15), Rotation = -12, BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
		Corner(grip, 1)
	elseif pageIdx == 6 then
		for _, y in ipairs({ 9, 14, 19 }) do
			local dot = New("Frame", { Size = UDim2.new(0, 3, 0, 3), Position = UDim2.new(0.5, -9, 0, y), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
			Corner(dot, 2)
			local bar = New("Frame", { Size = UDim2.new(0, 12, 0, 3), Position = UDim2.new(0.5, -4, 0, y), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 19, Parent = g }) :: Frame
			Corner(bar, 1)
		end
	else
		for i = 0, 3 do
			local arm = New("Frame", {
				Size = UDim2.new(0, 16, 0, 4),
				Position = UDim2.new(0.5, -8, 0.5, -2),
				Rotation = i * 45,
				BackgroundColor3 = c,
				BorderSizePixel = 0,
				ZIndex = 19,
				Parent = g,
			}) :: Frame
			Corner(arm, 2)
		end
		local disc = New("Frame", { Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0.5, -6, 0.5, -6), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 20, Parent = g }) :: Frame
		Corner(disc, 6)
		local hole = New("Frame", { Size = UDim2.new(0, 5, 0, 5), Position = UDim2.new(0.5, -2.5, 0.5, -2.5), BackgroundColor3 = if pageIdx == State.Page then Theme.Blue else Theme.Rail, BorderSizePixel = 0, ZIndex = 21, Parent = g }) :: Frame
		Corner(hole, 3)
	end
end

local RailBtns: { [number]: TextButton } = {}
for i, pageIdx in ipairs(RailOrder) do
	local btn = New("TextButton", {
		Size = UDim2.new(0, 48, 0, 48),
		Position = UDim2.new(0.5, -24, 0, 86 + (i - 1) * 60),
		BackgroundColor3 = Theme.Blue,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 17,
		Parent = LeftRail,
	}) :: TextButton
	Corner(btn, 10)
	drawRailIcon(btn, pageIdx)
	RailBtns[pageIdx] = btn
end

local function buildTechBar(yPos: number, isTop: boolean): TextLabel?
	local bar = New("Frame", { Size = UDim2.new(1, -92, 0, 32), Position = UDim2.new(0, 86, 0, yPos), BackgroundTransparency = 1, ZIndex = 16, Parent = MainShell }) :: Frame
	local lineY = if isTop then 14 else 16
	for _, x in ipairs({ 0, 96, 224, 514, 626 }) do
		local w = if x == 0 then 84 elseif x == 96 then 118 elseif x == 514 then 100 else 96
		New("Frame", { Size = UDim2.new(0, w, 0, 2), Position = UDim2.new(0, x, 0, lineY), BackgroundColor3 = Theme.FrameLine, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 16, Parent = bar })
	end
	if isTop then
		return New("TextLabel", { Size = UDim2.new(0, 180, 0, 26), Position = UDim2.new(0, 344, 0, 2), BackgroundTransparency = 1, Text = "СТРЕЛЬБА", TextColor3 = Theme.Text, Font = TechFont.Bold, TextSize = 14, ZIndex = 17, Parent = bar }) :: TextLabel
	end
	return nil
end

local HeaderLabel = buildTechBar(22, true) :: TextLabel
buildTechBar(664, false)

local SubBar = New("ScrollingFrame", {
	Size = UDim2.new(1, -110, 0, 46),
	Position = UDim2.new(0, 104, 0, 84),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 17,
	Parent = MainShell,
}) :: ScrollingFrame
New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), Parent = SubBar })

local MasterCard = New("Frame", {
	Size = UDim2.new(1, -110, 0, 62),
	Position = UDim2.new(0, 104, 0, 146),
	BackgroundColor3 = Color3.fromRGB(16, 17, 20),
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 17,
	Parent = MainShell,
}) :: Frame
Corner(MasterCard, 6)
local masterStroke = Stroke(MasterCard, Theme.Stroke, 1.2, 0.45) :: UIStroke

local masterMeshLayer = New("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 18,
	Parent = MasterCard,
}) :: Frame

New("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 88, 224)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(36, 118, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 48, 152)),
	}),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12),
		NumberSequenceKeypoint.new(0.7, 0.25),
		NumberSequenceKeypoint.new(1, 0.45),
	}),
	Parent = masterMeshLayer,
})

local masterTint = New("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Theme.Blue,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 18,
	Parent = masterMeshLayer,
}) :: Frame

local meshRng = Random.new(7731)
local meshNodes: { { ui: Frame, baseX: number, baseY: number, phase: number } } = {}
for i = 1, 18 do
	local bx = meshRng:NextNumber(0.03, 0.97)
	local by = meshRng:NextNumber(0.12, 0.88)
	local sz = meshRng:NextInteger(2, 5)
	local node = New("Frame", {
		Size = UDim2.new(0, sz, 0, sz),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(bx, 0, by, 0),
		BackgroundColor3 = Color3.fromRGB(185, 218, 255),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 18,
		Parent = masterMeshLayer,
	}) :: Frame
	Corner(node, sz)
	table.insert(meshNodes, { ui = node, baseX = bx, baseY = by, phase = meshRng:NextNumber(0, math.pi * 2) })

	if i % 2 == 0 then
		local lineW = meshRng:NextInteger(46, 118)
		local line = New("Frame", {
			Size = UDim2.new(0, lineW, 0, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(bx, 0, by, 0),
			Rotation = meshRng:NextInteger(-28, 28),
			BackgroundColor3 = Color3.fromRGB(150, 198, 255),
			BackgroundTransparency = 0.82,
			BorderSizePixel = 0,
			ZIndex = 18,
			Parent = masterMeshLayer,
		}) :: Frame
		table.insert(meshNodes, { ui = line, baseX = bx, baseY = by, phase = meshRng:NextNumber(0, math.pi * 2) })
	end
end

local masterGlowWave = New("Frame", {
	Size = UDim2.new(0, 48, 0, 48),
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -18, 0.5, 0),
	BackgroundColor3 = Theme.BlueGlow,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 19,
	Parent = MasterCard,
}) :: Frame
Corner(masterGlowWave, 24)

local masterEdgeHighlight = New("Frame", {
	Size = UDim2.new(1, 0, 0, 2),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = Color3.fromRGB(165, 212, 255),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 20,
	Parent = MasterCard,
}) :: Frame

local MasterHitBtn = New("TextButton", {
	Size = UDim2.new(1, -155, 1, 0),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 21,
	Parent = MasterCard,
}) :: TextButton

local MasterTitle = New("TextLabel", {
	Size = UDim2.new(1, -210, 1, 0),
	Position = UDim2.new(0, 18, 0, 0),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Theme.Text,
	Font = TechFont.Bold,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 22,
	Parent = MasterCard,
}) :: TextLabel

local MasterBindBtn = New("TextButton", {
	Size = UDim2.new(0, 62, 0, 28),
	Position = UDim2.new(1, -138, 0.5, -14),
	BackgroundTransparency = 1,
	Text = "Нет",
	TextColor3 = Theme.Muted,
	Font = TechFont.Medium,
	TextSize = 13,
	ZIndex = 23,
	Parent = MasterCard,
}) :: TextButton

local MasterPill = New("TextButton", {
	Size = UDim2.new(0, 48, 0, 26),
	Position = UDim2.new(1, -66, 0.5, -13),
	BackgroundColor3 = Theme.PillOff,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 23,
	Parent = MasterCard,
}) :: TextButton
Corner(MasterPill, 4)
local pillStroke = Stroke(MasterPill, Color3.fromRGB(140, 195, 255), 1.4, 1) :: UIStroke

local masterClickRing = New("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 24,
	Parent = MasterPill,
}) :: Frame
Corner(masterClickRing, 6)
local clickRingStroke = Stroke(masterClickRing, Color3.fromRGB(145, 205, 255), 2, 1) :: UIStroke

local MasterKnob = New("Frame", {
	Size = UDim2.new(0, 18, 0, 18),
	Position = UDim2.new(0, 4, 0.5, -9),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	ZIndex = 25,
	Parent = MasterPill,
}) :: Frame
Corner(MasterKnob, 3)

local masterAnimClock = 0
local masterActiveLerp = 0
local masterConn: RBXScriptConnection? = RunService.RenderStepped:Connect(function(dt: number)
	if not MasterCard.Visible then
		return
	end
	masterAnimClock += dt
	local v = getValue(State.Section .. "master")
	local target = if v.on then 1 else 0
	masterActiveLerp += (target - masterActiveLerp) * math.clamp(dt * 8, 0, 1)

	for _, item in ipairs(meshNodes) do
		local driftX = math.sin(masterAnimClock * 0.9 + item.phase) * 0.012
		local driftY = math.cos(masterAnimClock * 0.7 + item.phase) * 0.06
		item.ui.Position = UDim2.new(item.baseX + driftX, 0, item.baseY + driftY, 0)

		local pulse = 0.5 + 0.5 * math.sin(masterAnimClock * 2.6 + item.phase)
		local offColor = Color3.fromRGB(145, 148, 154)
		local onColor = Color3.fromRGB(185, 224, 255)
		item.ui.BackgroundColor3 = offColor:Lerp(onColor, masterActiveLerp)
		item.ui.BackgroundTransparency = 0.86 - masterActiveLerp * (0.25 + pulse * 0.32)
	end
end)

local function playMasterToggleEffects(turningOn: boolean)
	masterClickRing.Size = UDim2.new(1, 0, 1, 0)
	clickRingStroke.Transparency = 0.1
	Tween(masterClickRing, 0.36, { Size = UDim2.new(1.55, 14, 1.55, 10) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Tween(clickRingStroke, 0.36, { Transparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	if turningOn then
		masterGlowWave.Size = UDim2.new(0, 48, 0, 48)
		masterGlowWave.Position = UDim2.new(1, -18, 0.5, 0)
		masterGlowWave.BackgroundTransparency = 0.25
		Tween(masterGlowWave, 0.55, {
			Size = UDim2.new(1.45, 0, 2.4, 0),
			Position = UDim2.new(1.15, 0, 0.5, 0),
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
end

local ContentHolder = New("ScrollingFrame", {
	Size = UDim2.new(1, -110, 0, 428),
	Position = UDim2.new(0, 104, 0, 224),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Theme.FrameLine,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 17,
	Parent = MainShell,
}) :: ScrollingFrame
local ContentLayout = New("UIGridLayout", {
	CellSize = UDim2.new(0.492, 0, 0, 56),
	CellPadding = UDim2.new(0.016, 0, 0, 12),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = ContentHolder,
}) :: UIGridLayout

local DropdownBackdrop = New("TextButton", {
	Name = "ComboBackdrop",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	Visible = false,
	ZIndex = 68,
	Parent = ScreenGui,
}) :: TextButton

local ComboMenu = New("Frame", {
	Name = "ComboDropdown",
	Size = UDim2.new(0, 220, 0, 160),
	BackgroundColor3 = Theme.Panel,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 70,
	Parent = ScreenGui,
}) :: Frame
Corner(ComboMenu, 10)
local comboStroke = Stroke(ComboMenu, Theme.BlueGlow, 1.3, 0.2) :: UIStroke
local comboScale = New("UIScale", { Scale = 0.94, Parent = ComboMenu }) :: UIScale

local ComboList = New("ScrollingFrame", {
	Size = UDim2.new(1, -8, 1, -8),
	Position = UDim2.new(0, 4, 0, 4),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = Theme.FrameLine,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 71,
	Parent = ComboMenu,
}) :: ScrollingFrame
New("UIListLayout", {
	Padding = UDim.new(0, 3),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = ComboList,
})

local activeComboArrow: TextLabel? = nil
local activeComboKey: string? = nil

local function closeComboDropdown()
	activeComboKey = nil
	if activeComboArrow then
		Tween(activeComboArrow, 0.14, { Rotation = 0 })
		activeComboArrow = nil
	end
	DropdownBackdrop.Visible = false
	Tween(comboScale, 0.12, { Scale = 0.94 })
	local tw = Tween(ComboMenu, 0.12, { BackgroundTransparency = 1 })
	tw.Completed:Once(function()
		if not DropdownBackdrop.Visible then
			ComboMenu.Visible = false
		end
	end)
end

DropdownBackdrop.MouseButton1Click:Connect(closeComboDropdown)

local rebuildPage: () -> ()

local function openComboDropdown(
	anchor: GuiObject,
	arrow: TextLabel,
	comboKey: string,
	options: { string },
	selectedIdx: number,
	onSelect: (number) -> ()
)
	if activeComboKey == comboKey and ComboMenu.Visible then
		closeComboDropdown()
		return
	end
	if activeComboArrow then
		Tween(activeComboArrow, 0.14, { Rotation = 0 })
	end
	activeComboKey = comboKey
	activeComboArrow = arrow
	Tween(arrow, 0.14, { Rotation = 180 })

	for _, ch in ipairs(ComboList:GetChildren()) do
		if not ch:IsA("UIListLayout") then
			ch:Destroy()
		end
	end

	local rowH = 34
	local menuW = math.clamp(anchor.AbsoluteSize.X * 0.56, 176, 260)
	local totalH = math.min(#options * (rowH + 3) + 8, 224)

	local cam = workspace.CurrentCamera
	local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
	local absPos = anchor.AbsolutePosition
	local absSize = anchor.AbsoluteSize

	local x = math.clamp(absPos.X + absSize.X - menuW, 12, math.max(12, vp.X - menuW - 12))
	local y = absPos.Y + absSize.Y + 6
	if y + totalH > vp.Y - 12 then
		y = math.max(12, absPos.Y - totalH - 6)
	end

	ComboMenu.Size = UDim2.new(0, menuW, 0, totalH)
	ComboMenu.Position = UDim2.new(0, x, 0, y)
	ComboMenu.BackgroundTransparency = 0.04
	comboStroke.Transparency = 0.2
	comboScale.Scale = 0.94

	for i, rawOpt in ipairs(options) do
		local idx = i - 1
		local isSelected = (idx == selectedIdx)
		local labelText = tr(rawOpt)

		local itemBtn = New("TextButton", {
			Size = UDim2.new(1, 0, 0, rowH),
			BackgroundColor3 = if isSelected then Theme.CardActive else Theme.Card,
			BackgroundTransparency = if isSelected then 0.12 else 0.35,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = i,
			ZIndex = 72,
			Parent = ComboList,
		}) :: TextButton
		Corner(itemBtn, 7)

		if isSelected then
			New("Frame", {
				Size = UDim2.new(0, 3, 0.58, 0),
				Position = UDim2.new(0, 6, 0.21, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 73,
				Parent = itemBtn,
			})
		end

		New("TextLabel", {
			Size = UDim2.new(1, -24, 1, 0),
			Position = UDim2.new(0, if isSelected then 16 else 12, 0, 0),
			BackgroundTransparency = 1,
			Text = labelText,
			TextColor3 = if isSelected then Color3.new(1, 1, 1) else Theme.Text,
			Font = if isSelected then TechFont.Bold else TechFont.Medium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 73,
			Parent = itemBtn,
		})

		itemBtn.MouseEnter:Connect(function()
			if not isSelected then
				Tween(itemBtn, 0.12, { BackgroundColor3 = Theme.CardHover, BackgroundTransparency = 0.05 })
			end
		end)
		itemBtn.MouseLeave:Connect(function()
			if not isSelected then
				Tween(itemBtn, 0.12, { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.35 })
			end
		end)
		itemBtn.MouseButton1Click:Connect(function()
			onSelect(idx)
			closeComboDropdown()
		end)
	end

	DropdownBackdrop.Visible = true
	ComboMenu.Visible = true
	Tween(comboScale, 0.18, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

-- ==================== MORE MODAL + COLOR PALETTE ====================
local MoreModal = New("Frame", { Size = UDim2.new(0, 324, 0, 392), Position = UDim2.new(0.5, -162, 0.5, -196), BackgroundColor3 = Theme.Panel, Visible = false, ZIndex = 60, Parent = ScreenGui }) :: Frame
Corner(MoreModal, 10); Stroke(MoreModal, Theme.BlueGlow, 1.4, 0.1)
local MoreTitle = New("TextLabel", { Size = UDim2.new(1, -68, 0, 28), Position = UDim2.new(0, 12, 0, 10), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.Text, Font = TechFont.Bold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 61, Parent = MoreModal }) :: TextLabel
local MorePreview = New("Frame", { Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1, -56, 0, 12), BackgroundColor3 = Theme.Blue, BorderSizePixel = 0, ZIndex = 61, Parent = MoreModal }) :: Frame
Corner(MorePreview, 6); Stroke(MorePreview, Color3.new(1, 1, 1), 1, 0.4)

local MoreBindBtn = New("TextButton", { Size = UDim2.new(1, -24, 0, 30), Position = UDim2.new(0, 12, 0, 44), BackgroundColor3 = Theme.Card, Text = "БИНД: Нет", TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 12, ZIndex = 61, Parent = MoreModal }) :: TextButton
Corner(MoreBindBtn, 6)

local PaletteGrid = New("Frame", { Size = UDim2.new(1, -24, 0, 56), Position = UDim2.new(0, 12, 0, 80), BackgroundTransparency = 1, ZIndex = 61, Parent = MoreModal }) :: Frame
New("UIGridLayout", { CellSize = UDim2.new(0, 32, 0, 24), CellPadding = UDim2.new(0, 5, 0, 6), Parent = PaletteGrid })

local PaletteColors = {
	Color3.fromRGB(255, 70, 95), Color3.fromRGB(255, 130, 55), Color3.fromRGB(245, 195, 45), Color3.fromRGB(95, 225, 115),
	Color3.fromRGB(45, 210, 195), Color3.fromRGB(64, 132, 255), Color3.fromRGB(130, 95, 255), Color3.fromRGB(235, 90, 215),
	Color3.fromRGB(255, 255, 255), Color3.fromRGB(185, 195, 210), Color3.fromRGB(115, 125, 140), Color3.fromRGB(45, 50, 60),
	Color3.fromRGB(155, 35, 55), Color3.fromRGB(24, 88, 224), Color3.fromRGB(25, 145, 85), Color3.fromRGB(210, 145, 20),
}

local paletteR, paletteG, paletteB = 24, 88, 224
local paletteBars: { { fill: Frame, btn: TextButton, lbl: TextLabel } } = {}
local MoreColorBox = New("TextBox", { Size = UDim2.new(0.5, -16, 0, 30), Position = UDim2.new(0, 12, 0, 272), BackgroundColor3 = Theme.Card, Text = "24, 88, 224", TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 12, ClearTextOnFocus = false, ZIndex = 61, Parent = MoreModal }) :: TextBox
Corner(MoreColorBox, 6)
local MoreValBox = New("TextBox", { Size = UDim2.new(0.5, -16, 0, 30), Position = UDim2.new(0.5, 4, 0, 272), BackgroundColor3 = Theme.Card, Text = "0", TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 12, ClearTextOnFocus = false, ZIndex = 61, Parent = MoreModal }) :: TextBox
Corner(MoreValBox, 6)

local function syncPaletteUI(updateText: boolean)
	paletteR = math.clamp(math.floor(paletteR), 0, 255)
	paletteG = math.clamp(math.floor(paletteG), 0, 255)
	paletteB = math.clamp(math.floor(paletteB), 0, 255)
	local col = Color3.fromRGB(paletteR, paletteG, paletteB)
	MorePreview.BackgroundColor3 = col
	if updateText then
		MoreColorBox.Text = string.format("%d, %d, %d", paletteR, paletteG, paletteB)
	end
	local vals = { paletteR, paletteG, paletteB }
	local names = { "R", "G", "B" }
	for i = 1, 3 do
		local b = paletteBars[i]
		if b then
			b.fill.Size = UDim2.new(vals[i] / 255, 0, 1, 0)
			b.lbl.Text = string.format("%s: %d", names[i], vals[i])
		end
	end
end

for _, c in ipairs(PaletteColors) do
	local sw = New("TextButton", { Size = UDim2.new(0, 32, 0, 24), BackgroundColor3 = c, Text = "", AutoButtonColor = false, ZIndex = 62, Parent = PaletteGrid }) :: TextButton
	Corner(sw, 5); Stroke(sw, Color3.new(1, 1, 1), 1, 0.7)
	sw.MouseButton1Click:Connect(function()
		paletteR = math.floor(c.R * 255 + 0.5)
		paletteG = math.floor(c.G * 255 + 0.5)
		paletteB = math.floor(c.B * 255 + 0.5)
		syncPaletteUI(true)
	end)
end

local channelColors = { Color3.fromRGB(255, 75, 95), Color3.fromRGB(75, 225, 125), Color3.fromRGB(75, 145, 255) }
for idx = 1, 3 do
	local y = 144 + (idx - 1) * 40
	local lbl = New("TextLabel", { Size = UDim2.new(0, 66, 0, 18), Position = UDim2.new(0, 12, 0, y), BackgroundTransparency = 1, Text = "R: 0", TextColor3 = Theme.Muted, Font = TechFont.Bold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 61, Parent = MoreModal }) :: TextLabel
	local bar = New("TextButton", { Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 12, 0, y + 20), BackgroundColor3 = Theme.Card, Text = "", AutoButtonColor = false, ZIndex = 61, Parent = MoreModal }) :: TextButton
	Corner(bar, 5)
	local fill = New("Frame", { Size = UDim2.new(0.5, 0, 1, 0), BackgroundColor3 = channelColors[idx], BorderSizePixel = 0, ZIndex = 62, Parent = bar }) :: Frame
	Corner(fill, 5)
	paletteBars[idx] = { fill = fill, btn = bar, lbl = lbl }
	local draggingCh = false
	local function setCh(posX: number)
		local r = math.clamp((posX - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1) * 255
		if idx == 1 then paletteR = r elseif idx == 2 then paletteG = r else paletteB = r end
		syncPaletteUI(true)
	end
	bar.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingCh = true; setCh(i.Position.X) end
	end)
	UserInputService.InputEnded:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingCh = false end
	end)
	UserInputService.InputChanged:Connect(function(i: InputObject)
		if draggingCh and i.UserInputType == Enum.UserInputType.MouseMovement then setCh(i.Position.X) end
	end)
end

MoreColorBox.FocusLost:Connect(function()
	local rStr, gStr, bStr = MoreColorBox.Text:match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
	local rNum, gNum, bNum = tonumber(rStr), tonumber(gStr), tonumber(bStr)
	if rNum and gNum and bNum then
		paletteR, paletteG, paletteB = rNum, gNum, bNum
		syncPaletteUI(false)
	end
end)

local MoreSaveBtn = New("TextButton", { Size = UDim2.new(0.5, -16, 0, 36), Position = UDim2.new(0, 12, 1, -48), BackgroundColor3 = Theme.Blue, Text = "OK", TextColor3 = Color3.new(1, 1, 1), Font = TechFont.Bold, TextSize = 12, ZIndex = 61, Parent = MoreModal }) :: TextButton
Corner(MoreSaveBtn, 6)
local MoreCloseBtn = New("TextButton", { Size = UDim2.new(0.5, -16, 0, 36), Position = UDim2.new(0.5, 4, 1, -48), BackgroundColor3 = Theme.Card, Text = "X", TextColor3 = Theme.Muted, Font = TechFont.Bold, TextSize = 12, ZIndex = 61, Parent = MoreModal }) :: TextButton
Corner(MoreCloseBtn, 6)

local activeMoreId: string? = nil
local function openMoreModal(id: string, title: string)
	closeComboDropdown()
	activeMoreId = id
	local v = getValue(id)
	local col = normalizeColor(v.color)
	MoreTitle.Text = title
	MoreBindBtn.Text = tr("BIND") .. ": " .. (if v.key then v.key.Name else tr("None"))
	paletteR = math.floor((col[1] or 0) * 255 + 0.5)
	paletteG = math.floor((col[2] or 0) * 255 + 0.5)
	paletteB = math.floor((col[3] or 0) * 255 + 0.5)
	syncPaletteUI(true)
	MoreValBox.Text = tostring(v.amount or 0)
	MoreModal.Visible = true
end

MoreBindBtn.MouseButton1Click:Connect(function()
	if activeMoreId then
		State.Binding = activeMoreId
		MoreBindBtn.Text = tr("BIND") .. ": ..."
	end
end)
MoreBindBtn.MouseButton2Click:Connect(function()
	local id = activeMoreId
	if id then
		getValue(id).key = nil
		MoreBindBtn.Text = tr("BIND") .. ": " .. tr("None")
	end
end)
MoreSaveBtn.MouseButton1Click:Connect(function()
	local id = activeMoreId
	if not id then
		return
	end
	local v = getValue(id)
	v.color = {
		math.clamp(paletteR / 255, 0, 1),
		math.clamp(paletteG / 255, 0, 1),
		math.clamp(paletteB / 255, 0, 1),
		1,
	}
	local n = tonumber(MoreValBox.Text)
	if n then
		v.amount = math.clamp(math.floor(n), 0, 400)
	end
	MoreModal.Visible = false
	activeMoreId = nil
end)
MoreCloseBtn.MouseButton1Click:Connect(function()
	MoreModal.Visible = false
	activeMoreId = nil
end)

do
	local drag = false
	local startIn = Vector2.zero
	local startPos = UDim2.new()
	MainShell.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 and (i.Position.Y - MainShell.AbsolutePosition.Y) < 80 then
			closeComboDropdown()
			drag = true
			startIn = Vector2.new(i.Position.X, i.Position.Y)
			startPos = MainShell.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					drag = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i: InputObject)
		if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = Vector2.new(i.Position.X, i.Position.Y) - startIn
			MainShell.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local function refreshMaster()
	local hasMaster = State.Page < 2
	MasterCard.Visible = hasMaster
	ContentHolder.Position = if hasMaster then UDim2.new(0, 104, 0, 224) else UDim2.new(0, 104, 0, 146)
	ContentHolder.Size = if hasMaster then UDim2.new(1, -110, 0, 428) else UDim2.new(1, -110, 0, 506)
	if not hasMaster then
		return
	end
	local id = State.Section .. "master"
	local v = getValue(id)
	local pageHeaders = Headers[State.Page]
	local hdr = (pageHeaders and pageHeaders[State.Sub[State.Page] + 1]) or Titles[State.Page + 1]
	MasterTitle.Text = tr(if v.on then "Disable: " else "Enable: ") .. tr(hdr)
	MasterBindBtn.Text = if State.Binding == id then "..." elseif v.key then v.key.Name else tr("None")

	Tween(masterTint, 0.22, { BackgroundTransparency = if v.on then 0.26 else 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Tween(masterEdgeHighlight, 0.22, { BackgroundTransparency = if v.on then 0.35 else 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Tween(masterStroke, 0.22, {
		Color = if v.on then Color3.fromRGB(110, 178, 255) else Theme.Stroke,
		Transparency = if v.on then 0.1 else 0.5,
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Tween(pillStroke, 0.22, { Transparency = if v.on then 0.25 else 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	MasterPill.BackgroundColor3 = if v.on then Theme.Blue else Theme.PillOff
	Tween(MasterKnob, 0.22, {
		Position = if v.on then UDim2.new(1, -22, 0.5, -9) else UDim2.new(0, 4, 0.5, -9),
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

local function toggleMaster()
	local v = getValue(State.Section .. "master")
	v.on = not v.on
	playMasterToggleEffects(v.on)
	refreshMaster()
end

MasterHitBtn.MouseButton1Click:Connect(toggleMaster)
MasterPill.MouseButton1Click:Connect(toggleMaster)
MasterHitBtn.MouseEnter:Connect(function()
	local v = getValue(State.Section .. "master")
	if not v.on then
		Tween(MasterCard, 0.16, { BackgroundColor3 = Theme.CardHover })
	end
end)
MasterHitBtn.MouseLeave:Connect(function()
	local v = getValue(State.Section .. "master")
	if not v.on then
		Tween(MasterCard, 0.16, { BackgroundColor3 = Color3.fromRGB(16, 17, 20) })
	end
end)
MasterBindBtn.MouseButton1Click:Connect(function()
	State.Binding = State.Section .. "master"
	refreshMaster()
end)
MasterBindBtn.MouseButton2Click:Connect(function()
	getValue(State.Section .. "master").key = nil
	refreshMaster()
end)

local function clearContent()
	for _, ch in ipairs(ContentHolder:GetChildren()) do
		if not ch:IsA("UIGridLayout") then
			ch:Destroy()
		end
	end
end

local function buildCollection()
	ContentLayout.CellSize = UDim2.new(1, 0, 0, 46)
	local index = if State.Page == 6 then State.Sub[6] else (6 + State.Sub[7])
	local isConfigs = index == 7
	local isScripts = index == 8
	local entries = State.Library[State.Section]
	if not entries then
		entries = {}
		State.Library[State.Section] = entries
	end

	local topBar = New("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, LayoutOrder = 0, Parent = ContentHolder }) :: Frame
	local input = New("TextBox", { Size = UDim2.new(1, -166, 1, 0), BackgroundColor3 = Theme.Card, Text = "", PlaceholderText = tr(if index == 0 then "ENTER NICKNAME" else "ENTER NAME"), PlaceholderColor3 = Theme.Muted, TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 13, ClearTextOnFocus = false, Parent = topBar }) :: TextBox
	Corner(input, 8); Stroke(input, Theme.Stroke, 1, 0.5)
	local applyBtn = New("TextButton", { Size = UDim2.new(0, 156, 1, 0), Position = UDim2.new(1, -156, 0, 0), BackgroundColor3 = Theme.Blue, Text = tr("APPLY"), TextColor3 = Color3.new(1, 1, 1), Font = TechFont.Bold, TextSize = 12, Parent = topBar }) :: TextButton
	Corner(applyBtn, 8)

	local function addEntry()
		local key = input.Text
		if key == "" then
			return
		end
		if entries[key] == nil then
			entries[key] = if isConfigs then cloneValues(State.Values) else ""
		end
		input.Text = ""
		saveLibrary()
		rebuildPage()
	end
	applyBtn.MouseButton1Click:Connect(addEntry)
	input.FocusLost:Connect(function(enter: boolean)
		if enter then
			addEntry()
		end
	end)

	local order = 1
	for key, val in pairs(entries) do
		local rowFrame = New("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Theme.Card, LayoutOrder = order, Parent = ContentHolder }) :: Frame
		Corner(rowFrame, 8); Stroke(rowFrame, Theme.Stroke, 1, 0.55)
		order += 1
		New("TextLabel", { Size = UDim2.new(0.45, -12, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1, Text = tostring(key), TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = rowFrame })
		local offset = 12
		local function act(txt: string, bg: Color3, cb: () -> ())
			local b = New("TextButton", { Size = UDim2.new(0, 88, 0, 30), Position = UDim2.new(1, -(offset + 88), 0.5, -15), BackgroundColor3 = bg, Text = txt, TextColor3 = Color3.new(1, 1, 1), Font = TechFont.Bold, TextSize = 11, Parent = rowFrame }) :: TextButton
			Corner(b, 6)
			offset += 94
			b.MouseButton1Click:Connect(cb)
		end
		act(tr("DELETE"), Color3.fromRGB(130, 32, 48), function()
			entries[key] = nil
			saveLibrary()
			rebuildPage()
		end)
		if isScripts or index == 5 then
			act(tr("EDIT"), Theme.BindBg, function()
				local editBox = New("TextBox", {
					Size = UDim2.new(1, 0, 0, if isScripts then 120 else 44),
					BackgroundColor3 = Theme.CardHover,
					Text = tostring(val),
					MultiLine = isScripts,
					ClearTextOnFocus = false,
					TextColor3 = Theme.Text,
					Font = Enum.Font.Code,
					TextSize = 12,
					LayoutOrder = 999,
					Parent = ContentHolder,
				}) :: TextBox
				Corner(editBox, 8)
				editBox.FocusLost:Connect(function()
					entries[key] = editBox.Text
					saveLibrary()
					rebuildPage()
				end)
			end)
		end
		if isConfigs then
			act(tr("REWRITE"), Theme.BindBg, function()
				entries[key] = cloneValues(State.Values)
				saveLibrary()
			end)
			act(tr("OPEN"), Theme.Blue, function()
				if type(val) == "table" then
					State.Values = cloneValues(val :: { [string]: ValueEntry })
					rebuildPage()
				end
			end)
		end
	end
end

local function buildRow(raw: string, order: number)
	local mode = string.sub(raw, 1, 1)
	local hasPrefix = (mode == "#" or mode == "?" or mode == "@")
	local name = if hasPrefix then string.sub(raw, 2) else raw
	local id = State.Section .. name
	local v = getValue(id)
	local text = tr(name)
	local isWideCombo = (mode == "?" and name == "Selected type: ")

	local card = New("Frame", {
		Size = if isWideCombo then UDim2.new(1, 0, 0, 56) else UDim2.new(0.492, 0, 0, 56),
		BackgroundColor3 = if (mode ~= "#" and mode ~= "?" and mode ~= "@" and v.on) then Theme.CardActive else Theme.Card,
		LayoutOrder = order,
		Parent = ContentHolder,
	}) :: Frame
	Corner(card, 8)
	local cardStroke = Stroke(
		card,
		if (mode ~= "#" and mode ~= "?" and mode ~= "@" and v.on) then Theme.BlueGlow else Theme.Stroke,
		1,
		if (mode ~= "#" and mode ~= "?" and mode ~= "@" and v.on) then 0.25 else 0.55
	) :: UIStroke

	if mode == "#" then
		local maxVal = getSliderMax(name)
		New("TextLabel", { Size = UDim2.new(1, -90, 0, 20), Position = UDim2.new(0, 16, 0, 8), BackgroundTransparency = 1, Text = text, TextColor3 = Theme.Muted, Font = TechFont.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
		local valLbl = New("TextLabel", { Size = UDim2.new(0, 60, 0, 20), Position = UDim2.new(1, -76, 0, 8), BackgroundTransparency = 1, Text = tostring(v.amount or 0), TextColor3 = Theme.Text, Font = TechFont.Bold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Parent = card }) :: TextLabel
		local track = New("TextButton", { Size = UDim2.new(1, -32, 0, 4), Position = UDim2.new(0, 16, 0, 40), BackgroundColor3 = Color3.fromRGB(58, 61, 68), Text = "", AutoButtonColor = false, Parent = card }) :: TextButton
		Corner(track, 2)
		local ratio = math.clamp((v.amount or 0) / maxVal, 0, 1)
		local fill = New("Frame", { Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(220, 224, 230), BorderSizePixel = 0, Parent = track }) :: Frame
		local knob = New("Frame", { Size = UDim2.new(0, 12, 0, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(ratio, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track }) :: Frame
		Corner(knob, 6)
		local dragging = false
		local function updateSlider(pos: Vector3)
			local r = math.clamp((pos.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			v.amount = math.floor(r * maxVal + 0.5)
			fill.Size = UDim2.new(r, 0, 1, 0)
			knob.Position = UDim2.new(r, 0, 0.5, 0)
			valLbl.Text = tostring(v.amount)
		end
		track.InputBegan:Connect(function(i: InputObject)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; updateSlider(i.Position) end
		end)
		UserInputService.InputEnded:Connect(function(i: InputObject)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
		end)
		UserInputService.InputChanged:Connect(function(i: InputObject)
			if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then updateSlider(i.Position) end
		end)
	elseif mode == "?" then
		local options = { "General", "Pistol", "SMG", "Rifle", "Sniper" }
		if name == "BONES SETTINGS" then
			options = { "Head", "Neck", "Body", "Nearest" }
		elseif name == "IGNORED FRACTIONS: " then
			options = { "None" }
			for k in pairs(State.Library["6/1/"] or {}) do table.insert(options, k) end
		elseif name == "PROTECTION MODE: " then
			options = { "None", "Phantom" }
		elseif name == "LANGUAGE: " then
			options = { "Русский", "English" }
			if v._langInit == nil then v._langInit = true; v.amount = if State.Ru then 0 else 1 end
		end
		v.amount = math.clamp(v.amount or 0, 0, #options - 1)
		local btn = New("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = card }) :: TextButton
		local optText = tr(options[v.amount + 1])
		local leftText = if isWideCombo then (text .. optText) else (text .. "  " .. optText)
		New("TextLabel", { Size = UDim2.new(1, -54, 1, 0), Position = UDim2.new(0, 16, 0, 0), BackgroundTransparency = 1, Text = leftText, TextColor3 = if isWideCombo then Theme.Text else Theme.Muted, Font = TechFont.Medium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = btn })
		local arrow = New("TextLabel", { Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -36, 0, 0), BackgroundTransparency = 1, Text = "▾", TextColor3 = Theme.Text, Font = TechFont.Bold, TextSize = 14, Parent = btn }) :: TextLabel

		btn.MouseEnter:Connect(function() Tween(card, 0.14, { BackgroundColor3 = Theme.CardHover }) end)
		btn.MouseLeave:Connect(function() Tween(card, 0.14, { BackgroundColor3 = Theme.Card }) end)
		btn.MouseButton1Click:Connect(function()
			openComboDropdown(card, arrow, id, options, v.amount, function(chosenIdx: number)
				v.amount = chosenIdx
				if name == "LANGUAGE: " then State.Ru = (v.amount == 0) end
				rebuildPage()
			end)
		end)
	else
		local lbl = New("TextLabel", {
			Size = UDim2.new(1, -120, 1, 0), Position = UDim2.new(0, 16, 0, 0), BackgroundTransparency = 1,
			Text = text, TextColor3 = if v.on then Theme.Text else Theme.Muted, Font = TechFont.Medium, TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 20, Parent = card,
		}) :: TextLabel
		if mode == "@" then
			local keyBtn = New("TextButton", { Size = UDim2.new(0, 82, 0, 28), Position = UDim2.new(1, -96, 0.5, -14), BackgroundColor3 = Theme.BindBg, Text = if State.Binding == id then "..." elseif v.key then v.key.Name else tr("None"), TextColor3 = Theme.Text, Font = TechFont.Bold, TextSize = 11, ZIndex = 21, Parent = card }) :: TextButton
			Corner(keyBtn, 6)
			keyBtn.MouseButton1Click:Connect(function() State.Binding = id; keyBtn.Text = "..." end)
			keyBtn.MouseButton2Click:Connect(function() v.key = nil; keyBtn.Text = tr("None") end)
		else
			local hitBtn = New("TextButton", { Size = UDim2.new(1, -104, 1, 0), Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 19, Parent = card }) :: TextButton
			local colNorm = normalizeColor(v.color)
			local dot = New("Frame", { Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(1, -110, 0.5, -5), BackgroundColor3 = Color3.new(colNorm[1], colNorm[2], colNorm[3]), BorderSizePixel = 0, ZIndex = 21, Parent = card }) :: Frame
			Corner(dot, 5)
			local gearBtn = New("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -94, 0.5, -12), BackgroundTransparency = 1, Text = "⚙", TextColor3 = if v.on then Theme.Text else Theme.Gear, Font = TechFont.Bold, TextSize = 16, ZIndex = 21, Parent = card }) :: TextButton
			gearBtn.MouseButton1Click:Connect(function() openMoreModal(id, text) end)
			local pill = New("TextButton", { Size = UDim2.new(0, 48, 0, 26), Position = UDim2.new(1, -62, 0.5, -13), BackgroundColor3 = if v.on then Color3.fromRGB(255, 255, 255) else Theme.PillOff, Text = "", AutoButtonColor = false, ZIndex = 21, Parent = card }) :: TextButton
			Corner(pill, 4)
			local knob = New("Frame", { Size = UDim2.new(0, 18, 0, 18), Position = if v.on then UDim2.new(1, -22, 0.5, -9) else UDim2.new(0, 4, 0.5, -9), BackgroundColor3 = if v.on then Theme.Blue else Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 22, Parent = pill }) :: Frame
			Corner(knob, 3)

			local function applyVisualState()
				Tween(card, 0.16, { BackgroundColor3 = if v.on then Theme.CardActive else Theme.Card })
				Tween(cardStroke, 0.16, { Color = if v.on then Theme.BlueGlow else Theme.Stroke, Transparency = if v.on then 0.25 else 0.55 })
				lbl.TextColor3 = if v.on then Theme.Text else Theme.Muted
				gearBtn.TextColor3 = if v.on then Theme.Text else Theme.Gear
				pill.BackgroundColor3 = if v.on then Color3.fromRGB(255, 255, 255) else Theme.PillOff
				Tween(knob, 0.16, { Position = if v.on then UDim2.new(1, -22, 0.5, -9) else UDim2.new(0, 4, 0.5, -9), BackgroundColor3 = if v.on then Theme.Blue else Color3.new(1, 1, 1) }, Enum.EasingStyle.Back)
			end
			local function toggle() v.on = not v.on; applyVisualState() end
			hitBtn.MouseButton1Click:Connect(toggle); pill.MouseButton1Click:Connect(toggle)
			hitBtn.MouseEnter:Connect(function() if not v.on then Tween(card, 0.14, { BackgroundColor3 = Theme.CardHover }) end end)
			hitBtn.MouseLeave:Connect(function() if not v.on then Tween(card, 0.14, { BackgroundColor3 = Theme.Card }) end end)
		end
	end
end

local function rebuildSubBar()
	for _, ch in ipairs(SubBar:GetChildren()) do
		if not ch:IsA("UIListLayout") then ch:Destroy() end
	end
	local pageTabs = Tabs[State.Page] or {}
	local curSub = State.Sub[State.Page] or 0
	for i, name in ipairs(pageTabs) do
		local idx = i - 1
		local active = (idx == curSub)
		local txt = tr(name)
		local w = math.clamp(#txt * 9.5 + 32, 92, 168)
		local sb = New("TextButton", {
			Size = UDim2.new(0, w, 0, 38),
			BackgroundColor3 = if active then Theme.TabActive else Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = if active then 0 else 1,
			Text = txt, TextColor3 = if active then Theme.Text else Theme.Muted, Font = TechFont.Bold, TextSize = 12, Parent = SubBar,
		}) :: TextButton
		Corner(sb, 6)
		sb.MouseButton1Click:Connect(function() State.Sub[State.Page] = idx; rebuildPage() end)
	end
end

rebuildPage = function()
	closeComboDropdown()
	local subIdx = State.Sub[State.Page] or 0
	State.Section = tostring(State.Page) .. "/" .. tostring(subIdx) .. "/"
	HeaderLabel.Text = tr(Titles[State.Page + 1])
	for pageIdx, btn in pairs(RailBtns) do
		Tween(btn, 0.15, { BackgroundTransparency = if pageIdx == State.Page then 0 else 1 })
	end
	rebuildSubBar()
	refreshMaster()
	clearContent()
	if State.Page == 6 or (State.Page == 7 and subIdx > 0) then
		buildCollection()
	else
		ContentLayout.CellSize = UDim2.new(0.492, 0, 0, 56)
		for i, item in ipairs(getRows(State.Page, subIdx)) do buildRow(item, i) end
	end
end

for pageIdx, btn in pairs(RailBtns) do
	btn.MouseButton1Click:Connect(function() State.Page = pageIdx; rebuildPage() end)
end

local transitioning = false
local function login()
	if transitioning then return end
	if LoginBox.Text == "" or PassBox.Text == "" then AuthErr.Text = "Введите логин и пароль"; return end
	transitioning = true; State.Authenticated = true; saveLibrary()
	Tween(formCanvas, 0.2, { Scale = 0.9 }); AuthForm.Visible = false
	Tween(BrandHeader, 0.55, { Position = UDim2.new(0.5, -160, 0.5, -46) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	Tween(brandScale, 0.55, { Scale = 1.12 }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	planetDriftX = 0.88; planetDriftY = 0.46
	Tween(planetScale, 0.95, { Scale = 1.08 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	task.wait(0.62)
	Tween(ShellCard, 0.45, { Size = UDim2.new(0, 460, 0, 650), Position = UDim2.new(0.5, -230, 0.5, -325) }, Enum.EasingStyle.Quint)
	Tween(shellStroke, 0.45, { Color = Color3.fromRGB(72, 54, 24), Transparency = 0.2 })
	Tween(BrandHeader, 0.45, { Position = UDim2.new(0, 26, 0, 28) }, Enum.EasingStyle.Quint)
	Tween(brandScale, 0.45, { Scale = 0.78 }, Enum.EasingStyle.Quint)
	AvatarBtn.Visible = true
	Tween(AvatarBtn, 0.35, { BackgroundTransparency = 0 }); Tween(avatarHead, 0.35, { BackgroundTransparency = 0 }); Tween(avatarBody, 0.35, { BackgroundTransparency = 0 })
	syncPlaceUI(false); PlaceStage.Visible = true
	Tween(placeScale, 0.4, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	transitioning = false
end

local function launchSelectedPlace()
	local item = Places[State.SelectedPlace] or Places[1]
	item.owned = true
	if planetConn then planetConn:Disconnect(); planetConn = nil end
	Tween(placeScale, 0.22, { Scale = 0.94 })
	task.wait(0.2)
	ShellCard:Destroy()
	State.Page = item.defaultPage; MainShell.Visible = true; mainScale.Scale = 0.96
	rebuildPage()
	Tween(mainScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

ActionPlaceBtn.MouseButton1Click:Connect(launchSelectedPlace)
AuthBtn.MouseButton1Click:Connect(login)
PassBox.FocusLost:Connect(function(enter: boolean) if enter then login() end end)

local function cleanupAll()
	if planetConn then planetConn:Disconnect(); planetConn = nil end
	if masterConn then masterConn:Disconnect(); masterConn = nil end
	local unloadHook = State.UnloadHook
	if unloadHook then pcall(unloadHook) end
end

UserInputService.InputBegan:Connect(function(input: InputObject, gp: boolean)
	if gp or not State.Authenticated then return end
	local bindingId = State.Binding
	if bindingId then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			State.Binding = nil
			local keyVal: Enum.KeyCode? = if input.KeyCode == Enum.KeyCode.Escape then nil else input.KeyCode
			getValue(bindingId).key = keyVal
			if activeMoreId == bindingId then MoreBindBtn.Text = tr("BIND") .. ": " .. (if keyVal then keyVal.Name else tr("None")) end
			rebuildPage()
		end
		return
	end
	if input.KeyCode == State.ToggleKey then
		closeComboDropdown(); State.Visible = not State.Visible; MainShell.Visible = State.Visible
		return
	end
	for id, v in pairs(State.Values) do
		if v.key and input.KeyCode == v.key then
			if id == "7/0/UNLOAD CHEAT" then cleanupAll(); ScreenGui:Destroy(); return
			elseif id == "7/0/OPEN MENU" then State.Page = 0; State.Visible = true; MainShell.Visible = true; rebuildPage()
			else v.on = not v.on; if string.sub(id, 1, #State.Section) == State.Section then rebuildPage() end end
		end
	end
end)

-- ============================================================================
--  РАСШИРЕННАЯ ИНТЕГРАЦИЯ ФУНКЦИОНАЛА (VISUALS + WORLD + VEHICLE + AIM/TRIG)
-- ============================================================================
do
	local camera = workspace.CurrentCamera
	local mouse = player:GetMouse()

	local VirtualInput: any = nil
	pcall(function() VirtualInput = game:GetService("VirtualInputManager") end)

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if workspace.CurrentCamera then camera = workspace.CurrentCamera end
	end)

	local SETTINGS_FOLDER = "1337LeetCheatConfig"
	local SETTINGS_FILE = SETTINGS_FOLDER .. "/orbit_library.json"

	State.SaveHook = function(lib: LibraryMap)
		pcall(function()
			local mk = (getgenv and (getgenv() :: any).makefolder) or (makefolder :: any)
			local wf = (getgenv and (getgenv() :: any).writefile) or (writefile :: any)
			if not mk or not wf then return end
			mk(SETTINGS_FOLDER); wf(SETTINGS_FILE, HttpService:JSONEncode(lib))
		end)
	end

	State.LoadHook = function(): LibraryMap?
		local rf = (getgenv and (getgenv() :: any).readfile) or (readfile :: any)
		if not rf then return nil end
		local ok, raw = pcall(rf, SETTINGS_FILE)
		if not ok or type(raw) ~= "string" then return nil end
		local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if okDec and type(decoded) == "table" then return decoded :: LibraryMap end
		return nil
	end

	local function isOn(id: string): boolean
		local v = State.Values[id]
		return v ~= nil and v.on == true
	end

	local function getAmt(id: string, fallback: number): number
		local v = State.Values[id]
		if v and type(v.amount) == "number" and v.amount > 0 then return v.amount end
		return fallback
	end

	local function getColor3(id: string, fallback: Color3): Color3
		local v = State.Values[id]
		local c = v and v.color
		if type(c) == "table" then
			return Color3.new(
				math.clamp(tonumber(c[1]) or fallback.R, 0, 1),
				math.clamp(tonumber(c[2]) or fallback.G, 0, 1),
				math.clamp(tonumber(c[3]) or fallback.B, 0, 1)
			)
		end
		return fallback
	end

	local function isFriendTarget(plr: Player): boolean
		local ok, res = pcall(function() return player:IsFriendsWith(plr.UserId) end)
		if ok and res then return true end
		local friendList = State.Library["6/0/"]
		return friendList ~= nil and friendList[plr.Name] ~= nil
	end

	local function isPlayerDead(_char: Model, hum: Humanoid): boolean
		return hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead
	end

	local function isPlayerInVehicle(char: Model, hum: Humanoid): boolean
		return hum.SeatPart ~= nil or char:FindFirstChildWhichIsA("VehicleSeat", true) ~= nil
	end

	local function getArmorValue(plr: Player, char: Model): (number, number)
		local armorAttr = char:GetAttribute("Armor") or plr:GetAttribute("Armor")
		local maxArmorAttr = char:GetAttribute("MaxArmor") or plr:GetAttribute("MaxArmor") or 100
		if type(armorAttr) == "number" then
			return armorAttr, if type(maxArmorAttr) == "number" and maxArmorAttr > 0 then maxArmorAttr else 100
		end
		local armObj = char:FindFirstChild("Armor") or plr:FindFirstChild("Armor")
		if armObj and (armObj:IsA("NumberValue") or armObj:IsA("IntValue")) then return (armObj :: any).Value, 100 end
		return 0, 100
	end

	local function isAdminPlayer(plr: Player): boolean
	local char = plr.Character
	if char then
		if char:FindFirstChildWhichIsA("ForceField") ~= nil then
			return true
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and (hum.MaxHealth >= 1e6 or hum.Health >= 1e6) then
			return true
		end
		local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local head = char:FindFirstChild("Head") :: BasePart?
		if hrp and head and head.Transparency >= 0.92 and hrp.Transparency >= 0.92 then
			return true
		end
	end

	local team = plr.Team
	local teamName = if team then string.lower(team.Name) else ""
	if string.find(teamName, "admin", 1, true) ~= nil
		or string.find(teamName, "mod", 1, true) ~= nil
		or string.find(teamName, "staff", 1, true) ~= nil
	then
		return true
	end

	local rawRole = plr:GetAttribute("Role")
		or plr:GetAttribute("Rank")
		or plr:GetAttribute("Admin")
	local role = if rawRole ~= nil then string.lower(tostring(rawRole)) else ""

	return role == "true"
		or string.find(role, "admin", 1, true) ~= nil
		or string.find(role, "mod", 1, true) ~= nil
		or string.find(role, "owner", 1, true) ~= nil
end

	local function shouldIgnoreTarget(section: string, plr: Player?, char: Model, hum: Humanoid): boolean
		if plr then
			if plr == player then return true end
			if isOn(section .. "IGNORE PLAYERS") then return true end
			if isOn(section .. "IGNORE SAME FRACTION") and player.Team and plr.Team == player.Team then return true end
			if isOn(section .. "IGNORE FRIENDS") and isFriendTarget(plr) then return true end
			if isOn(section .. "IGNORE ADMINS") and isAdminPlayer(plr) then return true end
		else
			if isOn(section .. "IGNORE PEDS") then return true end
		end
		if isOn(section .. "IGNORE DEAD") and isPlayerDead(char, hum) then return true end
		if isOn(section .. "IGNORE IN VEHICLE") and isPlayerInVehicle(char, hum) then return true end
		return false
	end

	local function getBonePart(character: Model, idx: number): BasePart?
		if idx == 0 then return character:FindFirstChild("Head") :: BasePart?
		elseif idx == 1 then return (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Head")) :: BasePart?
		elseif idx == 2 then return (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart")) :: BasePart? end
		return character:FindFirstChild("HumanoidRootPart") :: BasePart?
	end

	local function isEnemyVisible(fromPos: Vector3, targetPart: BasePart, character: Model): boolean
		local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
		local filterList: { Instance } = {}
		if player.Character then table.insert(filterList, player.Character) end
		if camera then table.insert(filterList, camera) end
		params.FilterDescendantsInstances = filterList
		local hit = workspace:Raycast(fromPos, targetPart.Position - fromPos, params)
		return (not hit) or hit.Instance:IsDescendantOf(character)
	end

	local lastNpcScan = 0
	local cachedNpcs: { Model } = {}
	local function getCachedNpcs(): { Model }
		if os.clock() - lastNpcScan >= 1.5 then
			lastNpcScan = os.clock(); table.clear(cachedNpcs)
			for _, inst in ipairs(workspace:GetDescendants()) do
				if inst:IsA("Humanoid") and inst.Parent and inst.Parent:IsA("Model") then
					local m = inst.Parent :: Model
					if Players:GetPlayerFromCharacter(m) == nil and m:FindFirstChild("HumanoidRootPart") then table.insert(cachedNpcs, m) end
				end
			end
		end
		return cachedNpcs
	end

	local function findBestTarget(section: string, boneIdx: number, radius: number, maxDist: number): (Player?, BasePart?)
		local cam = workspace.CurrentCamera
		if not cam then return nil, nil end
		local camPos = cam.CFrame.Position
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local checkVis = isOn(section .. "IS VISIBLE")
		local bestPlr: Player? = nil; local bestPart: BasePart? = nil; local bestDist2D = math.huge
		local function considerModel(plr: Player?, char: Model, hum: Humanoid)
			if shouldIgnoreTarget(section, plr, char, hum) then return end
			local part = getBonePart(char, boneIdx)
			if not part or (part.Position - camPos).Magnitude > maxDist then return end
			local screenPt, onScreen = cam:WorldToViewportPoint(part.Position)
			if not onScreen or screenPt.Z <= 0 then return end
			local dist2D = (Vector2.new(screenPt.X, screenPt.Y) - center).Magnitude
			if dist2D > radius or (checkVis and not isEnemyVisible(camPos, part, char)) then return end
			if dist2D < bestDist2D then bestDist2D = dist2D; bestPlr = plr; bestPart = part end
		end
		if not isOn(section .. "IGNORE PLAYERS") then
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
				if char and hum then considerModel(plr, char, hum) end
			end
		end
		if not isOn(section .. "IGNORE PEDS") then
			for _, npc in ipairs(getCachedNpcs()) do
				local hum = npc:FindFirstChildOfClass("Humanoid")
				if hum then considerModel(nil, npc, hum) end
			end
		end
		return bestPlr, bestPart
	end

	-- ==================== VEHICLE (3/0/) HELPERS ====================
	local function getVehicleRoot(): (BasePart?, Model?)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or not hum.Sit then return nil, nil end
		local seatInst = hum.SeatPart
		if not seatInst or not seatInst:IsA("BasePart") then return nil, nil end
		local seat = seatInst :: BasePart
		local model = seat:FindFirstAncestorOfClass("Model")
		if model then
			local root = model.PrimaryPart or (model:FindFirstChild("HumanoidRootPart") :: BasePart?) or seat
			return root, model
		end
		return seat, nil
	end

	local function isVehicleModel(model: Instance?): boolean
		if not model or not model:IsA("Model") then return false end
		for _, child in ipairs(model:GetDescendants()) do
			if child:IsA("VehicleSeat") or child:IsA("Seat") then return true end
		end
		return false
	end

	local vehFlyBV: BodyVelocity? = nil
	local vehFlyBG: BodyGyro? = nil
	local vehFlyRoot: BasePart? = nil

	local function stopVehFly()
		if vehFlyBV then vehFlyBV:Destroy(); vehFlyBV = nil end
		if vehFlyBG then vehFlyBG:Destroy(); vehFlyBG = nil end
		if vehFlyRoot and vehFlyRoot.Parent then
			vehFlyRoot.AssemblyLinearVelocity = Vector3.zero
			vehFlyRoot.AssemblyAngularVelocity = Vector3.zero
		end
		vehFlyRoot = nil
	end

	local function ensureVehFly(root: BasePart)
		if vehFlyRoot == root and vehFlyBV and vehFlyBG then return end
		stopVehFly(); vehFlyRoot = root
		local bv = Instance.new("BodyVelocity"); bv.Name = "OrbitVehFly"; bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); bv.P = 10000; bv.Velocity = Vector3.zero; bv.Parent = root
		local bg = Instance.new("BodyGyro"); bg.Name = "OrbitVehAntiFlip"; bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9); bg.P = 1e5; bg.D = 500; bg.Parent = root
		vehFlyBV = bv; vehFlyBG = bg
	end

	local savedOwnCarCollide: { [BasePart]: boolean } = {}
	local savedGlobalCarCollide: { [BasePart]: boolean } = {}
	local globalCarNoclipActive = false
	local globalCarConn: RBXScriptConnection? = nil

	local function setOwnCarNoclip(model: Model?, enable: boolean)
		local active: boolean = (enable == true)
		if active and model then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					local part = d :: BasePart
					if savedOwnCarCollide[part] == nil then
						savedOwnCarCollide[part] = part.CanCollide
					end
					part.CanCollide = false
				end
			end
		elseif (not active) and (next(savedOwnCarCollide) ~= nil) then
			for part, oldVal in pairs(savedOwnCarCollide) do
				if part and part.Parent then
					part.CanCollide = (oldVal == true)
				end
			end
			table.clear(savedOwnCarCollide)
		end
	end

	local function setGlobalCarNoclip(enable: boolean)
		if enable and not globalCarNoclipActive then
			globalCarNoclipActive = true
			for _, inst in ipairs(workspace:GetDescendants()) do
				if inst:IsA("BasePart") then
					local part = inst :: BasePart
					local m = part:FindFirstAncestorOfClass("Model")
					if isVehicleModel(m) then
						if savedGlobalCarCollide[part] == nil then savedGlobalCarCollide[part] = part.CanCollide end
						part.CanCollide = false
					end
				end
			end
			globalCarConn = workspace.DescendantAdded:Connect(function(desc)
				if not globalCarNoclipActive or not desc:IsA("BasePart") then return end
				local part = desc :: BasePart
				local m = part:FindFirstAncestorOfClass("Model")
				if isVehicleModel(m) then
					if savedGlobalCarCollide[part] == nil then savedGlobalCarCollide[part] = part.CanCollide end
					part.CanCollide = false
				end
			end)
		elseif not enable and globalCarNoclipActive then
			globalCarNoclipActive = false
			if globalCarConn then globalCarConn:Disconnect(); globalCarConn = nil end
			for part, oldVal in pairs(savedGlobalCarCollide) do
				if part and part.Parent then part.CanCollide = (oldVal == true) end
			end
			table.clear(savedGlobalCarCollide)
		end
	end

	local function findNearestRamTarget(fromPos: Vector3): BasePart?
		local best: BasePart? = nil; local bestDist = 450
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr == player or isFriendTarget(plr) then continue end
			local char = plr.Character; local hum = char and char:FindFirstChildOfClass("Humanoid"); local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp and hum and hum.Health > 0 then
				local d = (hrp.Position - fromPos).Magnitude
				if d < bestDist then bestDist = d; best = hrp end
			end
		end
		return best
	end

	-- ==================== WORLD (4/0/) STATE & HELPERS ====================
	local worldBackup = { clockTime = Lighting.ClockTime, fogEnd = Lighting.FogEnd, fogStart = Lighting.FogStart, globalShadows = Lighting.GlobalShadows, brightness = Lighting.Brightness }
	local weatherApplied = false; local lowGfxApplied = false
	local savedMaterialVariant: { [BasePart]: Enum.Material } = {}
	local savedCharCollide: { [BasePart]: boolean } = {}
	local noCollideActive = false
	local freecamActive = false; local freecamCFrame = CFrame.new(); local freecamYaw = 0; local freecamPitch = 0; local savedWalkSpeed = 16

	local function setFreecam(enable: boolean)
		if enable == freecamActive then return end
		freecamActive = enable
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if enable then
			if camera then freecamCFrame = camera.CFrame; local _, y, p = freecamCFrame:ToEulerAnglesYXZ(); freecamYaw = y; freecamPitch = p; camera.CameraType = Enum.CameraType.Scriptable end
			if hum then savedWalkSpeed = hum.WalkSpeed; hum.WalkSpeed = 0 end
		else
			if camera then camera.CameraType = Enum.CameraType.Custom end
			if hum then hum.WalkSpeed = savedWalkSpeed end
		end
	end

	local function setCharacterNoCollision(enable: boolean)
		local char = player.Character
		if not char then return end
		if enable then
			noCollideActive = true
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then
					if savedCharCollide[d] == nil then savedCharCollide[d] = d.CanCollide end
					d.CanCollide = false
				end
			end
		elseif noCollideActive then
			noCollideActive = false
			for part, oldVal in pairs(savedCharCollide) do if part and part.Parent then part.CanCollide = (oldVal == true) end end
			table.clear(savedCharCollide)
		end
	end

	local function applyWeather(enable: boolean)
		if enable and not weatherApplied then
			weatherApplied = true
			local col = getColor3("4/0/CHANGE WEATHER", Color3.fromRGB(145, 175, 225))
			Lighting.Ambient = col; Lighting.OutdoorAmbient = col:Lerp(Color3.new(1, 1, 1), 0.35); Lighting.Brightness = 2.4; Lighting.GlobalShadows = false
		elseif not enable and weatherApplied then
			weatherApplied = false; Lighting.GlobalShadows = worldBackup.globalShadows; Lighting.Brightness = worldBackup.brightness
		end
	end

	local function applyLowGraphics(enable: boolean)
		if enable and not lowGfxApplied then
			lowGfxApplied = true; Lighting.GlobalShadows = false
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("BasePart") and d.Material ~= Enum.Material.SmoothPlastic then savedMaterialVariant[d] = d.Material; d.Material = Enum.Material.SmoothPlastic
				elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then (d :: any).Enabled = false end
			end
		elseif not enable and lowGfxApplied then
			lowGfxApplied = false; Lighting.GlobalShadows = worldBackup.globalShadows
			for part, mat in pairs(savedMaterialVariant) do if part and part.Parent then part.Material = mat end end
			table.clear(savedMaterialVariant)
		end
	end

	local frozenClockTime: number? = nil; local lastFakeLag = 0; local lastAutoLoot = 0; local lastFriendGuard = 0

	local function teleportToWaypoint()
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not hrp then return end
		local coords = State.Library["6/5/"]
		if type(coords) == "table" then
			for _, raw in pairs(coords) do
				if type(raw) == "string" then
					local x, y, z = raw:match("(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)")
					local nx, ny, nz = tonumber(x), tonumber(y), tonumber(z)
					if nx and ny and nz then hrp.CFrame = CFrame.new(nx, ny + 3, nz); return end
				end
			end
		end
		local wp = workspace:FindFirstChild("Waypoint") or workspace:FindFirstChild("Waypoints")
		if wp and wp:IsA("BasePart") then hrp.CFrame = wp.CFrame + Vector3.new(0, 3, 0) end
	end

	local idledConn = player.Idled:Connect(function()
		if isOn("4/0/ANTI AFK") and camera then camera.CFrame = camera.CFrame * CFrame.Angles(0, 0.001, 0) end
	end)

	local drw: any = (Drawing :: any)
	local circleVector: any = nil; local circleSilent: any = nil
	pcall(function()
		if drw then
			circleVector = drw.new("Circle"); circleVector.Visible = false; circleVector.Thickness = 2; circleVector.Color = Color3.fromRGB(64, 132, 255); circleVector.Filled = false; circleVector.NumSides = 64
			circleSilent = drw.new("Circle"); circleSilent.Visible = false; circleSilent.Thickness = 2; circleSilent.Color = Color3.fromRGB(255, 70, 95); circleSilent.Filled = false; circleSilent.NumSides = 64
		end
	end)

	local warpPart: Part? = nil
	local function setWarpEnabled(enable: boolean)
		if enable and not warpPart then
			local p = Instance.new("Part"); p.Size = Vector3.new(2.5, 1.5, 3.5); p.CanCollide = false; p.Anchored = true; p.Transparency = 0.7; p.Color = Color3.fromRGB(64, 132, 255); p.Material = Enum.Material.Neon; p.Parent = workspace
			warpPart = p
		elseif warpPart then warpPart.Transparency = if enable then 0.7 else 1 end
	end

	local mouseConn = mouse.Button1Down:Connect(function()
		if isOn("4/0/CLICK WARP") and warpPart and warpPart.Transparency < 1 then
			local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp then hrp.CFrame = CFrame.new(warpPart.Position + Vector3.new(0, 2, 0)) end
		end
	end)

	local lookConn = UserInputService.InputChanged:Connect(function(i: InputObject)
		if freecamActive and i.UserInputType == Enum.UserInputType.MouseMovement then
			freecamYaw -= i.Delta.X * 0.004; freecamPitch = math.clamp(freecamPitch - i.Delta.Y * 0.004, -1.45, 1.45)
		end
	end)

	local flyActive = false; local flyBodyVel: BodyVelocity? = nil
	local function stopFly()
		flyActive = false
		if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = false end
	end
	local function startFly()
		if flyActive then return end
		local char = player.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?; local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		flyActive = true; hum.PlatformStand = true
		local bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Velocity = Vector3.zero; bv.Parent = hrp
		flyBodyVel = bv
	end

	local silentTargetPart: BasePart? = nil
	pcall(function()
		local hookFn = (hookmetamethod :: any); local getNamecall = (getnamecallmethod :: any); local checkCallerFn = (checkcaller :: any)
		if not hookFn or not getNamecall then return end
		local oldNamecall: any
		oldNamecall = hookFn(game, "__namecall", function(self: any, ...: any)
			local method = getNamecall()
			if isOn("0/1/master") and silentTargetPart and silentTargetPart.Parent and not (checkCallerFn and checkCallerFn()) then
				local chance = getAmt("0/1/CHANCE", 100)
				if math.random(1, 100) <= chance then
					if self == workspace and method == "Raycast" then
						local args = { ... }
						if typeof(args[1]) == "Vector3" then args[2] = (silentTargetPart.Position - args[1]).Unit * 1000; return oldNamecall(self, table.unpack(args)) end
					elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
						local args = { ... }
						if typeof(args[1]) == "Ray" then local o = args[1].Origin; args[1] = Ray.new(o, (silentTargetPart.Position - o).Unit * 1000); return oldNamecall(self, table.unpack(args)) end
					end
				end
			end
			return oldNamecall(self, ...)
		end)
	end)

	local lastTrigger = 0; local lastRegen = 0
	RunService:BindToRenderStep("OrbitIntegratedAimStep", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

		local fcOn = isOn("4/0/FREE CAMERA")
		setFreecam(fcOn)
		if fcOn then
			local move = Vector3.zero; local rot = CFrame.Angles(0, freecamYaw, 0) * CFrame.Angles(freecamPitch, 0, 0)
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rot.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rot.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rot.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rot.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
			freecamCFrame = CFrame.new(freecamCFrame.Position + move * math.max(15, getAmt("4/0/FREE CAMERA", 65)) * dt) * rot
			cam.CFrame = freecamCFrame
		end

		setCharacterNoCollision(isOn("4/0/NO COLLISION") or isOn("4/0/NO CLIP"))
		applyWeather(isOn("4/0/CHANGE WEATHER")); applyLowGraphics(isOn("4/0/LOW GRAPHICS"))

		if isOn("4/0/NO FOG") then
			Lighting.FogEnd = 1e6; Lighting.FogStart = 1e6
			for _, d in ipairs(Lighting:GetChildren()) do if d:IsA("Atmosphere") then (d :: any).Density = 0 end end
		end
		if isOn("4/0/CHANGE TIME") then
			local val = State.Values["4/0/CHANGE TIME"]
			Lighting.ClockTime = if val and val.amount > 0 then (val.amount % 24) else 14
		end
		if isOn("4/0/FREEZE TIME") then
			if frozenClockTime == nil then frozenClockTime = Lighting.ClockTime end
			Lighting.ClockTime = frozenClockTime
		else frozenClockTime = nil end
		if isOn("4/0/DISABLE IDLE CAMERA") then pcall(function() player.CameraMode = Enum.CameraMode.Classic end) end
		if isOn("4/0/TELEPORT TO WAYPOINT") then State.Values["4/0/TELEPORT TO WAYPOINT"].on = false; teleportToWaypoint() end
		if isOn("4/0/FAKE LAGS") and os.clock() - lastFakeLag >= 0.65 then
			lastFakeLag = os.clock()
			local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp then hrp.Anchored = true; task.delay(0.12, function() if hrp and hrp.Parent then hrp.Anchored = false end end) end
		end
		if isOn("4/0/NO FRIEND DAMAGE") and os.clock() - lastFriendGuard >= 0.4 then
			lastFriendGuard = os.clock()
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and isFriendTarget(plr) and plr.Character then plr.Character:SetAttribute("Friendly", true) end
			end
		end
		if isOn("4/0/AUTO LOOT") and os.clock() - lastAutoLoot >= 0.5 then
			lastAutoLoot = os.clock()
			local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp then
				for _, d in ipairs(workspace:GetDescendants()) do
					if d:IsA("ProximityPrompt") and d.Enabled then
						local parentPart = d.Parent
						if parentPart and parentPart:IsA("BasePart") and (parentPart.Position - hrp.Position).Magnitude <= d.MaxActivationDistance + 8 then
							pcall(function() (fireproximityprompt :: any)(d) end)
						end
					end
				end
			end
		end

		local cwOn = isOn("4/0/CLICK WARP"); setWarpEnabled(cwOn)
		if cwOn and warpPart then
			local r = mouse.UnitRay; local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
			local fList: { Instance } = { warpPart }
			if player.Character then table.insert(fList, player.Character) end
			params.FilterDescendantsInstances = fList
			local hit = workspace:Raycast(r.Origin, r.Direction * 1000, params)
			if hit then warpPart.Position = hit.Position + Vector3.new(0, warpPart.Size.Y * 0.5, 0); warpPart.Transparency = 0.7 else warpPart.Transparency = 1 end
		end

		if isOn("2/0/SUICIDE") then State.Values["2/0/SUICIDE"].on = false; local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.Health = 0 end end
		local char = player.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			if isOn("2/0/NO RAGDOLL") then hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false); hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end
			if isOn("2/0/NO FALL") and hum:GetState() == Enum.HumanoidStateType.Freefall then
				local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp and hrp.AssemblyLinearVelocity.Y < -60 then hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -15, hrp.AssemblyLinearVelocity.Z) end
			end
			if isOn("2/0/REGENERATE HEALTH") and os.clock() - lastRegen >= 0.5 and hum.Health > 0 and hum.Health < hum.MaxHealth then
				lastRegen = os.clock(); hum.Health = math.min(hum.MaxHealth, hum.Health + 2)
			end
		end

		if isOn("4/0/NO CLIP") then
			if not flyActive then startFly() end
			if flyBodyVel then
				local move = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
				flyBodyVel.Velocity = if move.Magnitude > 0 then move.Unit * 150 else Vector3.zero
			end
		elseif flyActive then stopFly() end

		local vecOn = isOn("0/0/master"); local vecRadius = getAmt("0/0/RADIUS", 150)
		local silOn = isOn("0/1/master"); local silRadius = getAmt("0/1/RADIUS", 200)
		if circleVector then circleVector.Position = center; circleVector.Visible = vecOn and isOn("0/0/DRAW RADIUS"); circleVector.Radius = vecRadius end
		if circleSilent then circleSilent.Position = center; circleSilent.Visible = silOn and isOn("0/1/DRAW RADIUS"); circleSilent.Radius = silRadius end
		if silOn then local _, sPart = findBestTarget("0/1/", getAmt("0/1/BONES SETTINGS", 0), silRadius, getAmt("0/1/DISTANCE", 500)); silentTargetPart = sPart else silentTargetPart = nil end
		if vecOn and not State.Binding and not freecamActive then
			local smoothX = getAmt("0/0/SMOOTH X-AXIS", 35)
			local _, vPart = findBestTarget("0/0/", getAmt("0/0/BONES SETTINGS", 0), vecRadius, getAmt("0/0/DISTANCE", 500))
			if vPart then
				local cur = cam.CFrame; local goal = CFrame.lookAt(cur.Position, vPart.Position); local alpha = math.clamp(smoothX / 100, 0.05, 1)
				cam.CFrame = if alpha >= 0.99 then goal else cur:Lerp(goal, alpha)
			end
		end
		if isOn("0/2/master") and not State.Binding and VirtualInput then
			local delaySec = getAmt("0/2/DELAY", 80) / 1000
			if os.clock() - lastTrigger >= delaySec then
				local ray = cam:ViewportPointToRay(center.X, center.Y); local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
				local fList: { Instance } = { cam }; if player.Character then table.insert(fList, player.Character) end; params.FilterDescendantsInstances = fList
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
				local model = hit and hit.Instance and hit.Instance:FindFirstAncestorOfClass("Model")
				local plr = model and Players:GetPlayerFromCharacter(model); local humHit = model and model:FindFirstChildOfClass("Humanoid")
				if model and humHit and not shouldIgnoreTarget("0/2/", plr, model, humHit) then
					lastTrigger = os.clock(); VirtualInput:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 0)
					task.delay(0.02, function() pcall(function() VirtualInput:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 0) end) end)
				end
			end
		end
	end)

	-- ==================== FULL VISUALS (ALL TABS 1/0..1/7) ====================
	type VisualEntry = { highlight: Highlight?, text: any, tracer: any, box2d: any, hpBg: any, hpFg: any, armBg: any, armFg: any, bones: { any }, box3d: { any } }
	local playerEspData: { [Player]: VisualEntry } = {}; local npcEspData: { [Model]: VisualEntry } = {}; local vehEspData: { [Instance]: VisualEntry } = {}; local objEspData: { [Instance]: VisualEntry } = {}
	local BONE_PAIRS = { { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" }, { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" } }
	local BOX3D_EDGES = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }

	local function removeDrawing(obj: any) if obj then pcall(function() obj:Remove() end) end end
	local function destroyVisualEntry(d: VisualEntry)
		if d.highlight then d.highlight:Destroy(); d.highlight = nil end
		for _, k in ipairs({ "text", "tracer", "box2d", "hpBg", "hpFg", "armBg", "armFg" }) do removeDrawing((d :: any)[k]); (d :: any)[k] = nil end
		for _, ln in ipairs(d.bones) do removeDrawing(ln) end; table.clear(d.bones)
		for _, ln in ipairs(d.box3d) do removeDrawing(ln) end; table.clear(d.box3d)
	end
	local function clearVisualMap(map: { [any]: VisualEntry }) for k, d in pairs(map) do destroyVisualEntry(d); map[k] = nil end end
	local function getHealthColor(health: number, maxHealth: number): Color3 return Color3.fromHSV(math.clamp(health / math.max(maxHealth, 1), 0, 1) * 0.33, 1, 1) end
	local function newVisualEntry(): VisualEntry return { highlight = nil, text = nil, tracer = nil, box2d = nil, hpBg = nil, hpFg = nil, armBg = nil, armFg = nil, bones = {}, box3d = {} } end

	local function renderBoxAndBars(cam: Camera, d: VisualEntry, model: Model, color: Color3, hp: number?, maxHp: number?, armor: number?, maxArmor: number?, opts: { box2d: boolean, box3d: boolean, glow: boolean, tracer: boolean, skeleton: boolean, hpBar: boolean, armorBar: boolean, text: string?, origin: Vector2 })
		if opts.glow then
			local hl: Highlight? = d.highlight
			if not hl or hl.Parent ~= model then
				if hl then hl:Destroy() end
				local newHl = Instance.new("Highlight")
				newHl.FillTransparency = 0.72
				newHl.OutlineTransparency = 0.15
				newHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				newHl.FillColor = color
				newHl.OutlineColor = color
				newHl.Parent = model
				d.highlight = newHl
			else
				hl.FillColor = color
				hl.OutlineColor = color
			end
		elseif d.highlight then
			d.highlight:Destroy()
			d.highlight = nil
		end

		local cf, size = model:GetBoundingBox(); local centerPos = cf.Position; local half = size * 0.5
		local corners = { centerPos + Vector3.new(-half.X, -half.Y, -half.Z), centerPos + Vector3.new(half.X, -half.Y, -half.Z), centerPos + Vector3.new(half.X, -half.Y, half.Z), centerPos + Vector3.new(-half.X, -half.Y, half.Z), centerPos + Vector3.new(-half.X, half.Y, -half.Z), centerPos + Vector3.new(half.X, half.Y, -half.Z), centerPos + Vector3.new(half.X, half.Y, half.Z), centerPos + Vector3.new(-half.X, half.Y, half.Z) }
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge; local projected: { Vector2? } = {}; local anyOnScreen = false
		for i, cPos in ipairs(corners) do
			local sp, vis = cam:WorldToViewportPoint(cPos)
			if vis and sp.Z > 0 then anyOnScreen = true; projected[i] = Vector2.new(sp.X, sp.Y); minX = math.min(minX, sp.X); maxX = math.max(maxX, sp.X); minY = math.min(minY, sp.Y); maxY = math.max(maxY, sp.Y) end
		end
		if not drw or not anyOnScreen then
			for _, k in ipairs({ "box2d", "tracer", "hpBg", "hpFg", "armBg", "armFg", "text" }) do removeDrawing((d :: any)[k]); (d :: any)[k] = nil end
			for _, ln in ipairs(d.bones) do if ln then ln.Visible = false end end; for _, ln in ipairs(d.box3d) do if ln then ln.Visible = false end end; return
		end
		if opts.box2d then if not d.box2d then d.box2d = drw.new("Square"); d.box2d.Filled = false; d.box2d.Thickness = 1.5 end; d.box2d.Position = Vector2.new(minX, minY); d.box2d.Size = Vector2.new(math.max(2, maxX - minX), math.max(2, maxY - minY)); d.box2d.Color = color; d.box2d.Visible = true elseif d.box2d then d.box2d.Visible = false end
		if opts.box3d then
			if #d.box3d == 0 then for _ = 1, #BOX3D_EDGES do local ln = drw.new("Line"); ln.Thickness = 1.4; table.insert(d.box3d, ln) end end
			for i, edge in ipairs(BOX3D_EDGES) do local ln = d.box3d[i]; local pA, pB = projected[edge[1]], projected[edge[2]]; if ln and pA and pB then ln.From = pA; ln.To = pB; ln.Color = color; ln.Visible = true elseif ln then ln.Visible = false end end
		elseif #d.box3d > 0 then for _, ln in ipairs(d.box3d) do if ln then ln.Visible = false end end end
		if opts.tracer then if not d.tracer then d.tracer = drw.new("Line"); d.tracer.Thickness = 1.5 end; d.tracer.From = opts.origin; d.tracer.To = Vector2.new((minX + maxX) * 0.5, maxY); d.tracer.Color = color; d.tracer.Visible = true elseif d.tracer then d.tracer.Visible = false end
		if opts.hpBar and hp and maxHp and maxHp > 0 then
			local ratio = math.clamp(hp / maxHp, 0, 1); local h = math.max(4, maxY - minY); local x = minX - 6
			if not d.hpBg then d.hpBg = drw.new("Line"); d.hpBg.Thickness = 4; d.hpBg.Color = Color3.fromRGB(15, 15, 18) end
			if not d.hpFg then d.hpFg = drw.new("Line"); d.hpFg.Thickness = 2.5 end
			d.hpBg.From = Vector2.new(x, maxY); d.hpBg.To = Vector2.new(x, minY); d.hpBg.Visible = true; d.hpFg.From = Vector2.new(x, maxY); d.hpFg.To = Vector2.new(x, maxY - h * ratio); d.hpFg.Color = getHealthColor(hp, maxHp); d.hpFg.Visible = true
		else if d.hpBg then d.hpBg.Visible = false end; if d.hpFg then d.hpFg.Visible = false end end
		if opts.armorBar and armor and maxArmor and maxArmor > 0 and armor > 0 then
			local ratio = math.clamp(armor / maxArmor, 0, 1); local h = math.max(4, maxY - minY); local x = minX - 12
			if not d.armBg then d.armBg = drw.new("Line"); d.armBg.Thickness = 4; d.armBg.Color = Color3.fromRGB(15, 15, 18) end
			if not d.armFg then d.armFg = drw.new("Line"); d.armFg.Thickness = 2.5; d.armFg.Color = Color3.fromRGB(70, 155, 255) end
			d.armBg.From = Vector2.new(x, maxY); d.armBg.To = Vector2.new(x, minY); d.armBg.Visible = true; d.armFg.From = Vector2.new(x, maxY); d.armFg.To = Vector2.new(x, maxY - h * ratio); d.armFg.Visible = true
		else if d.armBg then d.armBg.Visible = false end; if d.armFg then d.armFg.Visible = false end end
		if opts.skeleton then
			if #d.bones == 0 then for _ = 1, #BONE_PAIRS do local ln = drw.new("Line"); ln.Thickness = 1.35; table.insert(d.bones, ln) end end
			for i, pair in ipairs(BONE_PAIRS) do
				local ln = d.bones[i]; local p0 = model:FindFirstChild(pair[1]) :: BasePart?; local p1 = model:FindFirstChild(pair[2]) :: BasePart?
				if ln and p0 and p1 then local s0, o0 = cam:WorldToViewportPoint(p0.Position); local s1, o1 = cam:WorldToViewportPoint(p1.Position); if o0 and o1 and s0.Z > 0 and s1.Z > 0 then ln.From = Vector2.new(s0.X, s0.Y); ln.To = Vector2.new(s1.X, s1.Y); ln.Color = color; ln.Visible = true else ln.Visible = false end elseif ln then ln.Visible = false end
			end
		elseif #d.bones > 0 then for _, ln in ipairs(d.bones) do if ln then ln.Visible = false end end end
		if opts.text and opts.text ~= "" then if not d.text then d.text = drw.new("Text"); d.text.Center = true; d.text.Outline = true; d.text.Size = 13; d.text.Font = 2 end; d.text.Text = opts.text; d.text.Position = Vector2.new((minX + maxX) * 0.5, minY - 16); d.text.Color = color; d.text.Visible = true elseif d.text then d.text.Visible = false end
	end

	local CrosshairGui = New("Frame", { Name = "OrbitCrosshair", Size = UDim2.new(0, 18, 0, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 30, Parent = ScreenGui }) :: Frame
	local crossH = New("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1), BackgroundColor3 = Theme.BlueGlow, BorderSizePixel = 0, Parent = CrosshairGui }) :: Frame
	local crossV = New("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0), BackgroundColor3 = Theme.BlueGlow, BorderSizePixel = 0, Parent = CrosshairGui }) :: Frame
	local MiscOverlay = New("Frame", { Name = "OrbitMiscOverlay", Size = UDim2.new(0, 250, 0, 148), Position = UDim2.new(0, 18, 0.5, -74), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.25, Visible = false, ZIndex = 28, Parent = ScreenGui }) :: Frame
	Corner(MiscOverlay, 8); Stroke(MiscOverlay, Theme.Stroke, 1, 0.35)
	local MiscText = New("TextLabel", { Size = UDim2.new(1, -16, 1, -12), Position = UDim2.new(0, 8, 0, 6), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = MiscOverlay }) :: TextLabel
	local RadarBox = New("Frame", { Name = "OrbitRadar", Size = UDim2.new(0, 176, 0, 176), Position = UDim2.new(1, -194, 1, -194), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.25, Visible = false, ZIndex = 28, Parent = ScreenGui }) :: Frame
	Corner(RadarBox, 88); Stroke(RadarBox, Theme.BlueGlow, 1.2, 0.35)
	New("Frame", { Size = UDim2.new(0, 6, 0, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = RadarBox })
	local radarDots: { Frame } = {}
	local function getRadarDot(i: number): Frame
		local dot = radarDots[i]
		if not dot then
			local created = New("Frame", { Size = UDim2.new(0, 6, 0, 6), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Parent = RadarBox }) :: Frame
			Corner(created, 3)
			radarDots[i] = created
			dot = created
		end
		return dot
	end

	local function collectEnabledNames(): { string }
		local out: { string } = {}; for id, v in pairs(State.Values) do if v.on and not string.match(id, "/master$") then table.insert(out, tr(string.match(id, "([^/]+)$") or id)) end end; table.sort(out); return out
	end

	local espConn = RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera; if not cam then return end
		local origin = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)
		local myChar = player.Character; local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?

		local showCross = isOn("1/7/CROSSHAIR"); CrosshairGui.Visible = showCross
		local crossCol = getColor3("1/7/CROSSHAIR", Theme.BlueGlow); crossH.BackgroundColor3 = crossCol; crossV.BackgroundColor3 = crossCol

		local showPlayersAround = isOn("1/7/PLAYERS AROUND"); local showAdminsAround = isOn("1/7/ADMINS AROUND"); local showAdminMon = isOn("1/7/ADMIN MONITOR"); local showEnabledFn = isOn("1/7/ENABLED FUNCTIONS")
		local adminsList: { string } = {}; local nearPlayers = 0
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr == player then continue end
			if isAdminPlayer(plr) then table.insert(adminsList, plr.Name) end
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if myHrp and hrp and (hrp.Position - myHrp.Position).Magnitude <= 120 then nearPlayers += 1 end
		end
		if showPlayersAround or showAdminsAround or showAdminMon or showEnabledFn then
			local lines: { string } = {}
			if showPlayersAround then table.insert(lines, "Игроков рядом: " .. tostring(nearPlayers)) end
			if showAdminsAround then table.insert(lines, "Админов рядом: " .. tostring(#adminsList)) end
			if showAdminMon then table.insert(lines, "Админы: " .. (if #adminsList > 0 then table.concat(adminsList, ", ") else "нет")) end
			if showEnabledFn then table.insert(lines, "Активно: " .. tostring(#collectEnabledNames())) end
			MiscOverlay.BackgroundTransparency = math.clamp(getAmt("1/7/BACKGROUND ALPHA", 35) / 100, 0, 0.9); MiscText.Text = table.concat(lines, "\n"); MiscOverlay.Visible = true
		else MiscOverlay.Visible = false end

		local radarOn = isOn("1/6/BACKGROUND") or isOn("1/6/DISPLAY HEADING"); RadarBox.Visible = radarOn
		if radarOn and myHrp then
			local zoom = math.max(25, getAmt("1/6/ZOOM", 120)); RadarBox.BackgroundTransparency = math.clamp(getAmt("1/6/BACKGROUND ALPHA", 35) / 100, 0, 0.9)
			local dotIdx = 0; local yaw = select(2, cam.CFrame:ToEulerAnglesYXZ()); local cosY, sinY = math.cos(yaw), math.sin(yaw)
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr == player then continue end
				local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?; if not hrp then continue end
				local delta = hrp.Position - myHrp.Position; local rx = (delta.X * cosY - delta.Z * sinY) / zoom; local rz = (delta.X * sinY + delta.Z * cosY) / zoom
				if math.sqrt(rx * rx + rz * rz) <= 1 then dotIdx += 1; local dot = getRadarDot(dotIdx); dot.Position = UDim2.new(0.5 + rx * 0.44, 0, 0.5 + rz * 0.44, 0); dot.BackgroundColor3 = if isAdminPlayer(plr) then Theme.Amber elseif isFriendTarget(plr) then Color3.fromRGB(70, 220, 120) else Color3.fromRGB(255, 80, 95); dot.Visible = true end
			end
			for i = dotIdx + 1, #radarDots do radarDots[i].Visible = false end
		else for _, dot in ipairs(radarDots) do dot.Visible = false end end

		local pMaster, fMaster, aMaster = isOn("1/0/master"), isOn("1/1/master"), isOn("1/2/master")
		for plr, d in pairs(playerEspData) do if not plr.Parent then destroyVisualEntry(d); playerEspData[plr] = nil end end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr == player then continue end
			local char = plr.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?; local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not char or not hrp or not hum then continue end
			local isAdm = isAdminPlayer(plr); local isFr = isFriendTarget(plr)
			local sec = if isAdm and aMaster then "1/2/" elseif isFr and fMaster then "1/1/" else "1/0/"
			local active = (sec == "1/2/" and aMaster) or (sec == "1/1/" and fMaster) or (sec == "1/0/" and pMaster)
			local d = playerEspData[plr]; if not d then d = newVisualEntry(); playerEspData[plr] = d end
			if not active or (isOn(sec .. "IGNORE DEAD") and isPlayerDead(char, hum)) then destroyVisualEntry(d); continue end
			local dist = if myHrp then (hrp.Position - myHrp.Position).Magnitude else 0
			if dist > 450 then destroyVisualEntry(d); continue end
			local color = if isAdm then getColor3("1/2/GLOW AND CHAMS", Theme.Amber) elseif isFr then getColor3("1/1/GLOW AND CHAMS", Color3.fromRGB(70, 220, 120)) else getColor3("1/0/GLOW AND CHAMS", getHealthColor(hum.Health, hum.MaxHealth))
			local info: { string } = {}
			if isOn(sec .. "NAMES") then table.insert(info, (if isAdm then "[ADM] " else "") .. plr.Name) end
			if isOn(sec .. "ID") then table.insert(info, "ID:" .. tostring(plr.UserId)) end
			if isOn(sec .. "FRACTIONS") and plr.Team then table.insert(info, plr.Team.Name) end
			if isOn(sec .. "WEAPON NAMES") then local tool = char:FindFirstChildOfClass("Tool"); if tool then table.insert(info, tool.Name) end end
			if isOn(sec .. "DISTANCE") then table.insert(info, string.format("%.0fm", dist)) end
			if isOn(sec .. "IN GREEN ZONE") and char:GetAttribute("GreenZone") == true then table.insert(info, "GZ") end
			local armVal, armMax = getArmorValue(plr, char)
			renderBoxAndBars(cam, d, char, color, hum.Health, hum.MaxHealth, armVal, armMax, { box2d = isOn(sec .. "2D BOX"), box3d = isOn(sec .. "3D BOX"), glow = isOn(sec .. "GLOW AND CHAMS"), tracer = isOn(sec .. "LINES"), skeleton = isOn(sec .. "SKELETON"), hpBar = isOn(sec .. "HEALTH BAR"), armorBar = isOn(sec .. "ARMOR BAR"), text = table.concat(info, " | "), origin = origin })
		end

		if isOn("1/3/master") then
			for _, m in ipairs(getCachedNpcs()) do
				if not m.Parent then local old = npcEspData[m]; if old then destroyVisualEntry(old); npcEspData[m] = nil end; continue end
				local hum = m:FindFirstChildOfClass("Humanoid"); local hrp = m:FindFirstChild("HumanoidRootPart") :: BasePart?; if not hum or not hrp then continue end
				local dist = if myHrp then (hrp.Position - myHrp.Position).Magnitude else 0; if dist > 400 then continue end
				local d = npcEspData[m]; if not d then d = newVisualEntry(); npcEspData[m] = d end
				local parts: { string } = {}; if isOn("1/3/NAMES") then table.insert(parts, "[BOT] " .. m.Name) end; if isOn("1/3/DISTANCE") then table.insert(parts, string.format("%.0fm", dist)) end
				renderBoxAndBars(cam, d, m, getColor3("1/3/GLOW AND CHAMS", Color3.fromRGB(255, 115, 70)), hum.Health, hum.MaxHealth, nil, nil, { box2d = isOn("1/3/2D BOX"), box3d = isOn("1/3/3D BOX"), glow = isOn("1/3/GLOW AND CHAMS"), tracer = isOn("1/3/LINES"), skeleton = isOn("1/3/SKELETON"), hpBar = isOn("1/3/HEALTH BAR"), armorBar = false, text = table.concat(parts, " | "), origin = origin })
			end
		else clearVisualMap(npcEspData) end

		if isOn("1/4/master") then
			for _, seat in ipairs(workspace:GetDescendants()) do
				if seat:IsA("VehicleSeat") then
					local vSeat = seat :: VehicleSeat
					local model = vSeat:FindFirstAncestorOfClass("Model"); if not model or not myHrp then continue end
					local dist = (vSeat.Position - myHrp.Position).Magnitude; if dist > 500 then continue end
					local d = vehEspData[model]; if not d then d = newVisualEntry(); vehEspData[model] = d end
					local parts: { string } = {}; if isOn("1/4/NAMES") then table.insert(parts, model.Name) end; if isOn("1/4/STATUS") then table.insert(parts, if vSeat.Occupant then "BUSY" else "FREE") end; if isOn("1/4/DISTANCE") then table.insert(parts, string.format("%.0fm", dist)) end
					renderBoxAndBars(cam, d, model, getColor3("1/4/GLOW AND CHAMS", Color3.fromRGB(64, 196, 255)), nil, nil, nil, nil, { box2d = isOn("1/4/2D BOX"), box3d = isOn("1/4/3D BOX"), glow = isOn("1/4/GLOW AND CHAMS"), tracer = isOn("1/4/LINES"), skeleton = false, hpBar = false, armorBar = false, text = table.concat(parts, " | "), origin = origin })
				end
			end
		else clearVisualMap(vehEspData) end

		if isOn("1/5/master") then
			local filteredNames = State.Library["6/2/"]; local onlyFiltered = isOn("1/5/ONLY FILTERED")
			for _, inst in ipairs(workspace:GetChildren()) do
				if inst:IsA("Model") and Players:GetPlayerFromCharacter(inst) == nil and not inst:FindFirstChildOfClass("Humanoid") then
					if onlyFiltered and (not filteredNames or not filteredNames[inst.Name]) then continue end
					local dist = if myHrp then (inst:GetPivot().Position - myHrp.Position).Magnitude else 0; if dist > 350 then continue end
					local d = objEspData[inst]; if not d then d = newVisualEntry(); objEspData[inst] = d end
					local parts: { string } = {}; if isOn("1/5/NAMES") then table.insert(parts, inst.Name) end; if isOn("1/5/DISTANCE") then table.insert(parts, string.format("%.0fm", dist)) end
					renderBoxAndBars(cam, d, inst, getColor3("1/5/GLOW AND CHAMS", Color3.fromRGB(185, 130, 255)), nil, nil, nil, nil, { box2d = false, box3d = false, glow = isOn("1/5/GLOW AND CHAMS"), tracer = false, skeleton = false, hpBar = false, armorBar = false, text = table.concat(parts, " | "), origin = origin })
				end
			end
		else clearVisualMap(objEspData) end
	end)

	-- ==================== VEHICLE (3/0/) LOOP ====================
	local vehConn = RunService.Heartbeat:Connect(function()
		setGlobalCarNoclip(isOn("3/0/CRASH"))
		local root, vehicle = getVehicleRoot()
		if not root then
			stopVehFly()
			setOwnCarNoclip(nil, false)
			return
		end

		setOwnCarNoclip(vehicle, isOn("3/0/NO DIRT"))

		if isOn("3/0/ENABLE ENGINE") and vehicle then
			local vSeat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if vSeat then vSeat:SetAttribute("EngineRunning", true) end
		end

		if isOn("3/0/GODMODE") and vehicle then
			for _, d in ipairs(vehicle:GetDescendants()) do
				if d:IsA("BasePart") then (d :: BasePart).AssemblyAngularVelocity = Vector3.zero end
			end
		end

		if isOn("3/0/SLAPPER") then
			stopVehFly()
			local target = findNearestRamTarget(root.Position)
			if target then
				local pred = target.Position + (target.AssemblyLinearVelocity * 0.12)
				local dir = pred - root.Position
				local speed = math.max(180, getAmt("3/0/SLAPPER", 260))
				root.AssemblyAngularVelocity = Vector3.zero
				root.AssemblyLinearVelocity = if dir.Magnitude > 0.05 then dir.Unit * speed else Vector3.zero
			end
			return
		end

		if isOn("3/0/FLY") and camera then
			ensureVehFly(root)
			local look = camera.CFrame.LookVector
			local forward = Vector3.new(look.X, 0, look.Z)
			forward = if forward.Magnitude > 0.001 then forward.Unit else Vector3.new(0, 0, -1)
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += forward end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= forward end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
			local speed = math.max(60, getAmt("3/0/FLY", 120))
			if vehFlyBV then vehFlyBV.Velocity = if move.Magnitude > 0 then move.Unit * speed else Vector3.zero end
			if vehFlyBG then vehFlyBG.CFrame = CFrame.new(root.Position) end
			root.AssemblyAngularVelocity = Vector3.zero
		else
			stopVehFly()
		end

		if isOn("3/0/SPEEDHACK") then
			local vel = root.AssemblyLinearVelocity
			if UserInputService:IsKeyDown(Enum.KeyCode.W) and Vector3.new(vel.X, 0, vel.Z).Magnitude > 0.5 and Vector3.new(vel.X, 0, vel.Z).Magnitude < 220 then
				root.AssemblyLinearVelocity = vel * Vector3.new(1.05, 1, 1.05)
			end
		end

		if isOn("3/0/INSTANT SPEED") and camera then
			local dir = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
			if dir.Magnitude > 0.01 and UserInputService:IsKeyDown(Enum.KeyCode.W) then
				root.AssemblyLinearVelocity = dir.Unit * math.max(110, getAmt("3/0/INSTANT SPEED", 160))
			end
		end

		if isOn("3/0/CARSHOT") and camera then
			State.Values["3/0/CARSHOT"].on = false
			root.AssemblyLinearVelocity = camera.CFrame.LookVector.Unit * 240
		end

		if isOn("3/0/STOP") then
			State.Values["3/0/STOP"].on = false
			root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
		end

		if isOn("3/0/FLIP") and vehicle then
			State.Values["3/0/FLIP"].on = false
			local pos = vehicle:GetPivot().Position + Vector3.new(0, 3, 0)
			vehicle:PivotTo(CFrame.new(pos))
			root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
		end

		if isOn("3/0/REPAIR") and vehicle then
			State.Values["3/0/REPAIR"].on = false
			vehicle:SetAttribute("Health", 1000)
			local vSeat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if vSeat then vSeat:SetAttribute("Health", 1000) end
		end

		if isOn("3/0/UPGRADE") and vehicle then
			State.Values["3/0/UPGRADE"].on = false
			local vSeat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
			if vSeat then vSeat.MaxSpeed = math.max(vSeat.MaxSpeed, 180); vSeat.Torque = math.max(vSeat.Torque, 50000) end
		end
	end)

	State.UnloadHook = function()
		pcall(function() RunService:UnbindFromRenderStep("OrbitIntegratedAimStep") end)
		if espConn then espConn:Disconnect() end; if vehConn then vehConn:Disconnect() end
		if mouseConn then mouseConn:Disconnect() end; if lookConn then lookConn:Disconnect() end; if idledConn then idledConn:Disconnect() end
		stopFly(); stopVehFly(); setOwnCarNoclip(nil, false); setGlobalCarNoclip(false)
		setFreecam(false); setCharacterNoCollision(false); applyWeather(false); applyLowGraphics(false)
		Lighting.FogEnd = worldBackup.fogEnd; Lighting.FogStart = worldBackup.fogStart; Lighting.ClockTime = worldBackup.clockTime
		if warpPart then warpPart:Destroy(); warpPart = nil end
		if circleVector then circleVector:Remove(); circleVector = nil end; if circleSilent then circleSilent:Remove(); circleSilent = nil end
		clearVisualMap(playerEspData); clearVisualMap(npcEspData); clearVisualMap(vehEspData); clearVisualMap(objEspData)
		CrosshairGui.Visible = false; MiscOverlay.Visible = false; RadarBox.Visible = false
	end
end