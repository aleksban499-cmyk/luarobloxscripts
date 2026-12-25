--!strict
return function(ctx: any)
	local Players: Players = ctx.Players
	local RunService: RunService = ctx.RunService
	local H = ctx.Helpers

	local mounted = false
	local hbConn: RBXScriptConnection? = nil

	local function applyWeaponMods()
		local char = Players.LocalPlayer.Character
		if not char then return end
		local noReload = H.isOn("5/0/NO RELOAD")
		local infAmmo = H.isOn("5/0/INFINITY AMMO")
		local infClip = H.isOn("5/0/INFINITY CLIP AMMO")
		local noRecoil = H.isOn("5/0/NO RECOIL")
		local noSpread = H.isOn("5/0/NO SPREAD")

		for _, tool in ipairs(char:GetChildren()) do
			if not tool:IsA("Tool") then continue end
			if noReload then tool:SetAttribute("ReloadTime", 0) end
			if infAmmo then tool:SetAttribute("Ammo", 999); tool:SetAttribute("ReserveAmmo", 9999) end
			if infClip then tool:SetAttribute("ClipSize", 999); tool:SetAttribute("MagSize", 999) end
			if noRecoil then tool:SetAttribute("Recoil", 0); tool:SetAttribute("RecoilKick", 0) end
			if noSpread then tool:SetAttribute("Spread", 0); tool:SetAttribute("MaxSpread", 0) end

			for _, v in ipairs(tool:GetDescendants()) do
				if v:IsA("IntValue") or v:IsA("NumberValue") then
					local n = string.lower(v.Name)
					if infAmmo and (string.find(n, "ammo", 1, true) or string.find(n, "reserve", 1, true)) then
						v.Value = 999
					elseif infClip and (string.find(n, "clip", 1, true) or string.find(n, "mag", 1, true)) then
						v.Value = 999
					elseif noRecoil and string.find(n, "recoil", 1, true) then
						v.Value = 0
					elseif noSpread and string.find(n, "spread", 1, true) then
						v.Value = 0
					end
				end
			end
		end
	end

	local function Mount()
		if mounted then return end
		mounted = true
		hbConn = RunService.Heartbeat:Connect(applyWeaponMods)
	end

	local function Unmount()
		mounted = false
		if hbConn then hbConn:Disconnect(); hbConn = nil end
	end

	return { Mount = Mount, Unmount = Unmount }
end
