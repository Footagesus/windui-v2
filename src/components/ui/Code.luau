local Types = require(script.Parent.Parent.Parent.types)
local Creator = require(script.Parent.Parent.Parent.modules.creator)

type CodeModuleType = {
	New: (self: CodeModuleType, Properties: Types.CodeComponentPropertiesType) -> Types.CodeComponentType,

	Radius: number,
}

local CodeModule: CodeModuleType = {
	New = nil,

	Radius = math.round(13 * Creator.GlobalScale),
}

local StretchButton = require(script.Parent.StretchButton)

function CodeModule:New(Properties)
	local Code: Types.CodeComponentType = {
		Index = Creator:GenerateGUID(),

		Title = Properties.Title,
		Code = Properties.Code,
		CodeSize = Properties.CodeSize or 16,
		CanCopy = Properties.CanCopy ~= false,

		MaxHeight = Properties.MaxHeight,

		SetCode = nil,
		SetTitle = nil,
		Destroy = nil,

		Holder = nil,
	}

	local Padding = math.round(8 * Creator.GlobalScale)

	local PaddingTop = Code.Title and (self.Radius * 2) or Padding
	local PaddingBottom = Padding

	local Frame = Creator:DynamicShape(Properties.Window.ElementRadius, "Squircle", {
		Size = UDim2.new(1, 0, 0, Properties.Window.ElementRadius * 2),
		ThemeTag = {
			ImageColor3 = "Code",
		},
		--AutomaticSize = "Y",
		Parent = Properties.Parent,
	}, {
		Code.Title and Creator:New("Frame", {
			Name = "Topbar",
			Size = UDim2.new(1, 0, 0, self.Radius * 2),
			BackgroundTransparency = 1,
			ZIndex = 99999,
		}, {
			Creator:New("TextLabel", {
				Text = Code.Title,
				Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = "Left",
				TextYAlignment = "Center",
				TextSize = 11 * Creator.GlobalScale,
				--FontFace = Creator:SetFont("Medium"),
				Name = "Title",
				Font = "Code",
				ThemeTag = {
					TextColor3 = "CodeTitle",
				},
				BackgroundTransparency = 1,
				ZIndex = 999999,
			}, {
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(9 * Creator.GlobalScale)),
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Name = "Mask",
				ClipsDescendants = true,
				BackgroundTransparency = 1,
			}, {
				Creator:DynamicShape(Properties.Window.ElementRadius, "Squircle", {
					Size = UDim2.new(1, 0, 2, 0),
					Name = "Cut",
					ThemeTag = {
						ImageColor3 = "Element",
					},
				}, {
					Creator:New("UIGradient", {
						ThemeTag = {
							Color = "HeaderHalfGradient",
						},
						Rotation = -90,
					}),
				}),
			}),
		}) or nil,
		Creator:New(Code.MaxHeight and "CanvasGroup" or "Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Name = "CanvasHolder",
		}, {
			Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Window.ElementRadius + 1),
			}),
			Creator:New("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				--AutomaticSize = "Y",
				BackgroundTransparency = 1,
				ScrollingDirection = "XY",
				ScrollBarThickness = 0,
				ScrollBarImageTransparency = 1,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = "XY",
				ClipsDescendants = true,
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Vertical",
				}),
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, PaddingTop),
					PaddingLeft = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingBottom = UDim.new(0, PaddingBottom),
				}),
				--[[Code.MaxHeight and Creator:New("UISizeConstraint", {
					MaxSize = Vector2.new(math.huge, Code.MaxHeight),
				}) or nil,]]
			}),
		}),
	})

	local function ResetSize()
		Frame.Size = UDim2.new(
			Frame.Size.X.Scale,
			Frame.Size.X.Offset,
			0,
			math.max(
				self.Radius * 2,
				math.min(
					Code.MaxHeight or math.huge,
					(Frame.CanvasHolder.ScrollingFrame.UIListLayout.AbsoluteContentSize.Y / Creator.UIScale)
						+ PaddingTop
						+ PaddingBottom
					-- + (Properties.Window.IsFlat and 0 or Properties.Window.ElementRadius / 4)
				)
			)
		)
	end

	Creator:AddSignal(Frame.CanvasHolder.ScrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize"), ResetSize)
	ResetSize()

	Code.Holder = Frame

	if Code.CanCopy then
		local Button = StretchButton:New({
			Size = self.Radius * 2 - (6 * 2),
			IconSize = 14,
			Icon = "lucide:copy",
			IconColor = "StretchButtonIcon",
			AccentColor = "StretchButton2",

			Parent = Frame,
			Window = Properties.Window,
		})
		Button.HolderFrame.Position = UDim2.new(1, -6, 0, 6)
		Button.HolderFrame.AnchorPoint = Vector2.new(1, 0)
		Button.HolderFrame.ZIndex = 999999
	end

	function Code:SetCode(Code)
		--Frame.ScrollingFrame:ClearAllChildren()
		if Frame.CanvasHolder.ScrollingFrame:FindFirstChild("DynamicText") then
			Frame.CanvasHolder.ScrollingFrame.DynamicText:Destroy()
		end

		Creator.TextModule:New({
			IsCode = true,
			Text = self.Code,
			TextSize = self.CodeSize,

			Parent = Frame.CanvasHolder.ScrollingFrame,
		})

		return self
	end

	function Code:SetTitle(Title)
		self.Title = Title

		if Frame:FindFirstChild("Topbar") and Frame.Topbar.Title then
			Frame.Topbar.Title.Text = Title
		end

		return self
	end
	function Code:Destroy(IsForce)
		Frame:Destroy()
		return self
	end

	Code:SetCode(Code.Code)

	return Code
end

return CodeModule
