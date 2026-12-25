--[[local A = setmetatable({}, {
	__index = function()
		print("E")
	end,
	__newindex = function()
		print("new E")
	end,
})

A.A = "A"

print(A.A)
]]
