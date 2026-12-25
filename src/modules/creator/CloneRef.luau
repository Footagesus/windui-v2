local CloneRefModule = {}

function CloneRefModule:CloneRef<T>(Instance)
	return cloneref and cloneref(Instance) or clonereference and clonereference(Instance) or Instance
end

return CloneRefModule
