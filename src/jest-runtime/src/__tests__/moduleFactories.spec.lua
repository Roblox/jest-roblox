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
	local a, p = execute(defaults, cleanups)
	expect(a()).toBe(1)
	local write = wrapModule.write
	wrapModule.write = function()
		error("unexpected second compilation")
	end
	local ok, b, q = pcall(execute, defaults, cleanups)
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
		execute(defaults, {})
	end).toThrow("released")
	local run, freshDefaults, close = loader.prepare(target)
	local freshCleanups = {}
	run(freshDefaults, freshCleanups)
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
	expect(execute(defaults, cleanups)).toBe(true)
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
		local env = { script = {}, require = function() end }
		local make, owner, import = execute(env, cleanups)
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
		expect(execute(defaults, cleanups)).toBe(42)
		expect(#cleanups).toBe(1)
		release()
	end
	target:Destroy()
end)
