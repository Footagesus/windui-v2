local DividerElement = {}

function DividerElement:New(Properties)
	local Divider = {
		IsPadding = Properties.IsPadding or false,
		Height = Properties.Height or 1,
	}

	local Frame = Properties.Creator:New("Frame", {
		Size = Properties.IsHStack and UDim2.new(0, Divider.Height, 0, 0) or UDim2.new(1, 0, 0, Divider.Height),
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
	}, {
		Properties.Creator:DynamicShape(999, "Squircle", {
			ThemeTag = {
				ImageColor3 = "Divider",
			},
			Size = Properties.IsHStack and UDim2.new(
				1,
				0,
				1,
				Properties.IsPadding and -(math.round(9 * Properties.Creator.GlobalScale)) or 0
			) or UDim2.new(
				1,
				Properties.IsPadding and -(math.round(9 * Properties.Creator.GlobalScale) * 2) or 0,
				1,
				0
			),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
		}),
	})

	if Properties.IsHStack then
		local UIListLayout = Properties.Parent.UIListLayout
		local function UpdateHeight()
			if Frame and Frame.Parent then
				local Height = UIListLayout.AbsoluteContentSize.Y / Properties.Creator.UIScale
				--[[if Divider.IsPadding then
				Height -= math.round(9 * Properties.Creator.GlobalScale) * 2
			end]]
				Frame.Size = UDim2.new(0, Divider.Height, 0, math.max(0, Height))
			end
		end

		Properties.Creator:AddSignal(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), UpdateHeight)
		UpdateHeight()
	end

	function Divider:Destroy(IsForce)
		Divider:Destroy()

		--[[if IsForce then
		else
			
		end]]
	end

	return Divider
end

return DividerElement
