local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, noClip, savedJump

local function restoreNoclip()
	if not U.myChar() then return end
	for _, p in ipairs(U.myChar():GetDescendants()) do
		if p:IsA("BasePart") then p.CanCollide = true end
	end
end

return Features.add({
	id = "player", page = "misc", section = "Personaje", name = "Movimiento",
	settings = {
		{ key = "speed", type = "toggle", name = "Velocidad personalizada", default = true },
		{ key = "speedVal", type = "slider", name = "WalkSpeed", min = 16, max = 300, step = 2, default = 45 },
		{ key = "jump", type = "toggle", name = "Salto personalizado", default = true },
		{ key = "jumpVal", type = "slider", name = "JumpPower", min = 50, max = 400, step = 5, default = 90 },
		{ key = "infjump", type = "toggle", name = "Salto infinito", default = true },
		{ key = "noclip", type = "toggle", name = "Noclip" },
		{ key = "antiafk", type = "toggle", name = "Anti-AFK", default = true },
	},
	start = function(c)
		cfg = c
		local hum0 = U.myHum()
		if hum0 and not savedJump then
			savedJump = { hum0.JumpPower, hum0.UseJumpPower }
		end
		noClip = U.UIS.InputBegan:Connect(function(i)
			if cfg.infjump and i.KeyCode == Enum.KeyCode.Space then
				local hum = U.myHum()
				if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
			end
		end)
		Scheduler.heartbeat("player", function()
			local hum = U.myHum()
			if not hum then return end
			hum.WalkSpeed = cfg.speed and cfg.speedVal or 16
			if cfg.jump then
				pcall(function() hum.UseJumpPower = true end)
				hum.JumpPower = cfg.jumpVal
			end
			if cfg.noclip and U.myChar() then
				for _, p in ipairs(U.myChar():GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end
			if cfg.antiafk then
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.zero)
			end
		end, 70)
	end,
	stop = function()
		if noClip then noClip:Disconnect(); noClip = nil end
		restoreNoclip()
		Scheduler.remove("player")
		local hum = U.myHum()
		if hum then
			hum.WalkSpeed = 16
			if savedJump then
				pcall(function() hum.UseJumpPower = savedJump[2] end)
				hum.JumpPower = savedJump[1]
			end
		end
	end,
})