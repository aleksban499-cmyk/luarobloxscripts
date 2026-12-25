--!strict
return function(ctx: any)
	ctx = ctx or {}
	local Players: Players = ctx.Players or game:GetService("Players")
	local RunService: RunService = ctx.RunService or game:GetService("RunService")
	local Lighting: Lighting = ctx.Lighting or game:GetService("Lighting")
	local UserInputService: UserInputService = ctx.UserInputService or game:GetService("UserInputService")
	local ScreenGui: ScreenGui = ctx.ScreenGui
	local State = ctx.State or { Values = {}, Library = {} }
	local Theme = ctx.Theme or {
		Panel = Color3.fromRGB(11, 12, 15),
		Stroke = Color3.fromRGB(42, 45, 52),
		Text = Color3.fromRGB(238, 241, 246),
		BlueGlow = Color3.fromRGB(64, 132, 255),
		Amber = Color3.fromRGB(238, 168, 24),
	}
	local TechFont = ctx.TechFont or {
		Bold = Enum.Font.GothamBold,
		Medium = Enum.Font.GothamMedium,
	}

	local function New(class: string, props: { [string]: any }): Instance
		if type(ctx.New) == "function" then
			return ctx.New(class, props)
		end
		local inst = Instance.new(class)
		for k, v in pairs(props) do
			(inst :: any)[k] = v
		end
		return inst
	end

	local function Corner(p: GuiObject, r: number?)
		if type(ctx.Corner) == "function" then
			return ctx.Corner(p, r)
		end
		return New("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = p })
	end

	local function Stroke(p: GuiObject, c: Color3?, t: number?, tr: number?)
		if type(ctx.Stroke) == "function" then
			return ctx.Stroke(p, c, t, tr)
		end
		return New("UIStroke", { Color = c or Theme.Stroke, Thickness = t or 1, Transparency = tr or 0.35, Parent = p })
	end

	local function tr(s: string): string
		if type(ctx.tr) == "function" then
			return ctx.tr(s)
		end
		return s
	end

	local H = ctx.Helpers or {}
	local function isOn(id: string): boolean
		if type(H.isOn) == "function" then return H.isOn(id) end
		local v = State.Values and State.Values[id]
		return v ~= nil and v.on == true
	end
	local function getAmt(id: string, fallback: number): number
		if type(H.getAmt) == "function" then return H.getAmt(id, fallback) end
		local v = State.Values and State.Values[id]
		return if v and type(v.amount) == "number" and v.amount > 0 then v.amount else fallback
	end
	local function getColor3(id: string, fallback: Color3): Color3
		if type(H.getColor3) == "function" then return H.getColor3(id, fallback) end
		local v = State.Values and State.Values[id]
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
		if type(H.isFriendTarget) == "function" then return H.isFriendTarget(plr) end
		local ok, res = pcall(function() return Players.LocalPlayer:IsFriendsWith(plr.UserId) end)
		if ok and res then return true end
		local friendList = State.Library and State.Library["6/0/"]
		return friendList ~= nil and friendList[plr.Name] ~= nil
	end
	local function isAdminPlayer(plr: Player): boolean
		if type(H.isAdminPlayer) == "function" then return H.isAdminPlayer(plr) end
		local char = plr.Character
		if char then
			if char:FindFirstChildWhichIsA("ForceField") then return true end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and (hum.MaxHealth >= 1e6 or hum.Health >= 1e6) then return true end
		end
		local teamName = plr.Team and string.lower(plr.Team.Name) or ""
		return string.find(teamName, "admin", 1, true) ~= nil or string.find(teamName, "mod", 1, true) ~= nil
	end
	local function isPlayerDead(char: Model, hum: Humanoid): boolean
		if type(H.isPlayerDead) == "function" then return H.isPlayerDead(char, hum) end
		return hum.Health <= 0
	end
	local function getArmorValue(plr: Player, char: Model): (number, number)
		if type(H.getArmorValue) == "function" then return H.getArmorValue(plr, char) end
		local arm = tonumber(char:GetAttribute("Armor") or plr:GetAttribute("Armor")) or 0
		local maxArm = tonumber(char:GetAttribute("MaxArmor") or plr:GetAttribute("MaxArmor")) or 100
		return arm, math.max(maxArm, 1)
	end
	local function getCachedNpcs(): { Model }
		if type(H.getCachedNpcs) == "function" then return H.getCachedNpcs() end
		local out: { Model } = {}
		for _, inst in ipairs(workspace:GetChildren()) do
			if inst:IsA("Model") and Players:GetPlayerFromCharacter(inst) == nil and inst:FindFirstChildOfClass("Humanoid") then
				table.insert(out, inst)
			end
		end
		return out
	end

	type VisualEntry = {
		highlight: Highlight?,
		text: any,
		tracer: any,
		box2d: any,
		hpBg: any,
		hpFg: any,
		armBg: any,
		armFg: any,
		bones: { any },
		box3d: { any },
		uiBox: Frame?,
		uiStroke: UIStroke?,
		uiLabel: TextLabel?,
		uiHpBg: Frame?,
		uiHpFg: Frame?,
		uiArmBg: Frame?,
		uiArmFg: Frame?,
		uiTracer: Frame?,
	}

	local drw: any = (Drawing :: any)
	local hasDrawing = false
	if type(drw) == "table" and type(drw.new) == "function" then
		local ok = pcall(function()
			local test = drw.new("Line")
			if test then test:Remove() end
		end)
		hasDrawing = ok
	end

	local BONE_PAIRS = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" },
		{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
		{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	}
	local BOX3D_EDGES = {
		{ 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
		{ 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
		{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
	}

	local mounted = false
	local espConn: RBXScriptConnection? = nil
	local seatRefreshClock = 0
	local cachedSeats: { VehicleSeat } = {}

	local playerEspData: { [Player]: VisualEntry } = {}
	local npcEspData: { [Model]: VisualEntry } = {}
	local vehEspData: { [Instance]: VisualEntry } = {}
	local objEspData: { [Instance]: VisualEntry } = {}

	local fallbackGui: ScreenGui? = nil
	local parentGui: Instance = ScreenGui
	if not parentGui then
		local lp = Players.LocalPlayer
		local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
		if pg then
			local sg = Instance.new("ScreenGui")
			sg.Name = "OrbitEspFallbackGui"
			sg.ResetOnSpawn = false
			sg.IgnoreGuiInset = true
			sg.DisplayOrder = 999
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			sg.Parent = pg
			fallbackGui = sg
			parentGui = sg
		end
	end

	local EspLayer = New("Frame", {
		Name = "OrbitEspFallbackLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 12,
		Parent = parentGui,
	}) :: Frame

	local CrosshairGui = New("Frame", { Name = "OrbitCrosshair", Size = UDim2.new(0, 18, 0, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 30, Parent = parentGui }) :: Frame
	local crossH = New("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1), BackgroundColor3 = Theme.BlueGlow, BorderSizePixel = 0, Parent = CrosshairGui }) :: Frame
	local crossV = New("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0), BackgroundColor3 = Theme.BlueGlow, BorderSizePixel = 0, Parent = CrosshairGui }) :: Frame

	local MiscOverlay = New("Frame", { Name = "OrbitMiscOverlay", Size = UDim2.new(0, 250, 0, 148), Position = UDim2.new(0, 18, 0.5, -74), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.25, Visible = false, ZIndex = 28, Parent = parentGui }) :: Frame
	Corner(MiscOverlay, 8); Stroke(MiscOverlay, Theme.Stroke, 1, 0.35)
	local MiscText = New("TextLabel", { Size = UDim2.new(1, -16, 1, -12), Position = UDim2.new(0, 8, 0, 6), BackgroundTransparency = 1, Text = "", TextColor3 = Theme.Text, Font = TechFont.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = MiscOverlay }) :: TextLabel

	local RadarBox = New("Frame", { Name = "OrbitRadar", Size = UDim2.new(0, 176, 0, 176), Position = UDim2.new(1, -194, 1, -194), BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.25, Visible = false, ZIndex = 28, Parent = parentGui }) :: Frame
	Corner(RadarBox, 88); Stroke(RadarBox, Theme.BlueGlow, 1.2, 0.35)
	New("Frame", { Size = UDim2.new(0, 6, 0, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = RadarBox })

	local radarDots: { Frame } = {}
	local function getRadarDot(i: number): Frame
		local dot = radarDots[i]
		if not dot then
			dot = New("Frame", { Size = UDim2.new(0, 6, 0, 6), AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Parent = RadarBox }) :: Frame
			Corner(dot, 3)
			radarDots[i] = dot
		end
		return dot
	end

	local function refreshSeats()
		table.clear(cachedSeats)
		for _, inst in ipairs(workspace:GetDescendants()) do
			if inst:IsA("VehicleSeat") then
				table.insert(cachedSeats, inst)
			end
		end
	end

	local function removeDrawing(obj: any)
		if obj then
			pcall(function()
				obj.Visible = false
				obj:Remove()
			end)
		end
	end

	local function hideVisualEntry(d: VisualEntry)
		for _, k in ipairs({ "text", "tracer", "box2d", "hpBg", "hpFg", "armBg", "armFg" }) do
			local o = (d :: any)[k]
			if o then pcall(function() o.Visible = false end) end
		end
		for _, ln in ipairs(d.bones) do
			if ln then pcall(function() ln.Visible = false end) end
		end
		for _, ln in ipairs(d.box3d) do
			if ln then pcall(function() ln.Visible = false end) end
		end
		if d.uiBox then d.uiBox.Visible = false end
		if d.uiLabel then d.uiLabel.Visible = false end
		if d.uiHpBg then d.uiHpBg.Visible = false end
		if d.uiArmBg then d.uiArmBg.Visible = false end
		if d.uiTracer then d.uiTracer.Visible = false end
	end

	local function destroyVisualEntry(d: VisualEntry)
		if d.highlight then d.highlight:Destroy(); d.highlight = nil end
		for _, k in ipairs({ "text", "tracer", "box2d", "hpBg", "hpFg", "armBg", "armFg" }) do
			removeDrawing((d :: any)[k]); (d :: any)[k] = nil
		end
		for _, ln in ipairs(d.bones) do removeDrawing(ln) end; table.clear(d.bones)
		for _, ln in ipairs(d.box3d) do removeDrawing(ln) end; table.clear(d.box3d)
		if d.uiBox then d.uiBox:Destroy(); d.uiBox = nil; d.uiStroke = nil end
		if d.uiLabel then d.uiLabel:Destroy(); d.uiLabel = nil end
		if d.uiHpBg then d.uiHpBg:Destroy(); d.uiHpBg = nil; d.uiHpFg = nil end
		if d.uiArmBg then d.uiArmBg:Destroy(); d.uiArmBg = nil; d.uiArmFg = nil end
		if d.uiTracer then d.uiTracer:Destroy(); d.uiTracer = nil end
	end

	local function clearVisualMap(map: { [any]: VisualEntry })
		for k, d in pairs(map) do destroyVisualEntry(d); map[k] = nil end
	end

	local function newVisualEntry(): VisualEntry
		return { highlight = nil, text = nil, tracer = nil, box2d = nil, hpBg = nil, hpFg = nil, armBg = nil, armFg = nil, bones = {}, box3d = {} }
	end

	local function getHealthColor(hp: number, maxHp: number): Color3
		return Color3.fromHSV(math.clamp(hp / math.max(maxHp, 1), 0, 1) * 0.33, 1, 1)
	end

	local function ensureUiBox(d: VisualEntry)
		if d.uiBox then return end
		local box = New("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = EspLayer }) :: Frame
		local stroke = Stroke(box, Theme.BlueGlow, 1.5, 0) :: UIStroke
		d.uiBox = box
		d.uiStroke = stroke
	end

	local function ensureUiLabel(d: VisualEntry)
		if d.uiLabel then return end
		local lbl = New("TextLabel", {
			BackgroundTransparency = 1,
			TextColor3 = Theme.Text,
			TextStrokeTransparency = 0.25,
			Font = TechFont.Bold,
			TextSize = 12,
			Visible = false,
			Parent = EspLayer,
		}) :: TextLabel
		d.uiLabel = lbl
	end

	local function ensureUiHp(d: VisualEntry)
		if d.uiHpBg then return end
		local bg = New("Frame", { BackgroundColor3 = Color3.fromRGB(15, 15, 18), BorderSizePixel = 0, Visible = false, Parent = EspLayer }) :: Frame
		local fg = New("Frame", { BackgroundColor3 = Color3.fromRGB(80, 220, 100), BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), Parent = bg }) :: Frame
		d.uiHpBg = bg
		d.uiHpFg = fg
	end

	local function ensureUiArm(d: VisualEntry)
		if d.uiArmBg then return end
		local bg = New("Frame", { BackgroundColor3 = Color3.fromRGB(15, 15, 18), BorderSizePixel = 0, Visible = false, Parent = EspLayer }) :: Frame
		local fg = New("Frame", { BackgroundColor3 = Color3.fromRGB(70, 155, 255), BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), Parent = bg }) :: Frame
		d.uiArmBg = bg
		d.uiArmFg = fg
	end

	local function ensureUiTracer(d: VisualEntry)
		if d.uiTracer then return end
		local line = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Visible = false,
			Parent = EspLayer,
		}) :: Frame
		d.uiTracer = line
	end

	local function renderBoxAndBars(cam: Camera, d: VisualEntry, model: Model, color: Color3, hp: number?, maxHp: number?, armor: number?, maxArmor: number?, opts: any)
		if opts.glow then
			local hl = d.highlight
			if not hl or hl.Parent ~= model then
				if hl then hl:Destroy() end
				local newHl = Instance.new("Highlight")
				newHl.FillTransparency = 0.72; newHl.OutlineTransparency = 0.15; newHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				newHl.FillColor = color; newHl.OutlineColor = color; newHl.Parent = model
				d.highlight = newHl
			else
				hl.FillColor = color; hl.OutlineColor = color
			end
		elseif d.highlight then
			d.highlight:Destroy(); d.highlight = nil
		end

		local cf, size = model:GetBoundingBox()
		local cPos, half = cf.Position, size * 0.5
		local corners = {
			cPos + Vector3.new(-half.X, -half.Y, -half.Z), cPos + Vector3.new(half.X, -half.Y, -half.Z),
			cPos + Vector3.new(half.X, -half.Y, half.Z), cPos + Vector3.new(-half.X, -half.Y, half.Z),
			cPos + Vector3.new(-half.X, half.Y, -half.Z), cPos + Vector3.new(half.X, half.Y, -half.Z),
			cPos + Vector3.new(half.X, half.Y, half.Z), cPos + Vector3.new(-half.X, half.Y, half.Z),
		}
		local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
		local projected: { Vector2? } = {}
		local anyOnScreen = false
		for i, pt in ipairs(corners) do
			local sp, vis = cam:WorldToViewportPoint(pt)
			if vis and sp.Z > 0 then
				anyOnScreen = true; projected[i] = Vector2.new(sp.X, sp.Y)
				minX = math.min(minX, sp.X); maxX = math.max(maxX, sp.X)
				minY = math.min(minY, sp.Y); maxY = math.max(maxY, sp.Y)
			end
		end

		if not anyOnScreen then
			hideVisualEntry(d)
			return
		end

		local boxW = math.max(2, maxX - minX)
		local boxH = math.max(2, maxY - minY)

		if hasDrawing then
			if opts.box2d then
				if not d.box2d then d.box2d = drw.new("Square"); d.box2d.Filled = false; d.box2d.Thickness = 1.5 end
				d.box2d.Position = Vector2.new(minX, minY); d.box2d.Size = Vector2.new(boxW, boxH); d.box2d.Color = color; d.box2d.Visible = true
			elseif d.box2d then d.box2d.Visible = false end

			if opts.box3d then
				if #d.box3d == 0 then for _ = 1, #BOX3D_EDGES do local ln = drw.new("Line"); ln.Thickness = 1.4; table.insert(d.box3d, ln) end end
				for i, e in ipairs(BOX3D_EDGES) do
					local ln = d.box3d[i]; local pA, pB = projected[e[1]], projected[e[2]]
					if ln and pA and pB then ln.From = pA; ln.To = pB; ln.Color = color; ln.Visible = true elseif ln then ln.Visible = false end
				end
			elseif #d.box3d > 0 then for _, ln in ipairs(d.box3d) do if ln then ln.Visible = false end end end

			if opts.tracer then
				if not d.tracer then d.tracer = drw.new("Line"); d.tracer.Thickness = 1.5 end
				d.tracer.From = opts.origin; d.tracer.To = Vector2.new((minX + maxX) * 0.5, maxY); d.tracer.Color = color; d.tracer.Visible = true
			elseif d.tracer then d.tracer.Visible = false end

			if opts.hpBar and hp and maxHp and maxHp > 0 then
				local ratio = math.clamp(hp / maxHp, 0, 1); local h = math.max(4, boxH); local x = minX - 6
				if not d.hpBg then d.hpBg = drw.new("Line"); d.hpBg.Thickness = 4; d.hpBg.Color = Color3.fromRGB(15, 15, 18) end
				if not d.hpFg then d.hpFg = drw.new("Line"); d.hpFg.Thickness = 2.5 end
				d.hpBg.From = Vector2.new(x, maxY); d.hpBg.To = Vector2.new(x, minY); d.hpBg.Visible = true
				d.hpFg.From = Vector2.new(x, maxY); d.hpFg.To = Vector2.new(x, maxY - h * ratio); d.hpFg.Color = getHealthColor(hp, maxHp); d.hpFg.Visible = true
			else if d.hpBg then d.hpBg.Visible = false end; if d.hpFg then d.hpFg.Visible = false end end

			if opts.armorBar and armor and maxArmor and maxArmor > 0 and armor > 0 then
				local ratio = math.clamp(armor / maxArmor, 0, 1); local h = math.max(4, boxH); local x = minX - 12
				if not d.armBg then d.armBg = drw.new("Line"); d.armBg.Thickness = 4; d.armBg.Color = Color3.fromRGB(15, 15, 18) end
				if not d.armFg then d.armFg = drw.new("Line"); d.armFg.Thickness = 2.5; d.armFg.Color = Color3.fromRGB(70, 155, 255) end
				d.armBg.From = Vector2.new(x, maxY); d.armBg.To = Vector2.new(x, minY); d.armBg.Visible = true
				d.armFg.From = Vector2.new(x, maxY); d.armFg.To = Vector2.new(x, maxY - h * ratio); d.armFg.Visible = true
			else if d.armBg then d.armBg.Visible = false end; if d.armFg then d.armFg.Visible = false end end

			if opts.skeleton then
				if #d.bones == 0 then for _ = 1, #BONE_PAIRS do local ln = drw.new("Line"); ln.Thickness = 1.35; table.insert(d.bones, ln) end end
				for i, pair in ipairs(BONE_PAIRS) do
					local ln = d.bones[i]; local p0 = model:FindFirstChild(pair[1]) :: BasePart?; local p1 = model:FindFirstChild(pair[2]) :: BasePart?
					if ln and p0 and p1 then
						local s0, o0 = cam:WorldToViewportPoint(p0.Position); local s1, o1 = cam:WorldToViewportPoint(p1.Position)
						if o0 and o1 and s0.Z > 0 and s1.Z > 0 then ln.From = Vector2.new(s0.X, s0.Y); ln.To = Vector2.new(s1.X, s1.Y); ln.Color = color; ln.Visible = true else ln.Visible = false end
					elseif ln then ln.Visible = false end
				end
			elseif #d.bones > 0 then for _, ln in ipairs(d.bones) do if ln then ln.Visible = false end end end

			if opts.text and opts.text ~= "" then
				if not d.text then d.text = drw.new("Text"); d.text.Center = true; d.text.Outline = true; d.text.Size = 13; d.text.Font = 2 end
				d.text.Text = opts.text; d.text.Position = Vector2.new((minX + maxX) * 0.5, minY - 16); d.text.Color = color; d.text.Visible = true
			elseif d.text then d.text.Visible = false end
		else
			if opts.box2d or opts.box3d then
				ensureUiBox(d)
				local box = d.uiBox :: Frame
				local stroke = d.uiStroke :: UIStroke
				box.Position = UDim2.fromOffset(minX, minY)
				box.Size = UDim2.fromOffset(boxW, boxH)
				stroke.Color = color
				box.Visible = true
			elseif d.uiBox then
				d.uiBox.Visible = false
			end

			if opts.tracer then
				ensureUiTracer(d)
				local line = d.uiTracer :: Frame
				local pA: Vector2 = opts.origin
				local pB = Vector2.new((minX + maxX) * 0.5, maxY)
				local delta = pB - pA
				local len = math.max(1, delta.Magnitude)
				line.Size = UDim2.fromOffset(len, 1.5)
				line.Position = UDim2.fromOffset((pA.X + pB.X) * 0.5, (pA.Y + pB.Y) * 0.5)
				line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
				line.BackgroundColor3 = color
				line.Visible = true
			elseif d.uiTracer then
				d.uiTracer.Visible = false
			end

			if opts.hpBar and hp and maxHp and maxHp > 0 then
				ensureUiHp(d)
				local ratio = math.clamp(hp / maxHp, 0, 1)
				local bg = d.uiHpBg :: Frame
				local fg = d.uiHpFg :: Frame
				bg.Position = UDim2.fromOffset(minX - 7, minY)
				bg.Size = UDim2.fromOffset(4, boxH)
				fg.Position = UDim2.fromScale(0, 1 - ratio)
				fg.Size = UDim2.fromScale(1, ratio)
				fg.BackgroundColor3 = getHealthColor(hp, maxHp)
				bg.Visible = true
			elseif d.uiHpBg then
				d.uiHpBg.Visible = false
			end

			if opts.armorBar and armor and maxArmor and maxArmor > 0 and armor > 0 then
				ensureUiArm(d)
				local ratio = math.clamp(armor / maxArmor, 0, 1)
				local bg = d.uiArmBg :: Frame
				local fg = d.uiArmFg :: Frame
				bg.Position = UDim2.fromOffset(minX - 13, minY)
				bg.Size = UDim2.fromOffset(4, boxH)
				fg.Position = UDim2.fromScale(0, 1 - ratio)
				fg.Size = UDim2.fromScale(1, ratio)
				bg.Visible = true
			elseif d.uiArmBg then
				d.uiArmBg.Visible = false
			end

			if opts.text and opts.text ~= "" then
				ensureUiLabel(d)
				local lbl = d.uiLabel :: TextLabel
				lbl.Text = opts.text
				lbl.TextColor3 = color
				lbl.Position = UDim2.fromOffset((minX + maxX) * 0.5 - 120, minY - 20)
				lbl.Size = UDim2.fromOffset(240, 18)
				lbl.Visible = true
			elseif d.uiLabel then
				d.uiLabel.Visible = false
			end
		end
	end

	local function collectEnabledNames(): { string }
		local out: { string } = {}
		for id, v in pairs(State.Values or {}) do
			if v.on and not string.match(id, "/master$") then
				table.insert(out, tr(string.match(id, "([^/]+)$") or id))
			end
		end
		table.sort(out)
		return out
	end

	local function Mount()
		if mounted then return end
		mounted = true
		EspLayer.Visible = not hasDrawing
		refreshSeats()

		espConn = RunService.RenderStepped:Connect(function(dt: number)
			local cam = workspace.CurrentCamera
			if not cam then return end

			seatRefreshClock += dt
			if seatRefreshClock >= 2 then
				seatRefreshClock = 0
				refreshSeats()
			end

			local lp = Players.LocalPlayer
			local origin = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)
			local myChar = lp.Character
			local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?

			CrosshairGui.Visible = isOn("1/7/CROSSHAIR")
			local crossCol = getColor3("1/7/CROSSHAIR", Theme.BlueGlow)
			crossH.BackgroundColor3 = crossCol; crossV.BackgroundColor3 = crossCol

			local showP = isOn("1/7/PLAYERS AROUND")
			local showA = isOn("1/7/ADMINS AROUND")
			local showM = isOn("1/7/ADMIN MONITOR")
			local showE = isOn("1/7/ENABLED FUNCTIONS")
			local adminsList: { string } = {}; local nearPlayers = 0
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr == lp then continue end
				if isAdminPlayer(plr) then table.insert(adminsList, plr.Name) end
				local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if myHrp and hrp and (hrp.Position - myHrp.Position).Magnitude <= 120 then nearPlayers += 1 end
			end
			if showP or showA or showM or showE then
				local lines: { string } = {}
				if showP then table.insert(lines, "Игроков рядом: " .. tostring(nearPlayers)) end
				if showA then table.insert(lines, "Админов рядом: " .. tostring(#adminsList)) end
				if showM then table.insert(lines, "Админы: " .. (if #adminsList > 0 then table.concat(adminsList, ", ") else "нет")) end
				if showE then table.insert(lines, "Активно: " .. tostring(#collectEnabledNames())) end
				MiscOverlay.BackgroundTransparency = math.clamp(getAmt("1/7/BACKGROUND ALPHA", 35) / 100, 0, 0.9)
				MiscText.Text = table.concat(lines, "\n"); MiscOverlay.Visible = true
			else MiscOverlay.Visible = false end

			local radarOn = isOn("1/6/BACKGROUND") or isOn("1/6/DISPLAY HEADING")
			RadarBox.Visible = radarOn
			if radarOn and myHrp then
				local zoom = math.max(25, getAmt("1/6/ZOOM", 120))
				RadarBox.BackgroundTransparency = math.clamp(getAmt("1/6/BACKGROUND ALPHA", 35) / 100, 0, 0.9)
				local dotIdx = 0; local yaw = select(2, cam.CFrame:ToEulerAnglesYXZ()); local cosY, sinY = math.cos(yaw), math.sin(yaw)
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr == lp then continue end
					local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?; if not hrp then continue end
					local delta = hrp.Position - myHrp.Position
					local rx = (delta.X * cosY - delta.Z * sinY) / zoom
					local rz = (delta.X * sinY + delta.Z * cosY) / zoom
					if math.sqrt(rx * rx + rz * rz) <= 1 then
						dotIdx += 1; local dot = getRadarDot(dotIdx)
						dot.Position = UDim2.new(0.5 + rx * 0.44, 0, 0.5 + rz * 0.44, 0)
						dot.BackgroundColor3 = if isAdminPlayer(plr) then Theme.Amber elseif isFriendTarget(plr) then Color3.fromRGB(70, 220, 120) else Color3.fromRGB(255, 80, 95)
						dot.Visible = true
					end
				end
				for i = dotIdx + 1, #radarDots do radarDots[i].Visible = false end
			else for _, dot in ipairs(radarDots) do dot.Visible = false end end

			local pMaster, fMaster, aMaster = isOn("1/0/master"), isOn("1/1/master"), isOn("1/2/master")
			for plr, d in pairs(playerEspData) do if not plr.Parent then destroyVisualEntry(d); playerEspData[plr] = nil end end
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr == lp then continue end
				local char = plr.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?; local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not char or not hrp or not hum then continue end
				local isAdm, isFr = isAdminPlayer(plr), isFriendTarget(plr)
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
				renderBoxAndBars(cam, d, char, color, hum.Health, hum.MaxHealth, armVal, armMax, {
					box2d = isOn(sec .. "2D BOX"),
					box3d = isOn(sec .. "3D BOX"),
					glow = isOn(sec .. "GLOW AND CHAMS"),
					tracer = isOn(sec .. "LINES"),
					skeleton = isOn(sec .. "SKELETON"),
					hpBar = isOn(sec .. "HEALTH BAR"),
					armorBar = isOn(sec .. "ARMOR BAR"),
					text = table.concat(info, " | "),
					origin = origin,
				})
			end

			if isOn("1/3/master") then
				for _, m in ipairs(getCachedNpcs()) do
					if not m.Parent then local old = npcEspData[m]; if old then destroyVisualEntry(old); npcEspData[m] = nil end; continue end
					local hum = m:FindFirstChildOfClass("Humanoid"); local hrp = m:FindFirstChild("HumanoidRootPart") :: BasePart?; if not hum or not hrp then continue end
					local dist = if myHrp then (hrp.Position - myHrp.Position).Magnitude else 0; if dist > 400 then continue end
					local d = npcEspData[m]; if not d then d = newVisualEntry(); npcEspData[m] = d end
					local parts: { string } = {}; if isOn("1/3/NAMES") then table.insert(parts, "[BOT] " .. m.Name) end; if isOn("1/3/DISTANCE") then table.insert(parts, string.format("%.0fm", dist)) end
					renderBoxAndBars(cam, d, m, getColor3("1/3/GLOW AND CHAMS", Color3.fromRGB(255, 115, 70)), hum.Health, hum.MaxHealth, nil, nil, {
						box2d = isOn("1/3/2D BOX"),
						box3d = isOn("1/3/3D BOX"),
						glow = isOn("1/3/GLOW AND CHAMS"),
						tracer = isOn("1/3/LINES"),
						skeleton = isOn("1/3/SKELETON"),
						hpBar = isOn("1/3/HEALTH BAR"),
						armorBar = false,
						text = table.concat(parts, " | "),
						origin = origin,
					})
				end
			else clearVisualMap(npcEspData) end

			if isOn("1/4/master") then
				for _, seat in ipairs(cachedSeats) do
					if not seat.Parent then continue end
					local model = seat:FindFirstAncestorOfClass("Model"); if not model or not myHrp then continue end
					local dist = (seat.Position - myHrp.Position).Magnitude; if dist > 500 then continue end
					local d = vehEspData[model]; if not d then d = newVisualEntry(); vehEspData[model] = d end
					local parts: { string } = {}; if isOn("1/4/NAMES") then table.insert(parts, model.Name) end; if isOn("1/4/STATUS") then table.insert(parts, if seat.Occupant then "BUSY" else "FREE") end; if isOn("1/4/DISTANCE") then table.insert(parts, string.format("%.0fm", dist)) end
					renderBoxAndBars(cam, d, model, getColor3("1/4/GLOW AND CHAMS", Color3.fromRGB(64, 196, 255)), nil, nil, nil, nil, {
						box2d = isOn("1/4/2D BOX"),
						box3d = isOn("1/4/3D BOX"),
						glow = isOn("1/4/GLOW AND CHAMS"),
						tracer = isOn("1/4/LINES"),
						skeleton = false,
						hpBar = false,
						armorBar = false,
						text = table.concat(parts, " | "),
						origin = origin,
					})
				end
			else clearVisualMap(vehEspData) end

			if isOn("1/5/master") then
				local filteredNames = State.Library and State.Library["6/2/"]; local onlyFiltered = isOn("1/5/ONLY FILTERED")
				for _, inst in ipairs(workspace:GetChildren()) do
					if inst:IsA("Model") and Players:GetPlayerFromCharacter(inst) == nil and not inst:FindFirstChildOfClass("Humanoid") then
						if onlyFiltered and (not filteredNames or not filteredNames[inst.Name]) then continue end
						local dist = if myHrp then (inst:GetPivot().Position - myHrp.Position).Magnitude else 0; if dist > 350 then continue end
						local d = objEspData[inst]; if not d then d = newVisualEntry(); objEspData[inst] = d end
						local parts: { string } = {}; if isOn("1/5/NAMES") then table.insert(parts, inst.Name) end; if isOn("1/5/DISTANCE") then table.insert(parts, string.format("%.0fm", dist)) end
						renderBoxAndBars(cam, d, inst, getColor3("1/5/GLOW AND CHAMS", Color3.fromRGB(185, 130, 255)), nil, nil, nil, nil, {
							box2d = false,
							box3d = false,
							glow = isOn("1/5/GLOW AND CHAMS"),
							tracer = false,
							skeleton = false,
							hpBar = false,
							armorBar = false,
							text = table.concat(parts, " | "),
							origin = origin,
						})
					end
				end
			else clearVisualMap(objEspData) end
		end)
	end

	local function Unmount()
		mounted = false
		if espConn then espConn:Disconnect(); espConn = nil end
		clearVisualMap(playerEspData); clearVisualMap(npcEspData); clearVisualMap(vehEspData); clearVisualMap(objEspData)
		CrosshairGui.Visible = false; MiscOverlay.Visible = false; RadarBox.Visible = false; EspLayer.Visible = false
		if fallbackGui then fallbackGui:Destroy(); fallbackGui = nil end
	end

	return { Mount = Mount, Unmount = Unmount }
end
