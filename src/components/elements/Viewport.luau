local ViewportElement = {}

function ViewportElement:New(Properties)
	return require(script.Parent.Parent.ui.Viewport):New(Properties)
end

return ViewportElement
