local Templates = {}

for _, Template in next, script:GetChildren() do
	Templates[Template.Name] = require(Template).New
end

return Templates
