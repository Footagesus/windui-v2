--[[
	tween module
]]

local Types = require(script.Parent.Parent.Parent.types)
local TweenService
local RunService

local Creator

local TweenModule: Types.TweenModuleType = {
	Init = nil,
	Tween = nil,
	CustomTween = nil,
	StopTween = nil,
	RegisterTween = nil,

	ActiveTweens = {},

	Styles = {
		Spring = {
			0,
			0.1087,
			0.2299,
			0.357,
			0.4842,
			0.6071,
			0.7218,
			0.8258,
			0.9173,
			0.9951,
			1.0591,
			1.1093,
			1.1464,
			1.1716,
			1.1859,
			1.191,
			1.1882,
			1.1791,
			1.1653,
			1.1479,
			1.1284,
			1.1077,
			1.0869,
			1.0668,
			1.0478,
			1.0306,
			1.0154,
			1.0024,
			0.9917,
			0.9832,
			0.9768,
			0.9725,
			0.9699,
			0.9689,
			0.9692,
			0.9705,
			0.9727,
			0.9755,
			0.9786,
			0.982,
			0.9854,
			0.9887,
			0.9918,
			0.9946,
			0.9972,
			0.9993,
			1.0011,
			1.0026,
			1.0037,
			1.0044,
			1.0049,
			1.0051,
			1.005,
			1.0048,
			1.0045,
			1.0041,
			1.0036,
			1.003,
			1.0025,
			1.0019,
			1.0014,
			1,
		},
		Linear = {
			0,
			1,
		},
	},
}

local SpringValues = TweenModule.Styles.Spring
local SpringInValues = table.create(#SpringValues)

for Index = 1, #SpringValues do
	SpringInValues[Index] = 1 - SpringValues[#SpringValues - Index + 1]
end

TweenModule.Styles.SpringIn = SpringInValues
TweenModule.Styles.SpringOut = SpringValues

function TweenModule:StopTween(Object, Property)
	if not (self.ActiveTweens[Object] and self.ActiveTweens[Object][Property]) then
		return
	end

	local Active = self.ActiveTweens[Object][Property]

	if typeof(Active) == "RBXScriptConnection" then
		Active:Disconnect()
	elseif typeof(Active) == "Instance" and Active:IsA("Tween") then
		Active:Cancel()
	end

	self.ActiveTweens[Object][Property] = nil
end

function TweenModule:RegisterTween(Object, Property, Connection)
	if not self.ActiveTweens[Object] then
		self.ActiveTweens[Object] = {}
	end
	self:StopTween(Object, Property)
	self.ActiveTweens[Object][Property] = Connection
end

function TweenModule:Init(CreatorObj)
	Creator = CreatorObj
	TweenService = Creator:CloneRef(game:GetService("TweenService"))
	RunService = Creator:CloneRef(game:GetService("RunService"))

	return TweenModule
end

function TweenModule:Tween(Object, Time, Properties, ...)
	if typeof(Object) == "table" and Object._IsDynamicShape and not Creator.EditableSupported then
		Properties.BackgroundColor3 = Properties.ImageColor3
		Properties.BackgroundTransparency = Properties.ImageTransparency

		Properties.ImageColor3 = nil
		Properties.ImageTransparency = nil
	end

	if typeof(Object) == "table" and Object._Instance then
		Object = Object._Instance
	end

	local TweenObj = TweenService:Create(Object, TweenInfo.new(Time, ...), Properties)

	for Property in next, Properties do
		self:RegisterTween(Object, Property, TweenObj)
	end

	TweenObj.Completed:Connect(function(PlaybackState)
		if PlaybackState ~= Enum.PlaybackState.Completed then
			return
		end
		for Property in next, Properties do
			if self.ActiveTweens[Object] and self.ActiveTweens[Object][Property] == TweenObj then
				self.ActiveTweens[Object][Property] = nil
			end
		end
	end)

	TweenObj:Play()
	return TweenObj
end

function TweenModule:CustomTween(Object, Time, Properties, Style, Intensity)
	local Values = (typeof(Style) == "string" and self.Styles[Style]) or Style or self.Styles.Spring
	local Count = #Values
	local ObjectAny = Object :: any

	local Strength = if Intensity ~= nil then math.clamp(Intensity, 0, 1) else 1

	local StartValues = {}
	for Property in next, Properties do
		StartValues[Property] = ObjectAny[Property]
	end

	for Property, TargetValue in next, Properties do
		local StartVal = StartValues[Property]
		local Elapsed = 0

		local Connection
		Connection = RunService.Heartbeat:Connect(function(Dt)
			Elapsed = math.min(Elapsed + Dt, Time)
			local T = Elapsed / Time

			local Pos = T * (Count - 1)
			local IndexA = math.floor(Pos) + 1
			local IndexB = math.min(IndexA + 1, Count)
			local Frac = Pos % 1
			local SpringAlpha = Values[IndexA] + (Values[IndexB] - Values[IndexA]) * Frac

			local Alpha = 1 + (SpringAlpha - 1) * Strength

			if typeof(TargetValue) == "Color3" then
				ObjectAny[Property] = StartVal:Lerp(TargetValue, math.clamp(Alpha, 0, 1))
			elseif typeof(TargetValue) == "number" then
				ObjectAny[Property] = StartVal + (TargetValue - StartVal) * Alpha
			elseif typeof(TargetValue) == "UDim2" then
				ObjectAny[Property] = UDim2.new(
					StartVal.X.Scale + (TargetValue.X.Scale - StartVal.X.Scale) * Alpha,
					StartVal.X.Offset + (TargetValue.X.Offset - StartVal.X.Offset) * Alpha,
					StartVal.Y.Scale + (TargetValue.Y.Scale - StartVal.Y.Scale) * Alpha,
					StartVal.Y.Offset + (TargetValue.Y.Offset - StartVal.Y.Offset) * Alpha
				)
			elseif typeof(TargetValue) == "Vector2" then
				ObjectAny[Property] = StartVal:Lerp(TargetValue, math.clamp(Alpha, 0, 1))
			end

			if Elapsed >= Time then
				ObjectAny[Property] = TargetValue
				self:StopTween(Object, Property)
			end
		end)

		self:RegisterTween(Object, Property, Connection)
	end
end

return TweenModule
