local GroupElement = {}

function GroupElement:New(Properties)
	local Group = {
		--Type = "Group",
		Elements = {},
		Radius = Properties.Window.ElementRadius, -- element
		Direction = Properties.Direction or "Vertical",

		Holder = nil,
	}

	local Holder = Properties.Creator:DynamicShape(Group.Radius, "Squircle", {
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Properties.Parent,
		BackgroundTransparency = 1,
		AutomaticSize = "Y",
		Name = "Group",
		ThemeTag = {
			ImageColor3 = Properties.BackgroundColor or "Element",
		},
	}, {
		Properties.Creator:New("UIListLayout", {
			FillDirection = Group.Direction or "Vertical",
			Padding = UDim.new(0, 0),
			HorizontalAlignment = "Center",
			VerticalAlignment = "Center",
			--HorizontalFlex = Group.Direction == "Horizontal" and "Fill" or nil,
		}),
	})

	Group.Holder = Holder

	function Group:Destroy(IsForce)
		Holder:Destroy()

		--[[if IsForce then
		else
			
		end]]
	end

	local function ResetShapes()
		for Index, Element in next, Group.Elements do
			local Shape = Index == 1 and (Group.Direction == "Horizontal" and "Squircle-TL-BL" or "Squircle-TL-TR")
				or Index == #Group.Elements and (Group.Direction == "Horizontal" and "Squircle-TR-BR" or "Squircle-BL-BR")
				or "Square"

			if #Group.Elements == 1 then
				Shape = "Squircle"
			end

			if Element.SetShape then
				Element:SetShape(Shape)
			end
		end
	end

	local function ResetSizes()
		for _, Element in next, Group.Elements do
			Element.Holder.Size = UDim2.new(1 / #Group.Elements, 0, 0, 0)
			Element.Frame.Size = UDim2.new(1, 0, 0, 0)
		end
	end

	-- #ELEMENTS#0#GROUP
	for _, Element in next, script.Parent:GetChildren() do
		Group[Element.Name] = function(self, ElementProperties)
			ElementProperties = ElementProperties or {}
			ElementProperties.Parent = Holder
			ElementProperties.Window = Properties.Window
			ElementProperties.Library = Properties.Library
			ElementProperties.Creator = Properties.Creator
			ElementProperties.ScrollFrame = Properties.ScrollFrame or Properties.Parent
			ElementProperties.ListPadding = Properties.ListPadding
			ElementProperties.BackgroundColor = Properties.BackgroundColor or "Transparent"
			--ElementProperties.RefractionLayers = { Holder }

			if #Group.Elements >= 1 then -- separator
				local Separator = Properties.Creator:DynamicShape(Properties.Window.Radius, "Squircle", {
					Size = Group.Direction == "Horizontal" and UDim2.new(0, 1, 0, 0)
						or UDim2.new(1, -math.round(9 * Properties.Creator.GlobalScale) * 2, 0, 1),
					ThemeTag = {
						ImageColor3 = "Hover",
					},
					--LayoutOrder = #Group.Elements,
					Parent = Holder,
					ZIndex = 9999999999999,
				})

				if Group.Direction == "Horizontal" then
					Properties.Creator:AddSignal(
						Holder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"),
						function()
							Separator.Size = UDim2.new(
								0,
								1,
								0,
								(Holder.UIListLayout.AbsoluteContentSize.Y / Properties.Creator.UIScale)
									- math.round(9 * Properties.Creator.GlobalScale)
							)
						end
					)
				end
			end

			local ElementInfo = require(Element)
			local Element = ElementInfo:New(ElementProperties)

			if ElementProperties.Flag then
				Properties.Window.AllElementsWithFlag[ElementProperties.Flag] = Element
			end
			table.insert(Properties.Window.AllElements, Element)

			--Element.Frame.LayoutOrder = #Group.Elements

			Group.Elements[#Group.Elements + 1] = Element

			ResetShapes()
			if Group.Direction == "Horizontal" then
				ResetSizes()
			end

			return Element
		end
	end
	return Group
end

return GroupElement
