-- language: Lua, target: Roblox (Kemerovo RP), executor any
-- apathy v2.3 | Rayfield Amethyst | anti-flip vehicle + global noclip + yaw-only flight + directional car ram
local okRay, Rayfield = pcall(function()
	return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)
if not okRay or not Rayfield then
	warn("[apathy] Rayfield failed")
	return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ===================== STATE =====================
local vehicleFlyEnabled = false
local vehicleFlyActive = false
local vehicleSpeed = 120
local vehicleRoot = nil
local vehicleModel = nil
local vehicleBV = nil
local vehicleBG = nil
local vehicleConn = nil
local vehicleMonitor = nil

-- RAM STATE (stays on until toggled off or exited vehicle)
local selectedTargetName = nil
local ramDirection = "Auto (Predict)"
local ramDistanceOffset = 14
local ramActive = false
local ramSpeed = 260
local ramConn = nil
local ramBV = nil
local ramBG = nil
local ramOrbitAngle = 0

local RAM_DIRECTIONS = {
	"Auto (Predict)",
	"Left -> Right",
	"Right -> Left",
	"Top -> Down",
	"Bottom -> Up",
	"Front -> Back",
	"Back -> Front",
	"Diag TL -> BR",
	"Diag TR -> BL",
	"Orbit / Spin"
}

local playerNoclip = false
local carNoclip = false
local globalVehicleNoclip = false
local playerNoclipConn = nil
local carNoclipConn = nil
local globalNoclipConn = nil
local originalCanCollide = {}
local carOriginalCanCollide = {}
local globalVehicleOriginalCanCollide = {}

local espEnabled = false
local espObjects = {}

-- ===================== VEHICLE HELPERS =====================
local function getVehicleRoot()
	local char = LocalPlayer.Character
	if not char then return nil end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid or not humanoid.Sit then return nil end
	local seat = humanoid.SeatPart
	if not seat then return nil end
	local model = seat:FindFirstAncestorOfClass("Model")
	if model and model.PrimaryPart then
		return model.PrimaryPart, model
	end
	return seat, seat.Parent
end

local function isVehicleModel(model)
	if not model or not model:IsA("Model") then return false end
	if not model.PrimaryPart then return false end
	for _, child in ipairs(model:GetChildren()) do
		if child:IsA("Seat") or child:IsA("VehicleSeat") then
			return true
		end
	end
	return false
end

local function stopVehicleFly()
	vehicleFlyActive = false
	if vehicleConn then
		vehicleConn:Disconnect()
		vehicleConn = nil
	end
	if vehicleBV then
		vehicleBV:Destroy()
		vehicleBV = nil
	end
	if vehicleBG then
		vehicleBG:Destroy()
		vehicleBG = nil
	end
	if vehicleRoot and vehicleRoot.Parent then
		vehicleRoot.AssemblyLinearVelocity = Vector3.zero
		vehicleRoot.AssemblyAngularVelocity = Vector3.zero
	end
	vehicleRoot = nil
	vehicleModel = nil
end

