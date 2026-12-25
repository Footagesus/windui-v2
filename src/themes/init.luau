local Types = require(script.Parent.types)

return function(Creator: Types.CreatorType)
	local Themes = {}

	for _, Theme in next, script:GetChildren() do
		if Theme.Name ~= "Fallbacks" then
			Themes[Theme.Name] = require(Theme)(Creator)
		end
	end

	return Themes
end
