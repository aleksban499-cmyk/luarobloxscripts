--!strict
return function(ctx: any)
	local Players: Players = ctx.Players
	local RunService: RunService = ctx.RunService
	local UserInputService: UserInputService = ctx.UserInputService
	local State = ctx.State
	local H = ctx.Helpers

	local mounted = false
	local renderConn: RBXScriptConnection? = nil
	local silentTargetPart: BasePart? = nil
	local lastTrigger = 0
	local hookInstalled = false

	local drw: any = (Drawing :: any)
	local circleVector: any = nil
	local circleSilent: any = nil

	local function ensureCircles()
		if not drw then return end
		pcall(function()
			if not circleVector then
				circleVector = drw.new("Circle")
				circleVector.Visible = false
				circleVector.Thickness = 2
				circleVector.Color = Color3.fromRGB(64, 132, 255)
				circleVector.Filled = false
				circleVector.NumSides = 64
			end
			if not circleSilent then
				circleSilent = drw.new("Circle")
				circleSilent.Visible = false
				circleSilent.Thickness = 2
				circleSilent.Color = Color3.fromRGB(255, 70, 95)
				circleSilent.Filled = false
				circleSilent.NumSides = 64
			end
		end)
	end

	local function installSilentHook()
		if hookInstalled then return end
		hookInstalled = true
		pcall(function()
			local hookFn = (hookmetamethod :: any)
			local getNamecall = (getnamecallmethod :: any)
			local checkCallerFn = (checkcaller :: any)
			if not hookFn or not getNamecall then return end

			local oldNamecall: any
			oldNamecall = hookFn(game, "__namecall", function(self: any, ...: any)
				local method = getNamecall()
				if mounted and H.isOn("0/1/master") and silentTargetPart and silentTargetPart.Parent and not (checkCallerFn and checkCallerFn()) then
					local chance = H.getAmt("0/1/CHANCE", 100)
					if math.random(1, 100) <= chance then
						if self == workspace and method == "Raycast" then
							local args = { ... }
							if typeof(args[1]) == "Vector3" then
								args[2] = (silentTargetPart.Position - args[1]).Unit * 1000
								return oldNamecall(self, table.unpack(args))
							end
						elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
							local args = { ... }
							if typeof(args[1]) == "Ray" then
								local o = args[1].Origin
								args[1] = Ray.new(o, (silentTargetPart.Position - o).Unit * 1000)
								return oldNamecall(self, table.unpack(args))
							end
						end
					end
				end
				return oldNamecall(self, ...)
			end)
		end)
	end

	local function Mount()
		if mounted then return end
		mounted = true
		ensureCircles()
		installSilentHook()

		local VirtualInput: any = nil
		pcall(function() VirtualInput = game:GetService("VirtualInputManager") end)

		renderConn = RunService.RenderStepped:Connect(function()
			local cam = workspace.CurrentCamera
			if not cam then return end
			local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)

			local vecOn = H.isOn("0/0/master")
			local vecRadius = H.getAmt("0/0/RADIUS", 150)
			local silOn = H.isOn("0/1/master")
			local silRadius = H.getAmt("0/1/RADIUS", 200)

			if circleVector then
				circleVector.Position = center
				circleVector.Visible = vecOn and H.isOn("0/0/DRAW RADIUS")
				circleVector.Radius = vecRadius
			end
			if circleSilent then
				circleSilent.Position = center
				circleSilent.Visible = silOn and H.isOn("0/1/DRAW RADIUS")
				circleSilent.Radius = silRadius
			end

			if silOn then
				local _, sPart = H.findBestTarget("0/1/", H.getAmt("0/1/BONES SETTINGS", 0), silRadius, H.getAmt("0/1/DISTANCE", 500))
				silentTargetPart = sPart
			else
				silentTargetPart = nil
			end

			if vecOn and not State.Binding and not ctx.IsFreecamActive() then
				local smoothX = H.getAmt("0/0/SMOOTH X-AXIS", 35)
				local _, vPart = H.findBestTarget("0/0/", H.getAmt("0/0/BONES SETTINGS", 0), vecRadius, H.getAmt("0/0/DISTANCE", 500))
				if vPart then
					local cur = cam.CFrame
					local goal = CFrame.lookAt(cur.Position, vPart.Position)
					local alpha = math.clamp(smoothX / 100, 0.05, 1)
					cam.CFrame = if alpha >= 0.99 then goal else cur:Lerp(goal, alpha)
				end
			end

			if H.isOn("0/2/master") and not State.Binding and VirtualInput and not UserInputService:GetFocusedTextBox() then
				local delaySec = H.getAmt("0/2/DELAY", 80) / 1000
				if os.clock() - lastTrigger >= delaySec then
					local ray = cam:ViewportPointToRay(center.X, center.Y)
					local params = RaycastParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					local fList: { Instance } = { cam }
					local lp = Players.LocalPlayer
					if lp.Character then table.insert(fList, lp.Character) end
					params.FilterDescendantsInstances = fList
					local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
					local model = hit and hit.Instance and hit.Instance:FindFirstAncestorOfClass("Model")
					local plr = model and Players:GetPlayerFromCharacter(model)
					local humHit = model and model:FindFirstChildOfClass("Humanoid")
					if model and humHit and not H.shouldIgnoreTarget("0/2/", plr, model, humHit) then
						lastTrigger = os.clock()
						VirtualInput:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 0)
						task.delay(0.02, function()
							pcall(function() VirtualInput:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 0) end)
						end)
					end
				end
			end
		end)
	end

	local function Unmount()
		mounted = false
		silentTargetPart = nil
		if renderConn then renderConn:Disconnect(); renderConn = nil end
		if circleVector then pcall(function() circleVector:Remove() end); circleVector = nil end
		if circleSilent then pcall(function() circleSilent:Remove() end); circleSilent = nil end
	end

	return { Mount = Mount, Unmount = Unmount }
end
