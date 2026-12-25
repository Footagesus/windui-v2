local Types = require(script.Parent.Parent.Parent.types)

local ColorModule: Types.ColorModuleType = {
	Luminance = nil,
	Contrast = nil,
	GetPerceivedBrightness = nil,
	GetContrastColor = nil,
}

function ColorModule:Luminance(Color)
	local function Lin(Value)
		return Value <= 0.03928 and Value / 12.92 or ((Value + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * Lin(Color.R) + 0.7152 * Lin(Color.G) + 0.0722 * Lin(Color.B)
end

function ColorModule:Contrast(A, B)
	local L1, L2 = ColorModule:Luminance(A), ColorModule:Luminance(B)
	if L1 < L2 then
		L1, L2 = L2, L1
	end
	return (L1 + 0.05) / (L2 + 0.05)
end

function ColorModule:GetPerceivedBrightness(color)
	local r = color.R
	local g = color.G
	local b = color.B
	return 0.299 * r + 0.587 * g + 0.114 * b
end

--[[
function Creator.GetTextColorForHSB(color, contrast)
	local hsb = Creator.Color3ToHSB(color)
	local h, s, b = hsb.h, hsb.s, hsb.b
	if Creator.GetPerceivedBrightness(color) > (contrast or 0.5) then
		return Color3.fromHSV(h / 360, 0, 0.05)
	else
		return Color3.fromHSV(h / 360, 0, 0.98)
	end
end
]]

function ColorModule:GetContrastColor(Background, Threshold, LightB, DarkB)
	Threshold = Threshold or 0.45
	LightB = LightB or 0.95
	DarkB = DarkB or 0.05

	--[[local H, S = Background:ToHSV()

	local Light = Color3.fromHSV(H, S * 0.1, LightB)
	if ColorModule:Contrast(Light, Background) >= Threshold then
		return Light
	end

	return Color3.fromHSV(H, S * 0.6, DarkB)]]

	local H, S, B = Background:ToHSV()

	if self:GetPerceivedBrightness(Background) > (Threshold or 0.5) then
		return Color3.fromHSV(H / 360, 0, 0.05)
	else
		return Color3.fromHSV(H / 360, 0, 0.98)
	end
end

return ColorModule
