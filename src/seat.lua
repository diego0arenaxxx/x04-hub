local U = __import("core/util")
local Features = __import("core/features")

local function nearest()
	local me = U.myRoot()
	if not me then return nil end
	local params = OverlapParams.new()
	pcall(function() params.FilterType = Enum.RaycastFilterType.Exclude end)
	if params.FilterType ~= Enum.RaycastFilterType.Exclude then
		pcall(function() params.FilterType = Enum.RaycastFilterType.Blacklist end)
	end
	params.FilterDescendantsInstances = { U.myChar() }
	local best, bestD
	for _, d in ipairs(workspace:GetPartBoundsInRadius(me.Position, 300, params)) do
		if d:IsA("VehicleSeat") and not d.Occupant then
			local dist = (d.Position - me.Position).Magnitude
			if dist < (bestD or math.huge) then best, bestD = d, dist end
		end
	end
	return best
end

return Features.add({
	id = "vseat", page = "vehicle", section = "Asiento", name = "Atajos de asiento",
	toggle = false,
	settings = {
		{ type = "button", name = "Sentarme en el vehículo más cercano", onClick = function()
			local s = nearest()
			local hum = U.myHum()
			if s and hum then s:Sit(hum) end
		end },
		{ type = "button", name = "Bajarme", onClick = function()
			local hum = U.myHum()
			if hum then hum.Sit = false; hum.Jump = true end
		end },
		{ type = "button", name = "Traer mi vehículo", onClick = function()
			local hum = U.myHum()
			local s = hum and hum.SeatPart
			local me = U.myRoot()
			if s and me and s:IsA("VehicleSeat") then
				local root = s.AssemblyRootPart or s
				root.CFrame = me.CFrame * CFrame.new(0, 3, -12)
			end
		end },
	},
})
