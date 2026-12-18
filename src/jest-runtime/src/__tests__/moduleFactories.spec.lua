-- ROBLOX NOTE: no upstream
local Packages = script.Parent.Parent.Parent
local JestGlobals = require(Packages.Dev.JestGlobals)
local it = JestGlobals.it
local expect = JestGlobals.expect
local loader = require(script.Parent.Parent.moduleLoader)
local sources = require(script.Parent.Parent.moduleSources)
local wrapModule = require(script.Parent.Parent.wrapModule)

it("reuses compiled code while keeping module writes and closures separate", function()
	local target = Instance.new("ModuleScript")
	target.Name = "Factory"
	local text = "count = 0; return function() count += 1; return count end, function() return 42 end"
	target.Source = text
	local hash = "a09db714b41e4b740bc2a986076f038cdad7fffbb07af03678fd0a16c48bac88"
	local plan = {
		globals = { "count" },
		positions = { assert(text:find(" count +", 1, true)), (assert(text:find(" return 42", 1, true))) },
	}
	local execute, defaults, release = loader.prepare(target, { [hash] = plan })
	local cleanups = {}
	local a, p = execute(cleanups, defaults.require, target, defaults.game)
	expect(a()).toBe(1)
	local write = wrapModule.write
	wrapModule.write = function()
		error("unexpected second compilation")
	end
	local ok, b, q = pcall(execute, cleanups, defaults.require, target, defaults.game)
	wrapModule.write = write
	assert(ok, tostring(b))
	expect(#cleanups).toBe(0)
	expect(a()).toBe(2)
	expect(b()).toBe(1)
	expect(p).never.toBe(q)
	expect(p()).toBe(42)
	local source = debug.info(p, "s")
	expect(sources.resolve(source)).toBe(target)
	release()
	release()
	expect(sources.resolve(source)).toBeNil()
	expect(function()
		execute({}, defaults.require, target, defaults.game)
	end).toThrow("released")
	local run, freshDefaults, close = loader.prepare(target)
	local freshCleanups = {}
	run(freshCleanups, freshDefaults.require, target, freshDefaults.game)
	expect(#freshCleanups).toBe(1)
	close()
	target:Destroy()
end)

it("keeps writes to inherited globals on the fresh path", function()
	local target = Instance.new("ModuleScript")
	target.Name = "Inherited"
	target.Source = "local original = string; string = nil; return string == original"
	local hash = "0955cc9b5ed107f5cf67bd3624f4fc0496fa1583fa1da4537f5f1203d1c51615"
	local execute, defaults, release = loader.prepare(target, { [hash] = { globals = { "string" }, positions = {} } })
	local cleanups = {}
	expect(execute(cleanups, defaults.require, target, defaults.game)).toBe(true)
	expect(#cleanups).toBe(1)
	release()
	target:Destroy()
end)

it("binds each evaluation independently, including nested pure callbacks", function()
	local target = Instance.new("ModuleScript")
	local text = "return function() return function() end end, script, require"
	target.Source = text
	local hash = "26fb579e168da236c78c38303d687ee1e2626e2ca47034970e012f963310d032"
	local plan = {
		globals = {},
		positions = { assert(text:find(" return function", 1, true)), (assert(text:find(" end", 1, true))) },
	}
	local execute, _, release = loader.prepare(target, { [hash] = plan })
	local cleanups = {}
	for _ = 1, 2 do
		local env = { script = target, require = function() end }
		local make, owner, import = execute(cleanups, env.require, env.script, game)
		expect(owner).toBe(env.script)
		expect(import).toBe(env.require)
		expect(make()).never.toBe(make())
	end
	expect(#cleanups).toBe(0)
	release()
	target:Destroy()
end)

it("falls back to a fresh copy for an invalid plan", function()
	local target = Instance.new("ModuleScript")
	target.Source = "return 42"
	local hash = "e115c9b995f74018636bff111f65edb17dc88607987af947e055b0736097ff6e"
	for _, position in { 0, 3 } do
		local plan = { globals = {}, positions = { position } }
		local execute, defaults, release = loader.prepare(target, { [hash] = plan })
		local cleanups = {}
		expect(execute(cleanups, defaults.require, target, defaults.game)).toBe(42)
		expect(#cleanups).toBe(1)
		release()
	end
	target:Destroy()
end)

it("finds a packaged index automatically and rejects stale entries", function()
	local folder = Instance.new("Folder")
	local index = Instance.new("Folder")
	index.Name = "FactoryIndex"
	index.Parent = folder
	local bucket = Instance.new("StringValue")
	bucket.Name = "e1"
	bucket.Value = '{"e115c9b995f74018636bff111f65edb17dc88607987af947e055b0736097ff6e":{"globals":[],"positions":[]}}'
	bucket.Parent = index
	local copy = script.Parent.Parent.wrapModule:Clone()
	copy.Parent = folder
	local wrapper = (require :: (ModuleScript) -> any)(copy)
	local _, _, _, matched = wrapper.wrap("return 42")
	local _, _, _, stale = wrapper.wrap("return 43")
	folder:Destroy()
	expect(matched).toBe(true)
	expect(stale).toBe(false)
end)

it("passes new bindings to retained callbacks and follows mock resets", function()
	local target = Instance.new("ModuleScript")
	local text = "return function(...) return script, require, math.random(), print(), warn(), tick(), ... end"
	target.Source = text
	local hash = game:GetService("EncodingService"):ComputeStringHash(text, Enum.HashAlgorithm.Sha256)
	if #hash == 32 then
		hash = hash:gsub(".", function(b)
			return string.format("%02x", string.byte(b))
		end)
	end
	local plan = { globals = {}, positions = { (assert(text:find(" return script", 1, true))) } }
	local run, _, close = loader.prepare(target, { [hash:lower()] = plan })
	local cleanups = {}
	local function call(n: number)
		local mock = {
			_maybeMock = function()
				return n
			end,
		}
		local mocks = { math = { random = mock }, print = mock, warn = mock }
		local timers = {
			tickOverride = function()
				return n * 10
			end,
		}
		local import = function()
			return n
		end
		local read = run(cleanups, import, target, game, timers, mocks)
		return read, mock, import
	end
	local first, mock, import = call(1)
	local second = call(2)
	mock._maybeMock = function()
		return 3
	end
	local scriptArg, requireArg, random, log, warning, clock, arg = first(42)
	expect(scriptArg).toBe(target)
	expect(requireArg).toBe(import)
	expect(random).toBe(3)
	expect(log).toBe(3)
	expect(warning).toBe(3)
	expect(clock).toBe(10)
	expect(arg).toBe(42)
	local _, _, other = second()
	expect(other).toBe(2)
	expect(#cleanups).toBe(0)
	close()
	target:Destroy()
end)
