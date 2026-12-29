local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

type ImageModuleType = {
	New: (self: ImageModuleType, Properties: Types.ImagePropertiesType) -> Types.ImageType,
}

local ImageModule: ImageModuleType = {
	New = nil,
}

function ImageModule:New(Properties)
	local Image: Types.ImageType = {
		Image = Properties.Image,
		AspectRatio = Properties.AspectRatio,
		Height = Properties.Height,
		ScaleType = Properties.ScaleType or "Crop",
		IsStroke = Properties.IsStroke ~= false,

		Radius = Properties.Radius or Properties.Window.ElementRadius,

		Set = nil,
		SetAspectRatio = nil,
		SetHeight = nil,
		Destroy = nil,

		ImageFrame = nil,

		Holder = nil,
	}

	local Frame = Creator:New("ImageLabel", {
		Size = UDim2.new(1, 0, 0, Image.Height or 0),
		Image = Image.Image,
		ScaleType = Image.ScaleType,
		Parent = Properties.Parent,
	}, {
		--[[Image.AspectRatio ~= nil and Creator:New("UIAspectRatioConstraint", {
			AspectRatio = Image.AspectRatio,
			AspectType = "ScaleWithParentSize",
			DominantAxis = "Width",
		}) or nil,]]
		--[[Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Image.Radius),
			}),
			Creator:New("UIStroke", {
				Thickness = 1,
				BorderStrokePosition = "Inner",
				ThemeTag = {
					Color = "Hover",
				},
			}),
		}),]]
		Image.IsStroke and Creator:DynamicShape(Image.Radius, "SquircleStroke_Inner_1", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Hover",
			},
			Visible = Creator.EditableSupported,
			Name = "Stroke",
		}) or nil,
		Creator:DynamicShape(Image.Radius, "SquircleSubtract", {
			Name = "Mask",
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Panel",
			},
			Visible = Creator.EditableSupported,
		}),
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, Image.Radius),
		}),
	})

	Image.ImageFrame = Frame
	Image.Holder = Frame

	local function ResetSize()
		if Image.AspectRatio then
			Frame.Size =
				UDim2.new(1, 0, 0, math.round((Properties.Parent.AbsoluteSize.X / Creator.UIScale) / Image.AspectRatio))
		end
	end

	Creator:AddSignal(Properties.Parent:GetPropertyChangedSignal("AbsoluteSize"), ResetSize)
	ResetSize()

	function Image:Set(NewImage)
		Frame.Image = NewImage

		return self
	end

	function Image:SetAspectRatio(NewAspectRatio)
		self.AspectRatio = NewAspectRatio

		Frame.Size =
			UDim2.new(1, 0, 0, math.round((Properties.Parent.AbsoluteSize.X / Creator.UIScale) / Image.AspectRatio))

		return self
	end

	function Image:SetHeight(NewHeight)
		self.Height = NewHeight

		Frame.Size = UDim2.new(1, 0, 0, NewHeight)

		return self
	end

	function Image:Destroy(IsForce)
		Creator.TweenModule
			:Tween(Frame, 0.3, {
				ImageTransparency = 1,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			:Play()

		task.spawn(function()
			task.wait(0.05)

			if Frame:FindFirstChild("Stroke") then
				Frame.Stroke:Destroy()
			end
			if Frame:FindFirstChild("Mask") then
				Frame.Mask:Destroy()
			end

			Creator.TweenModule
				:Tween(Frame, 0.35, {
					Size = UDim2.new(Frame.Size.X.Scale, Frame.Size.X.Offset, 0, -Properties.ListPadding or 0),
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()

			task.wait(0.35)

			Frame:Destroy()
		end)
	end

	return Image
end

return ImageModule
