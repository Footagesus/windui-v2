local HStackElement = {}

function HStackElement:New(Properties)
	local HStack = {
		--Type = "HStack",
		Elements = {},

		Holder = nil,
	}

	local Holder = Properties.Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Properties.Parent,
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Name = "HStack",
	}, {
		Properties.Creator:New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, Properties.ListPadding),
			HorizontalAlignment = "Right",
		}),
	})

	HStack.Holder = Holder

	function HStack:Destroy(IsForce)
		Holder:Destroy()

		--[[if IsForce then
		else
			
		end]]
	end

	local function ResetSizes()
		local ElementHolders = {}
		for _, Element in next, HStack.Elements do
			if typeof(Element.Holder) == "table" and Element.Holder._Instance then
				ElementHolders[Element.Holder._Instance] = true
			elseif Element.Holder then
				ElementHolders[Element.Holder] = true
			end
			--[[if Element.Type == "VStack" or Element.Type == "HStack" or Element.Type == "Group" then
				ElementHolders[Element] = true
			end]]
		end

		local HolderCount = 0
		local FixedScale = 0
		local FixedOffset = 0
		local ItemCount = 0
		for _, Child in next, Holder:GetChildren() do
			if not Child:IsA("UIListLayout") then
				ItemCount += 1
				if ElementHolders[Child] then
					HolderCount += 1
				else
					FixedScale += Child.Size.X.Scale
					FixedOffset += Child.Size.X.Offset
				end
			end
		end

		if HolderCount == 0 then
			return
		end

		local SizeScale = (1 - FixedScale) / HolderCount
		local SizeOffset = -(FixedOffset + Properties.ListPadding * (ItemCount - 1)) / HolderCount
		for ElementHolder in next, ElementHolders do
			ElementHolder.Size = UDim2.new(SizeScale, SizeOffset, 0, 0)
		end
	end

	-- #ELEMENTS#0#HSTACK
	for _, Element in next, script.Parent:GetChildren() do
		HStack[Element.Name] = function(self, ElementProperties)
			ElementProperties = ElementProperties or {}
			ElementProperties.Parent = Holder
			ElementProperties.Window = Properties.Window
			ElementProperties.Config = Properties.Window.Config
			ElementProperties.Library = Properties.Library
			ElementProperties.Creator = Properties.Creator
			ElementProperties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
			ElementProperties.ListPadding = Properties.ListPadding
			ElementProperties.IsHStack = true

			local ElementInfo = require(Element)
			local Element = ElementInfo:New(ElementProperties)

			if ElementProperties.Flag then
				Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element
			end
			table.insert(Properties.Window.AllElements, Element)

			--Element.Frame.LayoutOrder = #HStack.Elements

			HStack.Elements[#HStack.Elements + 1] = Element
			ResetSizes()

			return Element
		end
	end
	return HStack
end

return HStackElement
