local FilterModule = {}

local function FindLiteral(Text, Query)
	if type(Text) ~= "string" or type(Query) ~= "string" then
		return nil, nil
	end

	if Query == "" then
		return 1, 0
	end

	return string.find(string.lower(Text), string.lower(Query), 1, true)
end

function FilterModule:Filter(Elements, Query)
	local Filtered = {}

	--[[
		Filtered = {
			"Index" = {
				Title = { Raw = "", Start = 0, End = 0 },
				Content = { Raw = "", Start = 0, End = 0 },
			}
		}
	]]

	if Query ~= "" then
		for _, Element in next, Elements do
			if Element.Index and Element.Title then
				local TitleStart, TitleEnd = FindLiteral(Element.Title, Query)
				local ContentStart, ContentEnd = FindLiteral(Element.Content, Query)

				if TitleStart or ContentStart then
					Filtered[Element.Index] = {
						Title = {
							Raw = Element.Title,
							Start = TitleStart,
							End = TitleEnd,
						},
						Content = {
							Raw = Element.Content,
							Start = ContentStart,
							End = ContentEnd,
						},
					}
				end
			end
		end
	end

	return Filtered
end

return FilterModule
