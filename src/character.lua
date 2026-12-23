local U = __import("core/util")
local Features = __import("core/features")
local Scheduler = __import("core/scheduler")

local cfg, trail, light, hue = nil, nil, nil, 0

local function body(part)
	return part:IsA("BasePart") and (part.Name == "Head" or part.Name:find("Torso") or part.Name:find("Arm") or part.Name:find("Leg"))
end

return Features.add({
	id = "skin", page = "skins", section = "Personaje", name = "Aspecto",
	settings = {
		{ key = "color", type = "color", name = "Color del cuerpo", default = Color3.fromRGB(90, 200, 255), onChanged = function() end },
		{ key = "rainbow", type = "toggle", name = "Arcoíris" },
		{ key = "neon", type = "toggle", name = "Material neón", default = true },
		{ key = "trail", type = "toggle", name = "Estela" },
		{ key = "glow", type = "toggle", name = "Brillo" },
		{ key = "size", type = "slider", name = "Escala", min = 0.5, max = 3, step = 0.1, default = 1 },
	},
	start = function(c)
		cfg = c
		Scheduler.heartbeat("skin", function()
			local char = U.myChar()
			if not char then return end
			hue = (hue + 0.006) % 1
			local col = cfg.rainbow and Color3.fromHSV(hue, 0.8, 1) or cfg.color
			for _, p in ipairs(char:GetDescendants()) do
				if body(p) then
					p.Color = col
					if cfg.neon then p.Material = Enum.Material.Neon end
				end
			end
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				if cfg.trail and not trail then
					local a0 = Instance.new("Attachment"); a0.Position = Vector3.new(0, 1, 0); a0.Parent = root
					local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(0, -1, 0); a1.Parent = root
					trail = Instance.new("Trail")
					trail.Attachment0, trail.Attachment1 = a0, a1
					trail.Lifetime = 0.5
					trail.Parent = root
				elseif not cfg.trail and trail then
					trail:Destroy(); trail = nil
				end
				if trail then trail.Color = ColorSequence.new(col) end
				if cfg.glow and not light then
					light = Instance.new("PointLight")
					light.Range, light.Brightness, light.Parent = 14, 2, root
				elseif not cfg.glow and light then
					light:Destroy(); light = nil
				end
				if light then light.Color = col end
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					hum.BodyDepthScale.Value = cfg.size
					hum.BodyWidthScale.Value = cfg.size
					hum.BodyHeightScale.Value = cfg.size
					hum.HeadScale.Value = cfg.size
				end)
			end
		end, 65)
	end,
	stop = function()
		Scheduler.remove("skin")
		if trail then trail:Destroy(); trail = nil end
		if light then light:Destroy(); light = nil end
	end,
})