--!strict
return function(ctx: any)
	local Players: Players = ctx.Players
	local RunService: RunService = ctx.RunService
	local UserInputService: UserInputService = ctx.UserInputService
	local State = ctx.State
	local H = ctx.Helpers

	local mounted = false
	local hbConn: RBXScriptConnection? = nil
	local lastRegen = 0
	local flyActive = false
	local flyBodyVel: BodyVelocity? = nil

	local function stopFly()
		flyActive = false
		if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
		local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = false end
	end

	local function startFly()
		if flyActive then return end
		local char = Players.LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		flyActive = true; hum.PlatformStand = true
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Velocity = Vector3.zero; bv.Parent = hrp
		flyBodyVel = bv
	end

	local function Mount()
		if mounted then return end
		mounted = true
		hbConn = RunService.Heartbeat:Connect(function()
			local lp = Players.LocalPlayer
			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			local cam = workspace.CurrentCamera

			if H.isOn("2/0/SUICIDE") then
				State.Values["2/0/SUICIDE"].on = false
				if hum then hum.Health = 0 end
			end
			if hum then
				if H.isOn("2/0/NO RAGDOLL") then
					hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
					hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
				end
				if H.isOn("2/0/NO FALL") and hrp and hum:GetState() == Enum.HumanoidStateType.Freefall then
					if hrp.AssemblyLinearVelocity.Y < -60 then
						hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -15, hrp.AssemblyLinearVelocity.Z)
					end
				end
				if H.isOn("2/0/REGENERATE HEALTH") and os.clock() - lastRegen >= 0.5 and hum.Health > 0 and hum.Health < hum.MaxHealth then
					lastRegen = os.clock()
					hum.Health = math.min(hum.MaxHealth, hum.Health + 2)
				end
				if H.isOn("2/0/UNLIMITED STAMINA") then
					lp:SetAttribute("Stamina", 100)
				end
				if H.isOn("2/0/FREEZE POSITION") and hrp then
					hrp.Anchored = true
				elseif hrp and hrp.Anchored and not H.isOn("4/0/FAKE LAGS") then
					hrp.Anchored = false
				end
				if H.isOn("2/0/SUPER JUMP") then
					hum.UseJumpPower = true
					hum.JumpPower = math.max(hum.JumpPower, 95)
				end
			end

			if H.isOn("2/0/GODMODE") and hum then
				hum.MaxHealth = math.max(hum.MaxHealth, 1e6)
				hum.Health = hum.MaxHealth
			end

			if cam and H.isOn("4/0/NO CLIP") then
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
			elseif flyActive then
				stopFly()
			end
		end)
	end

	local function Unmount()
		mounted = false
		if hbConn then hbConn:Disconnect(); hbConn = nil end
		stopFly()
	end

	return { Mount = Mount, Unmount = Unmount }
end
