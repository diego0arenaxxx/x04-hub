-- =============================================================
-- x04 suite v0.2.1 — módulo: vehicle/handling
-- FIX v0.2.1: si el asiento no tenía CustomPhysicalProperties al
-- sentarse (saved == nil), al salir no se restauraba nada y el coche
-- quedaba con las propiedades modificadas para siempre. Ahora la
-- restauración asigna `saved` tal cual (nil = vuelve al default).
-- =============================================================
local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, seat, saved, lastJump

local function seatNow()
	local hum = U.myHum()
	return hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") and hum.SeatPart or nil
end

local function restoreSeat()
	if seat then
		pcall(function() seat.CustomPhysicalProperties = saved end)
	end
end

return Features.add({
	id = "handling", page = "vehicle", section = "Conducción", name = "Handling",
	desc = "Agarre, derrape y salto del vehículo",
	settings = {
		{ key = "grip", type = "slider", name = "Agarre", min = 0, max = 100, step = 5, default = 60 },
		{ key = "slip", type = "toggle", name = "Derrape (slip)" },
		{ key = "slipVal", type = "slider", name = "Deslizamiento", min = 0, max = 100, step = 5, default = 85 },
		{ key = "jump", type = "toggle", name = "Salto de coche" },
		{ key = "jumpKey", type = "keybind", name = "Tecla salto", default = "Space" },
		{ key = "jumpPower", type = "slider", name = "Fuerza", min = 20, max = 200, step = 5, default = 70 },
	},
	start = function(c)
		cfg = c
		Scheduler.heartbeat("handling", function()
			local s = seatNow()
			if s ~= seat then
				restoreSeat()
				seat, saved = s, nil
				if s then
					saved = s.CustomPhysicalProperties
					local grip = cfg.slip and cfg.slipVal or cfg.grip
					local ok = pcall(function()
						s.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 1, 1 + grip / 20)
					end)
					if not ok then pcall(function() s.CustomPhysicalProperties = nil end) end
				end
			end
			if not seat then return end

			if cfg.jump and U.UIS:IsKeyDown(Enum.KeyCode[cfg.jumpKey] or Enum.KeyCode.Space) then
				if os.clock() - (lastJump or 0) > 0.45 then
					lastJump = os.clock()
					local root = seat.AssemblyRootPart
					if root then
						root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + Vector3.new(0, cfg.jumpPower, 0)
					end
				end
			end
		end, 45)
	end,
	stop = function()
		Scheduler.remove("handling")
		restoreSeat()
		seat, saved = nil, nil
	end,
})
