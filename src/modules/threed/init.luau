--[[
	ui with 3d effects

	idk what to do with this
]]

local Creator = require(script.Parent.creator)
local Types = require(script.Parent.Parent.types)

local CurrentCamera = Creator:CloneRef(game:GetService("Workspace")).CurrentCamera
local RunService = Creator:CloneRef(game:GetService("RunService"))

export type ThreeDModuleType = {
	Distance: number,
	ResetSize: (self: ThreeDModuleType, Part: Part) -> nil,
	New: (self: ThreeDModuleType, Library: Types.LibraryType) -> Part,
}

local ThreeDModule: ThreeDModuleType = {
	Distance = 1,
	ResetSize = nil,
	New = nil,
}

function ThreeDModule:ResetSize(Part, ScreenGuiSize)
	if not Part then
		return
	end
	ScreenGuiSize = ScreenGuiSize or CurrentCamera.ViewportSize

	local Offset = CFrame.new(0, 0, 0)
	if Part:FindFirstChild("Offset") then
		Offset = Part:FindFirstChild("Offset").Value
	end

	local AspectRatio = ScreenGuiSize.X / ScreenGuiSize.Y
	local Height = 2 * self.Distance * math.tan(math.rad(CurrentCamera.FieldOfView / 2))
	local Width = Height * AspectRatio

	Part.Size = Vector3.new(Width, Height, 0.001)
	Part.CFrame = CurrentCamera.CFrame * CFrame.new(0, 0, -self.Distance) * Offset

	if Part:FindFirstChild("SurfaceGui") then
		Part:FindFirstChild("SurfaceGui").CanvasSize = ScreenGuiSize
	end
end

function ThreeDModule:New(Library)
	local PartModule = {
		SurfaceGui = nil,
		SetOffset = nil,
		Part = nil,
	}

	local Part = Creator:New("Part", {
		Anchored = true,
		Parent = CurrentCamera,
		Name = "3D-Part-WindUI",
		CanCollide = false,
		--CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
	}, {
		Creator:New("SurfaceGui", {
			Face = "Back",
			SizingMode = "FixedSize",
			AlwaysOnTop = true,
			Active = true,
			CanvasSize = CurrentCamera.ViewportSize,
		}),
		Creator:New("CFrameValue", {
			Name = "Offset",
			Value = CFrame.new(0, 0, 0),
		}),
	})

	PartModule.SurfaceGui = Part.SurfaceGui
	PartModule.Part = Part

	local FrameToGetSize = Creator:New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = Library.ScreenGui,
	})

	local ScreenGuiSize = FrameToGetSize.AbsoluteSize / Creator.UIScale

	--[[Creator:AddSignal(CurrentCamera:GetPropertyChangedSignal("CFrame"), function()
		ScreenGuiSize = FrameToGetSize.AbsoluteSize / Creator.UIScale

		self:ResetSize(Part, ScreenGuiSize)
	end)
	Creator:AddSignal(CurrentCamera:GetPropertyChangedSignal("FieldOfView"), function()
		ScreenGuiSize = FrameToGetSize.AbsoluteSize / Creator.UIScale

		self:ResetSize(Part, ScreenGuiSize)
	end)]]

	RunService.RenderStepped:Connect(function(DeltaTime: number)
		ScreenGuiSize = FrameToGetSize.AbsoluteSize / Creator.UIScale

		self:ResetSize(Part, ScreenGuiSize)
	end)

	self:ResetSize(Part, ScreenGuiSize)

	--[[function PartModule:SetOffset(CFrame: CFrame)
		Part:SetAttribute("CFrameOffset", CFrame)
	end]]

	return PartModule
end

return ThreeDModule
