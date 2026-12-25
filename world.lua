--!strict
return function(ctx: any)
	local Players: Players = ctx.Players
	local Lighting: Lighting = ctx.Lighting
	local RunService: RunService = ctx.RunService
	local UserInputService: UserInputService = ctx.UserInputService
	local State = ctx.State
	local H = ctx.Helpers

	local mounted = false
	local stepConn: RBXScriptConnection? = nil
	local lookConn: RBXScriptConnection? = nil
	local idledConn: RBXScriptConnection? = nil
	local mouseConn: RBXScriptConnection? = nil

	local backup = {
		clockTime = Lighting.ClockTime,
		fogEnd = Lighting.FogEnd,
		fogStart = Lighting.FogStart,
		globalShadows = Lighting.GlobalShadows,
		brightness = Lighting.Brightness,
	}
	local weatherApplied = false
	local lowGfxApplied = false
	local savedMats: { [BasePart]: Enum.Material } = {}
	local savedCharCollide: { [BasePart]: boolean } = {}
	local noCollideActive = false
	local freecamActive = false
	local freecamCFrame = CFrame.new()
	local freecamYaw = 0
	local freecamPitch = 0
	local savedWalkSpeed = 16
	local frozenClockTime: number? = nil
	local lastFakeLag = 0
	local lastAutoLoot = 0
	local lastFriendGuard = 0
	local warpPart: Part? = nil

	local function setFreecam(enable: boolean)
		if enable == freecamActive then return end
		freecamActive = enable
		ctx.SetFreecamActive(enable)
		local cam = workspace.CurrentCamera
		local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if enable then
			if cam then
				freecamCFrame = cam.CFrame
				local _, y, p = freecamCFrame:ToEulerAnglesYXZ()
				freecamYaw = y; freecamPitch = p
				cam.CameraType = Enum.CameraType.Scriptable
			end
			if hum then savedWalkSpeed = hum.WalkSpeed; hum.WalkSpeed = 0 end
		else
			if cam then cam.CameraType = Enum.CameraType.Custom end
			if hum then hum.WalkSpeed = savedWalkSpeed end
		end
	end

	local function setCharNoCollide(enable: boolean)
		local char = Players.LocalPlayer.Character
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
			for part, oldVal in pairs(savedCharCollide) do
				if part and part.Parent then part.CanCollide = (oldVal == true) end
			end
			table.clear(savedCharCollide)
		end
	end

	local function applyWeather(enable: boolean)
		if enable and not weatherApplied then
			weatherApplied = true
			local col = H.getColor3("4/0/CHANGE WEATHER", Color3.fromRGB(145, 175, 225))
			Lighting.Ambient = col; Lighting.OutdoorAmbient = col:Lerp(Color3.new(1, 1, 1), 0.35)
			Lighting.Brightness = 2.4; Lighting.GlobalShadows = false
		elseif not enable and weatherApplied then
			weatherApplied = false; Lighting.GlobalShadows = backup.globalShadows; Lighting.Brightness = backup.brightness
		end
	end

	local function applyLowGfx(enable: boolean)
		if enable and not lowGfxApplied then
			lowGfxApplied = true; Lighting.GlobalShadows = false
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("BasePart") and d.Material ~= Enum.Material.SmoothPlastic then
					savedMats[d] = d.Material; d.Material = Enum.Material.SmoothPlastic
				elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then
					(d :: any).Enabled = false
				end
			end
		elseif not enable and lowGfxApplied then
			lowGfxApplied = false; Lighting.GlobalShadows = backup.globalShadows
			for part, mat in pairs(savedMats) do if part and part.Parent then part.Material = mat end end
			table.clear(savedMats)
		end
	end

	local function teleportToWaypoint()
		local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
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
	end

	local function Mount()
		if mounted then return end
		mounted = true
		local lp = Players.LocalPlayer
		local mouse = lp:GetMouse()

		idledConn = lp.Idled:Connect(function()
			local cam = workspace.CurrentCamera
			if H.isOn("4/0/ANTI AFK") and cam then cam.CFrame = cam.CFrame * CFrame.Angles(0, 0.001, 0) end
		end)
		lookConn = UserInputService.InputChanged:Connect(function(i: InputObject)
			if freecamActive and i.UserInputType == Enum.UserInputType.MouseMovement then
				freecamYaw -= i.Delta.X * 0.004
				freecamPitch = math.clamp(freecamPitch - i.Delta.Y * 0.004, -1.45, 1.45)
			end
		end)
		mouseConn = mouse.Button1Down:Connect(function()
			if H.isOn("4/0/CLICK WARP") and warpPart and warpPart.Transparency < 1 then
				local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp then hrp.CFrame = CFrame.new(warpPart.Position + Vector3.new(0, 2, 0)) end
			end
		end)

		stepConn = RunService.RenderStepped:Connect(function(dt: number)
			local cam = workspace.CurrentCamera
			if not cam then return end

			local fcOn = H.isOn("4/0/FREE CAMERA")
			setFreecam(fcOn)
			if fcOn then
				local move = Vector3.zero
				local rot = CFrame.Angles(0, freecamYaw, 0) * CFrame.Angles(freecamPitch, 0, 0)
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rot.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rot.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rot.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rot.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
				freecamCFrame = CFrame.new(freecamCFrame.Position + move * math.max(15, H.getAmt("4/0/FREE CAMERA", 65)) * dt) * rot
				cam.CFrame = freecamCFrame
			end

			setCharNoCollide(H.isOn("4/0/NO COLLISION") or H.isOn("4/0/NO CLIP"))
			applyWeather(H.isOn("4/0/CHANGE WEATHER"))
			applyLowGfx(H.isOn("4/0/LOW GRAPHICS"))

			if H.isOn("4/0/NO FOG") then
				Lighting.FogEnd = 1e6; Lighting.FogStart = 1e6
				for _, d in ipairs(Lighting:GetChildren()) do if d:IsA("Atmosphere") then (d :: any).Density = 0 end end
			end
			if H.isOn("4/0/CHANGE TIME") then
				local v = State.Values["4/0/CHANGE TIME"]
				Lighting.ClockTime = if v and v.amount > 0 then (v.amount % 24) else 14
			end
			if H.isOn("4/0/FREEZE TIME") then
				if frozenClockTime == nil then frozenClockTime = Lighting.ClockTime end
				Lighting.ClockTime = frozenClockTime
			else
				frozenClockTime = nil
			end
			if H.isOn("4/0/DISABLE IDLE CAMERA") then pcall(function() lp.CameraMode = Enum.CameraMode.Classic end) end
			if H.isOn("4/0/TELEPORT TO WAYPOINT") then State.Values["4/0/TELEPORT TO WAYPOINT"].on = false; teleportToWaypoint() end

			if H.isOn("4/0/FAKE LAGS") and os.clock() - lastFakeLag >= 0.65 then
				lastFakeLag = os.clock()
				local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp then hrp.Anchored = true; task.delay(0.12, function() if hrp and hrp.Parent then hrp.Anchored = false end end) end
			end
			if H.isOn("4/0/NO FRIEND DAMAGE") and os.clock() - lastFriendGuard >= 0.4 then
				lastFriendGuard = os.clock()
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= lp and H.isFriendTarget(plr) and plr.Character then plr.Character:SetAttribute("Friendly", true) end
				end
			end
			if H.isOn("4/0/AUTO LOOT") and os.clock() - lastAutoLoot >= 0.5 then
				lastAutoLoot = os.clock()
				local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp then
					for _, d in ipairs(workspace:GetDescendants()) do
						if d:IsA("ProximityPrompt") and d.Enabled and d.Parent and d.Parent:IsA("BasePart") then
							if (d.Parent.Position - hrp.Position).Magnitude <= d.MaxActivationDistance + 8 then
								pcall(function() (fireproximityprompt :: any)(d) end)
							end
						end
					end
				end
			end

			local cwOn = H.isOn("4/0/CLICK WARP")
			if cwOn and not warpPart then
				local p = Instance.new("Part")
				p.Size = Vector3.new(2.5, 1.5, 3.5); p.CanCollide = false; p.Anchored = true; p.Transparency = 0.7; p.Color = Color3.fromRGB(64, 132, 255); p.Material = Enum.Material.Neon; p.Parent = workspace
				warpPart = p
			elseif warpPart then
				warpPart.Transparency = if cwOn then 0.7 else 1
			end
			if cwOn and warpPart then
				local r = mouse.UnitRay
				local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
				local fList: { Instance } = { warpPart }
				if lp.Character then table.insert(fList, lp.Character) end
				params.FilterDescendantsInstances = fList
				local hit = workspace:Raycast(r.Origin, r.Direction * 1000, params)
				if hit then warpPart.Position = hit.Position + Vector3.new(0, warpPart.Size.Y * 0.5, 0); warpPart.Transparency = 0.7 else warpPart.Transparency = 1 end
			end
		end)
	end

	local function Unmount()
		mounted = false
		if stepConn then stepConn:Disconnect(); stepConn = nil end
		if lookConn then lookConn:Disconnect(); lookConn = nil end
		if idledConn then idledConn:Disconnect(); idledConn = nil end
		if mouseConn then mouseConn:Disconnect(); mouseConn = nil end
		setFreecam(false); setCharNoCollide(false); applyWeather(false); applyLowGfx(false)
		Lighting.FogEnd = backup.fogEnd; Lighting.FogStart = backup.fogStart; Lighting.ClockTime = backup.clockTime
		if warpPart then warpPart:Destroy(); warpPart = nil end
	end

	return { Mount = Mount, Unmount = Unmount }
end
