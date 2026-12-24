-- =============================================================
-- x04 suite v0.2.1 — módulo: misc/privacy
-- FIXES v0.2.1:
--  1) Si el objetivo de espectador desaparecía (sale del juego /
--     respawnea), la cámara quedaba trabada en Scriptable para siempre.
--     Ahora se libera siempre que haya un espectateTarget activo sin
--     objetivo válido.
--  2) Tras un respawn el Humanoid nuevo no estaba en `saved` y al
--     desactivar "Anónimo" se quedaba sin nombre para siempre. Ahora
--     se restaura a Viewer cualquier humanoid que hayamos puesto en None.
--  3) Guard de workspace.CurrentCamera (puede ser nil un instante).
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local State = __import("core/state")
local Controls = __import("ui/controls")

local cfg, saved, conn

local function restore()
	if saved then
		pcall(function() saved.hum.DisplayDistanceType = saved.dist end)
		if saved.gui then pcall(function() saved.gui.Enabled = true end) end
	end
	saved = nil
end

return Features.add({
	id = "privacy", page = "misc", section = "Privacidad", name = "Privacidad",
	desc = "Nombre oculto y espectador",
	settings = {
		{ key = "anon", type = "toggle", name = "Anónimo" },
		{ key = "spectate", type = "toggle", name = "Espectar" },
		{ key = "target", type = "choice", name = "Objetivo", options = { "Ninguno" }, default = "Ninguno" },
		{ type = "button", name = "Actualizar jugadores", onClick = function()
			local list = { "Ninguno" }
			for _, p in ipairs(U.Players:GetPlayers()) do
				if p ~= U.LP then table.insert(list, p.Name) end
			end
			for _, c in ipairs(Controls.registry.privacy or {}) do
				if c.SetOptions then pcall(c.SetOptions, list) end
			end
		end },
	},
	start = function(c)
		cfg = c
		local hum = U.myHum()
		if hum then saved = { hum = hum, dist = hum.DisplayDistanceType } end

		conn = U.Run.RenderStepped:Connect(function()
			local h = U.myHum()
			if cfg.anon and h then
				h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			elseif h and not cfg.anon then
				if saved and saved.hum == h then
					h.DisplayDistanceType = saved.dist
				elseif h.DisplayDistanceType == Enum.HumanoidDisplayDistanceType.None then
					-- FIX respawn: humanoid nuevo dejado en None por la feature
					h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
				end
			end

			local cam = workspace.CurrentCamera
			if not cam then return end
			local target
			for _, p in ipairs(U.Players:GetPlayers()) do
				if p.Name == cfg.target and p.Character then
					target = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
				end
			end
			if cfg.spectate and target then
				State.spectateTarget = target
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = CFrame.lookAt(target.Position + target.CFrame.LookVector * -8 + Vector3.new(0, 3, 0), target.Position)
			elseif State.spectateTarget then
				-- FIX: liberar la cámara aunque cfg.spectate siga en true
				State.spectateTarget = nil
				cam.CameraType = Enum.CameraType.Custom
			end
		end)
	end,
	stop = function()
		if conn then conn:Disconnect(); conn = nil end
		restore()
		if workspace.CurrentCamera then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
		State.spectateTarget = nil
	end,
})
