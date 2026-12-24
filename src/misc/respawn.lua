-- =============================================================
-- x04 suite v0.2.1 — módulo: misc/respawn
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, firedAt = nil, nil
local KEYWORDS = { "respawn", "revive", "respawnchar", "spawn" }

local function match(n)
	n = n:lower()
	for _, k in ipairs(KEYWORDS) do
		if n:find(k, 1, true) then return true end
	end
	return false
end

local function knocked(hum)
	if not hum then return false end
	if hum.Health <= 0 then return true end
	if hum.PlatformStand then return true end
	for _, a in ipairs({ "Knocked", "Downed", "IsKnocked", "Dead" }) do
		local ok, v = pcall(function() return U.LP:GetAttribute(a) end)
		if ok and v == true then return true end
	end
	return false
end

local function fireRemotes()
	local char = U.myChar()
	local sources = { U.LP:FindFirstChildOfClass("PlayerGui"), char }
	for _, src in ipairs(sources) do
		if src then
			for _, d in ipairs(src:GetDescendants()) do
				if d:IsA("RemoteEvent") and match(d.Name) then pcall(function() d:FireServer() end) end
				if d:IsA("RemoteFunction") and match(d.Name) then pcall(function() d:InvokeServer() end) end
			end
		end
	end
end

return Features.add({
	id = "respawn", page = "misc", section = "Personaje", name = "Auto respawn",
	desc = "Vuelve a pie al quedar knocked",
	settings = {
		{ key = "delay", type = "slider", name = "Espera", min = 0.2, max = 6, step = 0.2, suffix = "s", default = 1.5 },
		{ key = "mode", type = "choice", name = "Método", options = { "Remotos", "LoadCharacter", "Ambos" }, default = "Ambos" },
	},
	start = function(c)
		cfg = c
		Scheduler.heartbeat("respawn", function()
			local hum = U.myHum()
			if not knocked(hum) then
				firedAt = nil
				return
			end
			if firedAt then return end
			firedAt = os.clock()
			task.delay(cfg.delay, function()
				if not cfg or not cfg.enabled then return end
				if cfg.mode ~= "LoadCharacter" then fireRemotes() end
				if cfg.mode ~= "Remotos" then pcall(function() U.LP:LoadCharacter() end) end
				firedAt = nil
			end)
		end, 120)
	end,
	stop = function()
		Scheduler.remove("respawn")
		firedAt = nil
	end,
})
