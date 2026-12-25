local ParagraphElement = {}

function ParagraphElement:New(Properties)
	local Paragraph = require(script.Parent).Element:New(Properties)

	return Paragraph
end

return ParagraphElement
