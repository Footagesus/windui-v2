local Types = require(script.Parent.Parent.Parent.types)
local Creator: Types.CreatorType

local SignalModule: Types.SignalModuleType = {
	Init = nil,
	New = nil,
}

function SignalModule:Init(CreatorObj)
	Creator = CreatorObj

	return self
end

function SignalModule:New(Storage, CustomIndex)
	--local Signal = {}

	return {
		Connect = function(self, Func)
			local CurrentIndex = CustomIndex or Creator:GenerateGUID()

			Storage[CurrentIndex] = Func

			--print("add:", CurrentIndex, Storage)

			return {
				Disconnect = function(self)
					Storage[CurrentIndex] = nil
				end,
			}
		end,
	}

	--return Signal
end

return SignalModule
