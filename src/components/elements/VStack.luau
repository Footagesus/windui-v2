local VStackElement = {}

function VStackElement:New(Properties)
	local VStack = {
		--Type = "VStack",
		Elements = {},
		Holder = nil,
	}

	local Holder = Properties.Creator:New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Properties.Parent,
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Name = "VStack",
	}, {
		Properties.Creator:New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, Properties.ListPadding),
			HorizontalAlignment = "Right",
			--HorizontalFlex = "Fill",
		}),
	})

	VStack.Holder = Holder

	function VStack:Destroy(IsForce)
		Holder:Destroy()

		--[[if IsForce then
		else
			
		end]]
	end

	-- #ELEMENTS#0#VSTACK
	for _, Element in next, script.Parent:GetChildren() do
		VStack[Element.Name] = function(self, ElementProperties)
			ElementProperties = ElementProperties or {}
			ElementProperties.Parent = Holder
			ElementProperties.Window = Properties.Window
			ElementProperties.Config = Properties.Window.Config
			ElementProperties.Library = Properties.Library
			ElementProperties.Creator = Properties.Creator
			ElementProperties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
			ElementProperties.ListPadding = Properties.ListPadding

			local ElementInfo = require(Element)
			local Element = ElementInfo:New(ElementProperties)

			if ElementProperties.Flag then
				Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element
			end
			table.insert(Properties.Window.AllElements, Element)

			--Element.Frame.LayoutOrder = #VStack.Elements

			VStack.Elements[#VStack.Elements + 1] = Element

			return Element
		end
	end
	return VStack
end

return VStackElement
