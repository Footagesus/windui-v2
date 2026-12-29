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

	function Space:Destroy(IsForce)
		if IsForce then
			Frame:Destroy()
		else
			Properties.Creator.TweenModule
				:Tween(Frame, 0.35, {
					Size = Properties.IsHStack and UDim2.new(0, 0, 0, 0) or UDim2.new(1, 0, 0, 0),
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				:Play()
		end
	end

	return Space
end

return SpaceElement
