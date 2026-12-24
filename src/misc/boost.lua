-- =============================================================
-- x04 suite v0.2.1 — módulo: misc/boost
-- FIXES v0.2.1:
--  1) stop() reactivaba TODOS los PostEffect/Atmosphere del juego,
--     incluyendo los que el propio juego tenía desactivados antes.
--     Ahora solo se reactivan los que esta feature apagó.
--  2) Se guarda y restaura el valor real de QualityLevel (antes se
--     forzaba Level07, que puede no ser el nivel original) y el agua.
-- =============================================================
local Features = __import("core/features")

local saved, disabled, savedQL, savedWater

return Features.add({
	id = "boost", page = "misc", section = "Rendimiento", name = "FPS Boost",
	desc = "Baja la carga visual del motor",
	settings = {
		{ key = "shadows", type = "toggle", name = "Sin sombras", default = true },
		{ key = "post", type = "toggle", name = "Sin post-proceso", default = true },
		{ key = "water", type = "toggle", name = "Agua quieta", default = true },
	},
	start = function()
		local light = game:GetService("Lighting")
		saved = { light.GlobalShadows, light.EnvironmentDiffuseScale, light.EnvironmentSpecularScale }
		disabled = {}
		if Features.byId.boost.cfg.shadows then light.GlobalShadows = false end
		if Features.byId.boost.cfg.post then
			light.EnvironmentDiffuseScale, light.EnvironmentSpecularScale = 0, 0
			for _, c in ipairs(light:GetChildren()) do
				if (c:IsA("PostEffect") or c:IsA("Atmosphere")) and c.Enabled then
					c.Enabled = false
					table.insert(disabled, c)
				end
			end
		end
		if Features.byId.boost.cfg.water and workspace:FindFirstChildOfClass("Terrain") then
			pcall(function()
				local t = workspace:FindFirstChildOfClass("Terrain")
				savedWater = { t.WaterWaveSize, t.WaterWaveSpeed }
				t.WaterWaveSize, t.WaterWaveSpeed = 0, 0
			end)
		end
		local ok, q = pcall(function() return settings().Rendering.QualityLevel end)
		if ok then savedQL = q end
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	end,
	stop = function()
		if saved then
			local light = game:GetService("Lighting")
			light.GlobalShadows, light.EnvironmentDiffuseScale, light.EnvironmentSpecularScale = table.unpack(saved)
			saved = nil
		end
		for _, c in ipairs(disabled or {}) do
			pcall(function() c.Enabled = true end)
		end
		disabled = nil
		if savedWater then
			pcall(function()
				local t = workspace:FindFirstChildOfClass("Terrain")
				if t then t.WaterWaveSize, t.WaterWaveSpeed = table.unpack(savedWater) end
			end)
			savedWater = nil
		end
		if savedQL then
			pcall(function() settings().Rendering.QualityLevel = savedQL end)
			savedQL = nil
		end
	end,
})
