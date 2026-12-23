local U = __import("core/util")
local T = { c = {}, listeners = {}, name = "Cyan Night" }

local THEMES = {
	{ "Cyan Night", "#4ECCDA", "#70E8F4", "#070F13", "#0A1418", "#223A42", "#1C7682" },
	{ "Crimson Eclipse", "#F24C5E", "#FF7484", "#10080B", "#160B0F", "#44222C", "#881C2E" },
	{ "Emerald Matrix", "#38E092", "#66F5B2", "#07100D", "#0A1612", "#1E4234", "#167A52" },
	{ "Royal Violet", "#A66BFF", "#C698FF", "#0C0913", "#100C1A", "#362852", "#5C309A" },
	{ "Solar Amber", "#F5B335", "#FFCE62", "#100C07", "#16110A", "#48361C", "#8A5C16" },
	{ "Arctic Blue", "#5CA8FF", "#88C6FF", "#070C14", "#0A111C", "#223452", "#225698" },
	{ "Sakura Rose", "#F56CB2", "#FF94CC", "#10090F", "#160C14", "#4A263C", "#8E2A62" },
	{ "Monochrome", "#DAE2E8", "#F2F6F8", "#0B0C0E", "#101114", "#34383E", "#545860" },
}

local function hex(h)
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16), tonumber(h:sub(4, 5), 16), tonumber(h:sub(6, 7), 16))
end

T.names = {}
for _, t in ipairs(THEMES) do table.insert(T.names, t[1]) end

function T.apply(name)
	local found
	for _, t in ipairs(THEMES) do if t[1] == name then found = t break end end
	if not found then return end
	T.name = name
	T.c.accent = hex(found[2])
	T.c.accent2 = hex(found[3])
	T.c.panel = hex(found[4])
	T.c.card = hex(found[5])
	T.c.stroke = hex(found[6])
	T.c.glow = hex(found[7])
	for _, fn in ipairs(T.listeners) do pcall(fn, T.c) end
end

function T.on(fn)
	table.insert(T.listeners, fn)
	return function()
		local i = table.find(T.listeners, fn)
		if i then table.remove(T.listeners, i) end
	end
end

T.font = Enum.Font.Gotham
T.semi = Enum.Font.GothamMedium
T.bold = Enum.Font.GothamBold

T.apply("Cyan Night")
T.c.text = Color3.fromRGB(240, 245, 247)
T.c.sub = Color3.fromRGB(148, 166, 174)
T.c.mute = Color3.fromRGB(104, 124, 132)
T.c.elem = Color3.fromRGB(20, 26, 32)
T.c.good = Color3.fromRGB(72, 220, 140)
T.c.bad = Color3.fromRGB(240, 88, 96)

return T