local ImageElement = {}

function ImageElement:New(Properties)
	return require(script.Parent.Parent.ui.Image):New(Properties)
end

return ImageElement