local function startVehicleFly()
	if vehicleFlyActive or ramActive then return end
	local root, model = getVehicleRoot()
	if not root then return end
	vehicleRoot = root
	vehicleModel = model
	vehicleFlyActive = true

	vehicleBV = Instance.new("BodyVelocity")
	vehicleBV.Name = "ApathyFly"
	vehicleBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	vehicleBV.P = 10000
	vehicleBV.Velocity = Vector3.zero
	vehicleBV.Parent = vehicleRoot

	vehicleBG = Instance.new("BodyGyro")
	vehicleBG.Name = "ApathyAntiFlip"
	vehicleBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	vehicleBG.P = 1e5
	vehicleBG.D = 500
	vehicleBG.Parent = vehicleRoot

	vehicleConn = RunService.Heartbeat:Connect(function()
		if not vehicleFlyEnabled or ramActive or not vehicleRoot or not vehicleRoot.Parent then
			stopVehicleFly()
			return
		end

		vehicleRoot.AssemblyAngularVelocity = Vector3.zero

		local currentPos = vehicleRoot.Position
		vehicleBG.CFrame = CFrame.new(currentPos) * CFrame.Angles(0, 0, 0)

		local camCF = Camera.CFrame
		local look = camCF.LookVector
		local forward = Vector3.new(look.X, 0, look.Z)
		if forward.Magnitude > 0.001 then
			forward = forward.Unit
		else
			forward = Vector3.new(0, 0, -1)
		end

		local move = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			move = move + forward
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			move = move - forward
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			move = move + Vector3.new(0, 1, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			move = move - Vector3.new(0, 1, 0)
		end

		if move.Magnitude > 0 then
			move = move.Unit * vehicleSpeed
		end

		vehicleBV.Velocity = move
	end)
end

local function setVehicleFly(state)
	vehicleFlyEnabled = state
	if state then
		if not vehicleMonitor then
			vehicleMonitor = RunService.Heartbeat:Connect(function()
				if not vehicleFlyEnabled then return end
				if ramActive then return end
				local root = getVehicleRoot()
				if root then
					if not vehicleFlyActive then
						startVehicleFly()
					end
				else
					if vehicleFlyActive then
						stopVehicleFly()
					end
				end
			end)
		end
		if not ramActive then
			startVehicleFly()
		end
	else
		stopVehicleFly()
		if vehicleMonitor then
			vehicleMonitor:Disconnect()
			vehicleMonitor = nil
		end
	end
end

-- ===================== DIRECTIONAL CAR RAM =====================
local function getRamApproachPoint(tRoot, rootPos, dt)
	local basePos = tRoot.Position + (tRoot.AssemblyLinearVelocity * 0.12)
	local camCF = Camera.CFrame
	local camRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
	if camRight.Magnitude > 0.001 then
		camRight = camRight.Unit
	else
		camRight = Vector3.new(1, 0, 0)
	end

	local camForward = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
	if camForward.Magnitude > 0.001 then
		camForward = camForward.Unit
	else
		camForward = Vector3.new(0, 0, -1)
	end

	local d = ramDistanceOffset
	local mode = ramDirection

	if mode == "Auto (Predict)" then
		return basePos
	elseif mode == "Left -> Right" then
		-- заходим слева от цели и бьём вправо
		return basePos - (camRight * d)
	elseif mode == "Right -> Left" then
		-- заходим справа от цели и бьём влево
		return basePos + (camRight * d)
	elseif mode == "Top -> Down" then
		-- заходим сверху и продавливаем вниз
		return basePos + Vector3.new(0, d, 0)
	elseif mode == "Bottom -> Up" then
		-- заходим снизу и подбрасываем вверх
		return basePos - Vector3.new(0, d * 0.7, 0)
	elseif mode == "Front -> Back" then
		-- заходим спереди цели и сносим назад
		return basePos + (tRoot.CFrame.LookVector * d)
	elseif mode == "Back -> Front" then
		-- заходим со спины цели и толкаем вперёд
		return basePos - (tRoot.CFrame.LookVector * d)
	elseif mode == "Diag TL -> BR" then
		return basePos - (camRight * d * 0.75) + (camForward * d * 0.75)
	elseif mode == "Diag TR -> BL" then
		return basePos + (camRight * d * 0.75) + (camForward * d * 0.75)
	elseif mode == "Orbit / Spin" then
		ramOrbitAngle = (ramOrbitAngle + dt * 5.5) % (math.pi * 2)
		local offset = Vector3.new(math.cos(ramOrbitAngle) * d, 1.5, math.sin(ramOrbitAngle) * d)
		return basePos + offset
	end

	return basePos
end

local function stopCarRam(rootPart)
	ramActive = false
	if ramConn then
		ramConn:Disconnect()
		ramConn = nil
	end
	if ramBV then
		ramBV:Destroy()
		ramBV = nil
	end
	if ramBG then
		ramBG:Destroy()
		ramBG = nil
	end
	local targetPart = rootPart or getVehicleRoot()
	if targetPart and targetPart.Parent then
		targetPart.AssemblyLinearVelocity = Vector3.zero
		targetPart.AssemblyAngularVelocity = Vector3.zero
	end
	if vehicleFlyEnabled then
		startVehicleFly()
	end
end

local function triggerCarRam()
	if ramActive then
		stopCarRam(getVehicleRoot())
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = "Таран выключен.",
			Duration = 2
		})
		return
	end

	local root = getVehicleRoot()
	if not root then
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = "Сядь в автомобиль перед включением тарана.",
			Duration = 3
		})
		return
	end

	if not selectedTargetName or selectedTargetName == "" then
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = "Сначала выбери игрока из списка.",
			Duration = 3
		})
		return
	end

	local targetPlayer = Players:FindFirstChild(selectedTargetName)
	if not targetPlayer then
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = "Игрок не найден.",
			Duration = 3
		})
		return
	end

	if vehicleFlyActive then
		stopVehicleFly()
	end

	ramActive = true
	ramOrbitAngle = 0

	ramBV = Instance.new("BodyVelocity")
	ramBV.Name = "ApathyRamBV"
	ramBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	ramBV.P = 25000
	ramBV.Velocity = Vector3.zero
	ramBV.Parent = root

	ramBG = Instance.new("BodyGyro")
	ramBG.Name = "ApathyRamBG"
	ramBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	ramBG.P = 1e5
	ramBG.D = 500
	ramBG.Parent = root

	Rayfield:Notify({
		Title = "apathy v2.3",
		Content = string.format("Таран → %s [%s]", targetPlayer.Name, ramDirection),
		Duration = 3
	})

	ramConn = RunService.Heartbeat:Connect(function(dt)
		if not ramActive then return end

		local currentRoot = getVehicleRoot()
		if not currentRoot or not currentRoot.Parent then
			stopCarRam(root)
			return
		end

		if currentRoot ~= root then
			root = currentRoot
			ramBV.Parent = root
			ramBG.Parent = root
		end

		local tChar = targetPlayer.Character
		local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
		if not tRoot then
			ramBV.Velocity = Vector3.zero
			return
		end

		root.AssemblyAngularVelocity = Vector3.zero
		ramBG.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, 0)

		local predictedPos = tRoot.Position + (tRoot.AssemblyLinearVelocity * 0.12)
		local approachPoint = getRamApproachPoint(tRoot, root.Position, dt)

		-- Если ещё далеко от точки захода — обходим с нужного направления,
		-- а вблизи уже пробиваем сквозь цель по заданному вектору.
		local toApproach = approachPoint - root.Position
		local toTarget = predictedPos - root.Position
		local goalPos = (toTarget.Magnitude > ramDistanceOffset * 1.35 and ramDirection ~= "Auto (Predict)")
			and approachPoint
			or predictedPos

		local dir = goalPos - root.Position
		if dir.Magnitude > 0.05 then
			local speedMul = (ramDirection == "Top -> Down" or ramDirection == "Bottom -> Up") and 1.15 or 1.0
			ramBV.Velocity = dir.Unit * (ramSpeed * speedMul)
		else
			ramBV.Velocity = Vector3.zero
		end

		-- Лёгкий докрут вектора при слаппе влево/вправо/вверх/вниз
		if toTarget.Magnitude < ramDistanceOffset * 0.9 then
			local camCF = Camera.CFrame
			local camRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
			if camRight.Magnitude > 0.001 then camRight = camRight.Unit end

			local extra = Vector3.zero
			if ramDirection == "Left -> Right" then
				extra = camRight * (ramSpeed * 0.35)
			elseif ramDirection == "Right -> Left" then
				extra = -camRight * (ramSpeed * 0.35)
			elseif ramDirection == "Top -> Down" then
				extra = Vector3.new(0, -ramSpeed * 0.45, 0)
			elseif ramDirection == "Bottom -> Up" then
				extra = Vector3.new(0, ramSpeed * 0.45, 0)
			end
			ramBV.Velocity = ramBV.Velocity + extra
		end
	end)
