local SpaceElement = {}

function SpaceElement:New(Properties)
	local Space = {
		Height = Properties.Height or 0,
	}

	local Frame = Properties.Creator:New("Frame", {
		Size = Properties.IsHStack and UDim2.new(0, Space.Height, 0, 0) or UDim2.new(1, 0, 0, Space.Height),
		BackgroundTransparency = 1,
		Parent = Properties.Parent,
	})

	return Space
end

return SpaceElement
