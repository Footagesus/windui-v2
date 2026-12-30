local ColorpickerElement = {}

local ButtonModule = require(script.Parent.Parent.ui.Button)

function ColorpickerElement:New(Properties)
	local Colorpicker = require(script.Parent).Element:New(Properties)

	if Colorpicker and Colorpicker.Frame then
		Colorpicker.Frame.Right.Visible = true

		Properties.Parent = Properties.Window.DarkeningFrame

		Colorpicker.Index = Properties.Creator:GenerateGUID()
		--Colorpicker.OnChange = Properties.OnChange
		Colorpicker.Color = Properties.Color or Color3.fromRGB(255, 255, 255)
		Colorpicker.Transparency = Properties.Transparency or 0

		Colorpicker.Value = { Color = Colorpicker.Color:ToHex(), Transparency = Colorpicker.Transparency }

		--local OnChangeCopy = Properties.OnChange

		Colorpicker.Opened = false

		local TransparencyThing = Properties.Creator:New("ImageLabel", {
			Image = "rbxassetid://129880790026070",
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageTransparency = 0.2,
			Visible = Colorpicker.Transparency ~= 0,
			BackgroundTransparency = 1,
			ScaleType = "Crop",
			ZIndex = -9999,
		}, {
			Properties.Creator:New("UICorner", {
				CornerRadius = UDim.new(0, Properties.Window.Radius),
			}),
			Properties.Creator:DynamicShape(Properties.Window.Radius, "SquircleSubtract", {
				Size = UDim2.new(1, 0, 1, 0),
				ThemeTag = {
					ImageColor3 = "Panel",
				},
			}),
		})

		local Button
		Button = ButtonModule:New({
			IsCustomColors = true,
			Title = "",
			Icon = "solar:pallete-2-bold",
			IconColor = "",
			FullWidth = true,
			Parent = Colorpicker.Frame.Right,
			FlatMode = true,
			Radius = Properties.Window.ElementRadius - 6,
			Window = Properties.Window,
			OnClick = function()
				if Colorpicker.Opened then
					return
				end

				Colorpicker.Opened = true

				--[[Properties.OnAsyncChange = function(Color, Transparency)
				Button.ButtonFrame.ImageColor3 = Color
			end]]
				Properties.OnClose = function(Color, Transparency, HSB)
					Colorpicker.Opened = false

					Transparency = Transparency or Colorpicker.Transparency

					if Color then
						Colorpicker.Color = Color
						Properties.Color = Color

						--[[Button.ButtonFrame.Background.ImageColor3 = Color
						Button.ButtonFrame.Background.ImageTransparency = Transparency]]
						--[[Button.ButtonFrame.Highlight.Icon.ImageColor3 = Transparency < 0.5
								and Properties.Creator.ColorModule:GetContrastColor(Color, 0.5)
							or Color3.fromHex("#ffffff")]]
						Button:SetCustomColor(
							Color,
							Transparency,
							Transparency < 0.5 and Properties.Creator.ColorModule:GetContrastColor(Color, 0.5)
								or Color3.fromHex("#ffffff")
						)

						if Transparency == 0 then
							TransparencyThing.Visible = false
						else
							TransparencyThing.Visible = true
						end
					end

					if Transparency then
						Colorpicker.Transparency = Transparency
						Properties.Transparency = Transparency
					end

					if HSB then
						Properties.HSB = HSB
					end

					Colorpicker.Value = { Color = Colorpicker.Color:ToHex(), Transparency = Colorpicker.Transparency }

					--print("Changed")

					if Colorpicker.OnChange then
						Colorpicker.OnChange(Color, Transparency)
					end
				end

				require(script.Parent.Parent.ui.Colorpicker):New(Properties)
			end,
		})

		--[[Button.ButtonFrame.Background.ImageColor3 = Colorpicker.Color
		Button.ButtonFrame.Background.ImageTransparency = Colorpicker.Transparency
		Button.ButtonFrame.Highlight.Icon.ImageColor3 = Colorpicker.Transparency < 0.5
				and Properties.Creator.ColorModule:GetContrastColor(Colorpicker.Color, 0.5)
			or Color3.fromHex("#ffffff")
		]]
		Button:SetCustomColor(
			Colorpicker.Color,
			Colorpicker.Transparency,
			Colorpicker.Transparency < 0.5 and Properties.Creator.ColorModule:GetContrastColor(Colorpicker.Color, 0.5)
				or Color3.fromHex("#ffffff")
		)

		Button.ButtonFrame.Highlight.UIListLayout.HorizontalFlex = not Properties.Window.IsFlat and "SpaceBetween"
			or "None"
		Button.ButtonFrame.Highlight.TextLabel.Visible = not Properties.Window.IsFlat

		Button.HolderFrame.Size = UDim2.new(
			0,
			not Properties.Window.IsFlat and math.round(36.5 * Properties.Creator.GlobalScale)
				or math.round((36.5 - (20.8 - 13) - 1) * Properties.Creator.GlobalScale),
			0,
			math.round(16 * Properties.Creator.GlobalScale)
		)
		Button.ButtonFrame.Size = UDim2.new(
			0,
			not Properties.Window.IsFlat and math.round(36.5 * Properties.Creator.GlobalScale)
				or math.round((36.5 - (20.8 - 13) - 1) * Properties.Creator.GlobalScale),
			1,
			0
		)

		TransparencyThing.Parent = Button.HolderFrame

		function Colorpicker:Set(ColorAndTransparency, NewTransparency)
			local Color = ColorAndTransparency
			local Transparency = NewTransparency

			if typeof(ColorAndTransparency) == "table" then
				Color = Color3.fromHex(ColorAndTransparency.Color)
				Transparency = ColorAndTransparency.Transparency
			end

			Properties.Color = Color
			Properties.Transparency = Transparency
			self.Color = Color
			self.Transparency = Transparency

			Button.ButtonFrame.Background.ImageColor3 = Color
			Button.ButtonFrame.Background.ImageTransparency = Transparency
			Button.ButtonFrame.Highlight.Icon.ImageColor3 = Transparency < 0.5
					and Properties.Creator.ColorModule:GetContrastColor(Color)
				or Color3.fromHex("#ffffff")
		end
	end

	return Colorpicker
end
return ColorpickerElement