end

local function getPlayerNamesList()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			table.insert(list, plr.Name)
		end
	end
	table.sort(list)
	return list
end

-- ===================== NOCLIP =====================
local function setPlayerNoclip(state)
	playerNoclip = state
	if state then
		if not playerNoclipConn then
			playerNoclipConn = RunService.Stepped:Connect(function()
				local char = LocalPlayer.Character
				if not char then return end
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						if originalCanCollide[part] == nil then
							originalCanCollide[part] = part.CanCollide
						end
						part.CanCollide = false
					end
				end
			end)
		end
	else
		if playerNoclipConn then
			playerNoclipConn:Disconnect()
			playerNoclipConn = nil
		end
		local char = LocalPlayer.Character
		if char then
			for part, value in pairs(originalCanCollide) do
				if part and part.Parent then
					part.CanCollide = value
				end
			end
		end
		table.clear(originalCanCollide)
	end
end

local function setCarNoclip(state)
	carNoclip = state
	if state then
		if not carNoclipConn then
			carNoclipConn = RunService.Stepped:Connect(function()
				local _, model = getVehicleRoot()
				if not model then return end
				for _, part in ipairs(model:GetDescendants()) do
					if part:IsA("BasePart") then
						if carOriginalCanCollide[part] == nil then
							carOriginalCanCollide[part] = part.CanCollide
						end
						part.CanCollide = false
					end
				end
			end)
		end
	else
		if carNoclipConn then
			carNoclipConn:Disconnect()
			carNoclipConn = nil
		end
		for part, value in pairs(carOriginalCanCollide) do
			if part and part.Parent then
				part.CanCollide = value
			end
		end
		table.clear(carOriginalCanCollide)
	end
