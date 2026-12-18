-- ROBLOX NOTE: no upstream

local moduleSources = require(script.Parent.moduleSources)
local prepareModule = require(script.Parent.prepareModule)
local wrapModule = require(script.Parent.wrapModule)

export type Plans = wrapModule.Plans

local function prepare(moduleScript: ModuleScript, plans: Plans?)
	local unregister: (() -> ())? = nil
	local function onLoad(chunk: (...any) -> ...any)
		if not unregister then
			unregister = moduleSources.register(debug.info(chunk, "s"), moduleScript)
		end
	end

	local execute, defaults, cleanup = prepareModule(moduleScript, onLoad, plans)
	local function release()
		if unregister then
			unregister()
			unregister = nil
		end
		if cleanup then
			cleanup()
		end
	end

	return execute, defaults, release
end

return { prepare = prepare }
