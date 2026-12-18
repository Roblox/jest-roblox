--!nolint DeprecatedApi
-- Preserve the legacy delay global for internal modules without fake timers.
-- ROBLOX NOTE: no upstream

type Environment = { [string]: any }
type Chunk = (...any) -> ...any
type Execute = ({ () -> () }?, any, ModuleScript, any, any?, any?) -> ...any
type OnLoad = (Chunk) -> ()

local moduleSources = require(script.Parent.moduleSources)
local wrapModule = require(script.Parent.wrapModule)
-- Look up the current implementation at call time so an existing import
-- observes both a later spy and its reset.
local function mockFunction(mock: any)
	return function(...)
		local implementation = mock._maybeMock
		if implementation == nil then
			error("Code should not be running when globalEnv is uninitialised")
		end
		return implementation(...)
	end
end

-- Retain the original hierarchy in stack traces without inserting scripts into the game.
local function mirror(parent: Instance?): (Folder?, Folder?)
	if not parent or parent == game then
		return nil, nil
	end
	local ancestor, root = mirror(parent.Parent)
	local folder = Instance.new("Folder")
	folder.Name = parent.Name
	folder.Parent = ancestor
	return folder, root or folder
end

local function prepareModule(
	moduleScript: ModuleScript,
	onLoad: OnLoad,
	plans: wrapModule.Plans?
): (Execute, Environment, () -> ())
	local original = moduleScript.Source
	local source, _, serial, reusable = wrapModule.wrap(original, plans)
	-- A substring false positive costs one allocation. A negative rules out
	-- any lexical access to that global, including in a nested function.
	local usesMath = original:find("math", 1, true) ~= nil
	local usesPrint = original:find("print", 1, true) ~= nil
	local usesWarn = original:find("warn", 1, true) ~= nil
	local cached = nil
	local closed = false
	local parent, root = mirror(moduleScript.Parent)
	local name = moduleScript.Name
	local owner = moduleSources.resolve(moduleScript:GetFullName())
	if owner and owner ~= moduleScript then
		name = ("Jest" .. serial .. "_" .. name):sub(1, 96)
	end
	local retry = false
	local wrappers: { [ModuleScript]: boolean } = {}
	local function release(wrapper: ModuleScript)
		if not wrappers[wrapper] then
			return
		end
		wrappers[wrapper] = nil
		wrapper:Destroy()
	end

	local function loadWrapper(cleanups: { () -> () }?)
		assert(not closed, "Module preparation has been released")
		if cached then
			return cached
		end
		if retry then
			source = wrapModule.wrap(original, nil, true)
			reusable = false
			retry = false
		end
		local wrapper = Instance.new("ModuleScript")
		wrappers[wrapper] = true
		if cleanups and not reusable then
			-- Keep the script name available until the test file's traceback is captured.
			table.insert(cleanups, function()
				release(wrapper)
			end)
		end
		local ok, descriptor = pcall(function()
			wrapper.Name = name
			wrapModule.write(wrapper, source)
			assert(not closed and wrappers[wrapper], "Module preparation has been released")
			wrapper.Parent = parent
			return (require :: (ModuleScript) -> any)(wrapper)
		end)
		if not ok or descriptor == false then
			release(wrapper)
			if reusable and not closed then
				retry = true
				return loadWrapper(cleanups)
			end
			retry = true
			error(descriptor, 0)
		end

		assert(not closed and wrappers[wrapper], "Module preparation has been released")
		if reusable then
			if cached then
				release(wrapper)
				return cached
			end
			cached = descriptor
		end
		return descriptor
	end

	local function execute(
		cleanups: { () -> () }?,
		import: any,
		owner: ModuleScript,
		dataModel: any,
		timers: any?,
		mocks: any?
	)
		local descriptor = cached or loadWrapper(cleanups)
		local mathLibrary: any = math
		if usesMath and mocks then
			mathLibrary = setmetatable({ random = mockFunction(mocks.math.random) }, { __index = math })
		end
		local chunk: Chunk = descriptor.__jestBind(
			import,
			owner,
			dataModel,
			workspace,
			plugin,
			dataModel,
			workspace,
			if timers then timers.delayOverride else delay,
			if timers then timers.tickOverride else tick,
			if timers then timers.timeOverride else time,
			if timers then timers.dateTimeOverride else DateTime,
			if timers then timers.osOverride else os,
			if timers then timers.taskOverride else task,
			mathLibrary,
			if usesPrint and mocks then mockFunction(mocks.print) else print,
			if usesWarn and mocks then mockFunction(mocks.warn) else warn
		)
		onLoad(chunk)
		return chunk()
	end

	local function cleanup()
		closed = true
		cached = nil
		for wrapper in wrappers do
			release(wrapper)
		end
		if root then
			root:Destroy()
		end
	end

	local defaults = { game = game, require = require }
	return execute, defaults, cleanup
end

return prepareModule