end

local function applyGlobalVehicleNoclip()
	for _, model in ipairs(Workspace:GetDescendants()) do
		if isVehicleModel(model) then
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") then
					if globalVehicleOriginalCanCollide[part] == nil then
						globalVehicleOriginalCanCollide[part] = part.CanCollide
					end
					part.CanCollide = false
				end
			end
		end
	end
end

local function restoreGlobalVehicleNoclip()
	for part, value in pairs(globalVehicleOriginalCanCollide) do
		if part and part.Parent then
			part.CanCollide = value
		end
	end
	table.clear(globalVehicleOriginalCanCollide)
end

local function setGlobalVehicleNoclip(state)
	globalVehicleNoclip = state
	if state then
		if not globalNoclipConn then
			applyGlobalVehicleNoclip()
			globalNoclipConn = Workspace.DescendantAdded:Connect(function(descendant)
				if not globalVehicleNoclip then return end
				local model = descendant:FindFirstAncestorOfClass("Model")
				if model and isVehicleModel(model) then
					if descendant:IsA("BasePart") then
						if globalVehicleOriginalCanCollide[descendant] == nil then
							globalVehicleOriginalCanCollide[descendant] = descendant.CanCollide
						end
						descendant.CanCollide = false
					end
				end
			end)
		end
	else
		if globalNoclipConn then
			globalNoclipConn:Disconnect()
			globalNoclipConn = nil
		end
		restoreGlobalVehicleNoclip()
	end
end

-- ===================== ESP =====================
local function clearESP()
	for _, objs in pairs(espObjects) do
		if objs.box then objs.box:Destroy() end
		if objs.name then objs.name:Destroy() end
		if objs.dist then objs.dist:Destroy() end
	end
	table.clear(espObjects)
end

local function createESP(player)
	if player == LocalPlayer then return end
	if espObjects[player] then return end
	local box = Drawing.new("Square")
	box.Thickness = 1.5
	box.Filled = false
	box.Color = Color3.fromRGB(170, 100, 255)
	box.Visible = false
	local name = Drawing.new("Text")
	name.Size = 14
	name.Center = true
	name.Outline = true
	name.Color = Color3.fromRGB(255, 255, 255)
	name.Visible = false
	local dist = Drawing.new("Text")
	dist.Size = 12
	dist.Center = true
	dist.Outline = true
	dist.Color = Color3.fromRGB(180, 180, 255)
	dist.Visible = false
	espObjects[player] = {box = box, name = name, dist = dist}
