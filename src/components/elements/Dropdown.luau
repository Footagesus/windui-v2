local DropdownElement = {}

local function Display(MultiValue)
	local Values = {}

	for _, Value in next, MultiValue do
		table.insert(Values, tostring(Value))
	end

	return #Values > 0 and table.concat(Values, ", ") or "--"
end

function DropdownElement:New(Properties)
	local Dropdown = require(script.Parent).Element:New(Properties)

	if Dropdown and Dropdown.Frame then
		Dropdown.Frame.Right.Visible = true

		local DropdownMenu

		Dropdown.Selected = Properties.Selected or (Dropdown.IsMulti and {} or "")

		local DropdownButtonHolder = Properties.Creator:New("Frame", {
			Size = UDim2.new(0, 0, 0, 0),
			Parent = Dropdown.Frame.Right,
			BackgroundTransparency = 1,
		})

		local ButtonFrame = require(script.Parent.Parent.ui.Button):New({
			Parent = DropdownButtonHolder,
			Window = Properties.Window,
			Library = Properties.Library,
			IsTitleBold = true,
			AutoTitleSize = false,
			Radius = Properties.Window.ElementRadius - 6,

			Title = Dropdown.ButtonTitle or (not Dropdown.IsMulti and Dropdown.Selected or Display(Dropdown.Selected)),
			Icon = "lucide:chevron-down",
			AccentColor = "StretchButton2",
			IconColor = "StretchButtonIcon",

			MaxWidth = Properties.MaxButtonWidth or 180,

			OnClick = function()
				DropdownMenu:Open()

				--[[task.delay(1.5, function()
					DropdownMenu:Close()
				end)]]
			end,
		})

		ButtonFrame.HolderFrame.Size = UDim2.new(
			ButtonFrame.HolderFrame.Size.X.Scale,
			ButtonFrame.HolderFrame.Size.X.Offset,
			0,
			math.round(16 * Properties.Creator.GlobalScale)
		)

		Properties.Creator:AddSignal(ButtonFrame.HolderFrame:GetPropertyChangedSignal("AbsoluteSize"), function()
			DropdownButtonHolder.Size = UDim2.new(
				0,
				ButtonFrame.HolderFrame.AbsoluteSize.X / Properties.Creator.UIScale,
				0,
				ButtonFrame.HolderFrame.AbsoluteSize.Y / Properties.Creator.UIScale
			)
		end)

		ButtonFrame.IconFrame.LayoutOrder = 999

		--local OnChangeCopy = Properties.OnChange

		local function UpdateDisplay(Value)
			Dropdown.Selected = Value

			--print(Value)

			if not Dropdown.ButtonTitle then
				ButtonFrame:SetTitle(
					Dropdown.IsMulti and Display(Value) or (Value ~= nil and Value ~= "" and Value or "--")
				)
			end

			local ClearSelectedOptions = {}
			if Dropdown.IsMulti then
				for _, Option in next, Value do
					table.insert(ClearSelectedOptions, Option)
				end
			end

			--if OnChangeCopy then
			--	OnChangeCopy(Dropdown.IsMulti and ClearSelectedOptions or Value)
			--end
		end

		UpdateDisplay(Dropdown.Selected or (Dropdown.IsMulti and {} or ""))

		Properties.OnChange2 = function(Value)
			if DropdownMenu then
				Dropdown.Value = DropdownMenu.Value
			end
			UpdateDisplay(Value)
		end
		Properties.OnRefresh = function(Value)
			UpdateDisplay(Value)
		end

		Properties.HoldFrame = ButtonFrame.HolderFrame
		Properties.OnOpen = function()
			ButtonFrame.HolderFrame.Visible = false
		end
		Properties.OnFullClose = function()
			ButtonFrame.HolderFrame.Visible = true
		end

		DropdownMenu = require(script.Parent.Parent.ui.Dropdown):New(Properties)

		function Dropdown:Set(...)
			return DropdownMenu:Set(...)
		end
		function Dropdown:Select(...)
			return DropdownMenu:Select(...)
		end
		function Dropdown:Refresh(...)
			return DropdownMenu:Refresh(...)
		end
	end

	return Dropdown
end
return DropdownElement
