--!nolint DeprecatedApi
-- Preserve the legacy delay global for internal modules without fake timers.
-- ROBLOX NOTE: no upstream

type Environment = { [string]: any }
type Chunk = (...any) -> ...any
type Execute = (Environment, { () -> () }?) -> ...any
type OnLoad = (Chunk) -> ()

local moduleSources = require(script.Parent.moduleSources)
local wrapModule = require(script.Parent.wrapModule)
local bindings = wrapModule.bindings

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
	local source, _, serial, reusable = wrapModule.wrap(moduleScript.Source, plans)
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
			source = wrapModule.wrap(moduleScript.Source, nil)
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

	local function execute(environment: Environment, cleanups: { () -> () }?)
		local descriptor = loadWrapper(cleanups)
		local args = table.create(#bindings)
		for i, key in bindings do
			args[i] = environment[key]
		end
		local chunk: Chunk = descriptor.__jestBind(table.unpack(args, 1, #bindings)).__jestRun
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

	local defaults = {
		game = game,
		workspace = workspace,
		plugin = plugin,
		require = require,
		math = math,
		print = print,
		warn = warn,
		delay = delay,
		tick = tick,
		time = time,
		DateTime = DateTime,
		os = os,
		task = task,
	}
	return execute, defaults, cleanup
end

return prepareModule
