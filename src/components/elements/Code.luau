local CodeElement = {}

function CodeElement:New(Properties)
	local Code = require(script.Parent.Parent.ui.Code):New(Properties)

	return Code
end
return CodeElement
