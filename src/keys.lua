local U = __import("core/util")
local K = {}

K.LIST = {
	"RightShift", "LeftShift", "RightControl", "LeftControl", "LeftAlt",
	"CapsLock", "Tab", "F", "G", "H", "J", "K", "L", "N", "P", "V", "X", "Z", "Insert", "Delete",
}

function K.matches(input, key)
	if not key or key == "" then return false end
	return input.KeyCode.Name == key or input.UserInputType.Name == key
end

function K.typing() return U.UIS:GetFocusedTextBox() ~= nil end
function K.label(key) return (key or "none"):gsub("Right", "R-"):gsub("Left", "L-"):upper() end

return K
