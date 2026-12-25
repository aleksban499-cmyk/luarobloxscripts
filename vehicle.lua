--!strict
return function(ctx: any)
	local Players: Players = ctx.Players
	local RunService: RunService = ctx.RunService
	local UserInputService: UserInputService = ctx.UserInputService
	local State = ctx.State
	local H = ctx.Helpers

	local mounted = false
	local vehConn: RBXScriptConnection? = nil
	local vehFlyBV: BodyVelocity? = nil
	local vehFlyBG: BodyGyro? = nil
	local vehFlyRoot: BasePart? = nil
	local savedOwnCarCollide: { [BasePart]: boolean } = {}
	local savedGlobalCarCollide: { [BasePart]: boolean } = {}
	local globalCarNoclipActive = false
	local globalCarConn: RBXScriptConnection? = nil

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
		local bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e9, 1e9, 1e9); bv.P = 10000; bv.Velocity = Vector3.zero; bv.Parent = root
		local bg = Instance.new("BodyGyro"); bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9); bg.P = 1e5; bg.D = 500; bg.Parent = root
		vehFlyBV = bv; vehFlyBG = bg
	end

	local function getVehicleRoot(): (BasePart?, Model?)
		local char = Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or not hum.Sit then return nil, nil end
		local seatInst = hum.SeatPart
		if not seatInst or not seatInst:IsA("BasePart") then return nil, nil end
		local seat = seatInst :: BasePart
		local model = seat:FindFirstAncestorOfClass("Model")
		if model then
			return model.PrimaryPart or (model:FindFirstChild("HumanoidRootPart") :: BasePart?) or seat, model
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

	local function setOwnCarNoclip(model: Model?, enable: boolean)
		if enable and model then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					local part = d :: BasePart
					if savedOwnCarCollide[part] == nil then savedOwnCarCollide[part] = part.CanCollide end
					part.CanCollide = false
				end
			end
		elseif next(savedOwnCarCollide) ~= nil then
			for part, oldVal in pairs(savedOwnCarCollide) do
				if part and part.Parent then part.CanCollide = (oldVal == true) end
			end
			table.clear(savedOwnCarCollide)
		end
	end

	local function setGlobalCarNoclip(enable: boolean)
		if enable and not globalCarNoclipActive then
			globalCarNoclipActive = true
			for _, inst in ipairs(workspace:GetDescendants()) do
				if inst:IsA("BasePart") and isVehicleModel(inst:FindFirstAncestorOfClass("Model")) then
					local p = inst :: BasePart
					if savedGlobalCarCollide[p] == nil then savedGlobalCarCollide[p] = p.CanCollide end
					p.CanCollide = false
				end
			end
			globalCarConn = workspace.DescendantAdded:Connect(function(desc)
				if not globalCarNoclipActive or not desc:IsA("BasePart") then return end
				local p = desc :: BasePart
				if isVehicleModel(p:FindFirstAncestorOfClass("Model")) then
					if savedGlobalCarCollide[p] == nil then savedGlobalCarCollide[p] = p.CanCollide end
					p.CanCollide = false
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
			if plr == Players.LocalPlayer or H.isFriendTarget(plr) then continue end
			local char = plr.Character; local hum = char and char:FindFirstChildOfClass("Humanoid"); local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if hrp and hum and hum.Health > 0 then
				local d = (hrp.Position - fromPos).Magnitude
				if d < bestDist then bestDist = d; best = hrp end
			end
		end
		return best
	end

	local function Mount()
		if mounted then return end
		mounted = true
		vehConn = RunService.Heartbeat:Connect(function()
			setGlobalCarNoclip(H.isOn("3/0/CRASH"))
			local root, vehicle = getVehicleRoot()
			if not root then stopVehFly(); setOwnCarNoclip(nil, false); return end

			setOwnCarNoclip(vehicle, H.isOn("3/0/NO DIRT"))
			if H.isOn("3/0/ENABLE ENGINE") and vehicle then
				local vSeat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
				if vSeat then vSeat:SetAttribute("EngineRunning", true) end
			end
			if H.isOn("3/0/GODMODE") and vehicle then
				for _, d in ipairs(vehicle:GetDescendants()) do
					if d:IsA("BasePart") then (d :: BasePart).AssemblyAngularVelocity = Vector3.zero end
				end
			end
			if H.isOn("3/0/SLAPPER") then
				stopVehFly()
				local target = findNearestRamTarget(root.Position)
				if target then
					local dir = (target.Position + target.AssemblyLinearVelocity * 0.12) - root.Position
					root.AssemblyAngularVelocity = Vector3.zero
					root.AssemblyLinearVelocity = if dir.Magnitude > 0.05 then dir.Unit * math.max(180, H.getAmt("3/0/SLAPPER", 260)) else Vector3.zero
				end
				return
			end

			local cam = workspace.CurrentCamera
			if H.isOn("3/0/FLY") and cam then
				ensureVehFly(root)
				local look = cam.CFrame.LookVector
				local forward = Vector3.new(look.X, 0, look.Z)
				forward = if forward.Magnitude > 0.001 then forward.Unit else Vector3.new(0, 0, -1)
				local move = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += forward end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= forward end
				if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
				if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
				if vehFlyBV then vehFlyBV.Velocity = if move.Magnitude > 0 then move.Unit * math.max(60, H.getAmt("3/0/FLY", 120)) else Vector3.zero end
				if vehFlyBG then vehFlyBG.CFrame = CFrame.new(root.Position) end
				root.AssemblyAngularVelocity = Vector3.zero
			else
				stopVehFly()
			end

			if H.isOn("3/0/SPEEDHACK") then
				local vel = root.AssemblyLinearVelocity
				if UserInputService:IsKeyDown(Enum.KeyCode.W) and Vector3.new(vel.X, 0, vel.Z).Magnitude > 0.5 and Vector3.new(vel.X, 0, vel.Z).Magnitude < 220 then
					root.AssemblyLinearVelocity = vel * Vector3.new(1.05, 1, 1.05)
				end
			end
			if H.isOn("3/0/INSTANT SPEED") and cam then
				local dir = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
				if dir.Magnitude > 0.01 and UserInputService:IsKeyDown(Enum.KeyCode.W) then
					root.AssemblyLinearVelocity = dir.Unit * math.max(110, H.getAmt("3/0/INSTANT SPEED", 160))
				end
			end
			if H.isOn("3/0/CARSHOT") and cam then
				State.Values["3/0/CARSHOT"].on = false
				root.AssemblyLinearVelocity = cam.CFrame.LookVector.Unit * 240
			end
			if H.isOn("3/0/STOP") then
				State.Values["3/0/STOP"].on = false
				root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
			end
			if H.isOn("3/0/FLIP") and vehicle then
				State.Values["3/0/FLIP"].on = false
				vehicle:PivotTo(CFrame.new(vehicle:GetPivot().Position + Vector3.new(0, 3, 0)))
				root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
			end
			if H.isOn("3/0/REPAIR") and vehicle then
				State.Values["3/0/REPAIR"].on = false
				vehicle:SetAttribute("Health", 1000)
			end
			if H.isOn("3/0/UPGRADE") and vehicle then
				State.Values["3/0/UPGRADE"].on = false
				local vSeat = vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
				if vSeat then vSeat.MaxSpeed = math.max(vSeat.MaxSpeed, 180); vSeat.Torque = math.max(vSeat.Torque, 50000) end
			end
		end)
	end

	local function Unmount()
		mounted = false
		if vehConn then vehConn:Disconnect(); vehConn = nil end
		stopVehFly(); setOwnCarNoclip(nil, false); setGlobalCarNoclip(false)
	end

	return { Mount = Mount, Unmount = Unmount }
end
