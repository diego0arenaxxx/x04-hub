-- =============================================================
-- x04 suite v0.2.1 — módulo: visuals/shotsound
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local ShotHook = __import("combat/shothook")

local cfg, unsub, holder

local PRESETS = {
	["Suave"] = "rbxassetid://9114665952",
	["Seco"] = "rbxassetid://5801257793",
	["Metálico"] = "rbxassetid://9120386436",
}

return Features.add({
	id = "shotsound", page = "visuals", section = "Audio", name = "Sonido de disparo",
	desc = "Reproduce un sonido local al disparar",
	settings = {
		{ key = "preset", type = "choice", name = "Sonido", options = { "Suave", "Seco", "Metálico" }, default = "Seco" },
		{ key = "volume", type = "slider", name = "Volumen", min = 0.1, max = 1, step = 0.05, default = 0.5 },
	},
	start = function(c)
		cfg = c
		holder = U.new("Folder", { Name = "x04Shots" }, game:GetService("SoundService"))
		unsub = ShotHook.on(function(_, _, m)
			if m ~= "FireServer" or not cfg.enabled then return end
			local id = PRESETS[cfg.preset] or PRESETS.Seco
			local s = Instance.new("Sound")
			s.SoundId, s.Volume, s.Parent = id, cfg.volume, holder
			s:Play()
			task.delay(3, function() if s then s:Destroy() end end)
		end)
	end,
	stop = function()
		if unsub then unsub(); unsub = nil end
		if holder then holder:Destroy(); holder = nil end
	end,
})