end

local function updateESP()
	if not espEnabled then return end
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	for player, objs in pairs(espObjects) do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 then
			local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
			if onScreen and pos.Z > 0 then
				local size = 2000 / pos.Z
				objs.box.Size = Vector2.new(size * 0.7, size * 1.4)
				objs.box.Position = Vector2.new(pos.X - objs.box.Size.X / 2, pos.Y - objs.box.Size.Y / 2)
				objs.box.Visible = true
				objs.name.Text = player.Name
				objs.name.Position = Vector2.new(pos.X, pos.Y - size * 0.8)
				objs.name.Visible = true
				local distance = (myRoot.Position - root.Position).Magnitude
				objs.dist.Text = string.format("[%d]", math.floor(distance))
				objs.dist.Position = Vector2.new(pos.X, pos.Y + size * 0.75)
				objs.dist.Visible = true
			else
				objs.box.Visible = false
				objs.name.Visible = false
				objs.dist.Visible = false
			end
		else
			objs.box.Visible = false
			objs.name.Visible = false
			objs.dist.Visible = false
		end
	end
end

local function setESP(state)
	espEnabled = state
	if state then
		for _, player in ipairs(Players:GetPlayers()) do
			createESP(player)
		end
		if not _G.ApathyESPConn then
			_G.ApathyESPConn = RunService.RenderStepped:Connect(updateESP)
		end
	else
		clearESP()
		if _G.ApathyESPConn then
			_G.ApathyESPConn:Disconnect()
			_G.ApathyESPConn = nil
		end
	end
end

-- ===================== UI =====================
local Window = Rayfield:CreateWindow({
	Name = "apathy v2.3",
	LoadingTitle = "apathy v2.3",
	LoadingSubtitle = "Kemerovo RP — directional ram",
	Theme = "Amethyst",
	ConfigurationSaving = {
		Enabled = true,
		FolderName = "apathy",
		FileName = "apathy_v2_3_directional"
	},
	Discord = { Enabled = false },
	KeySystem = false
})

local MainTab = Window:CreateTab("Main", 4483362458)
MainTab:CreateSection("Vehicle")
MainTab:CreateToggle({
	Name = "Car Flight (straight, no flip)",
	CurrentValue = false,
	Flag = "CarFlight",
	Callback = function(Value)
		setVehicleFly(Value)
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = Value and "Car Flight ON — anti-flip active. W/S forward, E/Q up/down." or "Car Flight OFF",
			Duration = 3
		})
	end
})
MainTab:CreateSlider({
	Name = "Fly Speed",
	Range = {20, 400},
	Increment = 10,
	Suffix = " studs",
	CurrentValue = 120,
	Flag = "FlySpeed",
	Callback = function(Value)
		vehicleSpeed = Value
	end
})
MainTab:CreateSection("Vehicle Ram (In Car Only)")
local initialPlayers = getPlayerNamesList()
if #initialPlayers > 0 then
	selectedTargetName = initialPlayers[1]
end

local TargetDropdown = MainTab:CreateDropdown({
	Name = "Select Target Player",
	Options = initialPlayers,
	CurrentOption = initialPlayers[1] and {initialPlayers[1]} or {},
	MultipleOptions = false,
	Flag = "RamTargetPlayer",
	Callback = function(Option)
		if type(Option) == "table" then
			selectedTargetName = Option[1]
		else
			selectedTargetName = Option
		end
	end
})

MainTab:CreateDropdown({
	Name = "Slap / Ram Direction",
	Options = RAM_DIRECTIONS,
	CurrentOption = {"Auto (Predict)"},
	MultipleOptions = false,
	Flag = "RamDirection",
	Callback = function(Option)
		if type(Option) == "table" then
			ramDirection = Option[1] or "Auto (Predict)"
		else
			ramDirection = Option or "Auto (Predict)"
		end
	end
})

