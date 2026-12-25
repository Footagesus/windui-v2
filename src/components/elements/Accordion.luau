local AccordionElement = {}

function AccordionElement:New(Properties)
	return require(script.Parent.Parent.ui.Accordion):New(Properties)
end

return AccordionElement