MainTab:CreateSlider({
	Name = "Approach Offset",
	Range = {4, 40},
	Increment = 1,
	Suffix = " studs",
	CurrentValue = 14,
	Flag = "RamOffset",
	Callback = function(Value)
		ramDistanceOffset = Value
	end
})

MainTab:CreateSlider({
	Name = "Ram Speed",
	Range = {120, 600},
	Increment = 20,
	Suffix = " studs",
	CurrentValue = 260,
	Flag = "RamSpeed",
	Callback = function(Value)
		ramSpeed = Value
	end
})

MainTab:CreateButton({
	Name = "Toggle Car Ram (On / Off)",
	Callback = function()
		triggerCarRam()
	end
})

MainTab:CreateToggle({
	Name = "Car Noclip (your car)",
	CurrentValue = false,
	Flag = "CarNoclip",
	Callback = function(Value)
		setCarNoclip(Value)
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = Value and "Car Noclip ON" or "Car Noclip OFF",
			Duration = 3
		})
	end
})
MainTab:CreateToggle({
	Name = "Global Vehicle Noclip (ALL cars)",
	CurrentValue = false,
	Flag = "GlobalCarNoclip",
	Callback = function(Value)
		setGlobalVehicleNoclip(Value)
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = Value and "Global Vehicle Noclip ON — all cars pass through walls" or "Global Vehicle Noclip OFF",
			Duration = 3
		})
	end
})
MainTab:CreateSection("Player")
MainTab:CreateToggle({
	Name = "Player Noclip",
	CurrentValue = false,
	Flag = "PlayerNoclip",
	Callback = function(Value)
		setPlayerNoclip(Value)
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = Value and "Player Noclip ON" or "Player Noclip OFF",
			Duration = 3
		})
	end
})
MainTab:CreateSection("Visuals")
MainTab:CreateToggle({
	Name = "ESP",
	CurrentValue = false,
	Flag = "ESP",
	Callback = function(Value)
		setESP(Value)
		Rayfield:Notify({
			Title = "apathy v2.3",
			Content = Value and "ESP ON" or "ESP OFF",
			Duration = 3
		})
	end
})
MainTab:CreateSection("Info")
MainTab:CreateParagraph({
	Title = "Controls",
	Content = "Slap / Ram Direction: choose Left->Right, Right->Left, Top->Down, Bottom->Up, Front/Back, Diagonals or Orbit.\nApproach Offset: distance for lining up the slap before impact.\nToggle Car Ram: sit in car → pick player & direction → press to start/stop."
})

-- ===================== EVENTS & CLEANUP =====================
local function refreshPlayerDropdown()
	local updated = getPlayerNamesList()
	if TargetDropdown and TargetDropdown.Refresh then
		pcall(function()
			TargetDropdown:Refresh(updated, true)
		end)
	end
	if selectedTargetName and not table.find(updated, selectedTargetName) then
		selectedTargetName = updated[1]
	end
end

Players.PlayerAdded:Connect(function(player)
	if espEnabled then
		createESP(player)
	end
	refreshPlayerDropdown()
end)

Players.PlayerRemoving:Connect(function(player)
	if espObjects[player] then
		local objs = espObjects[player]
		if objs.box then objs.box:Destroy() end
		if objs.name then objs.name:Destroy() end
		if objs.dist then objs.dist:Destroy() end
		espObjects[player] = nil
	end
	if selectedTargetName == player.Name then
		selectedTargetName = nil
		if ramActive then
			stopCarRam()
		end
	end
	refreshPlayerDropdown()
end)

LocalPlayer.CharacterRemoving:Connect(function()
	if ramActive then stopCarRam() end
	stopVehicleFly()
	if playerNoclip then setPlayerNoclip(false) end
	if carNoclip then setCarNoclip(false) end
	if globalVehicleNoclip then setGlobalVehicleNoclip(false) end
end)

Rayfield:Notify({
	Title = "apathy v2.3",
	Content = "loaded — directional slap ram ready",
	Duration = 4
})
Rayfield:LoadConfiguration()
