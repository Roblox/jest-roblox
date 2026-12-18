local CurrentModule = script.Parent.Parent
local Packages = CurrentModule.Parent

local JestGlobals = require(Packages.Dev.JestGlobals)
local afterAll = JestGlobals.afterAll
local beforeAll = JestGlobals.beforeAll
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it

local JestConfig = require(Packages.Dev.JestConfig)

local Runtime = require(CurrentModule)
local rbsNativeErrors = require(script.Parent["rbs_native_errors.global"])

type FIXME_ANALYZE = any

it("should not allow ModuleScripts returning zero values", function()
	expect(function()
		local _requireZero = require(script.Parent["requireZero.roblox"]) :: any
	end).toThrow("ModuleScripts must return exactly one value")
end)

it("should allow ModuleScripts returning nil", function()
	expect(function()
		require(script.Parent["requireNil.roblox"])
	end).never.toThrow()
end)

it("should allow ModuleScripts returning value", function()
	expect(function()
		require(script.Parent["requireOne.roblox"])
	end).never.toThrow()
end)

it("should not allow ModuleScripts returning two values", function()
	expect(function()
		require(script.Parent["requireTwo.roblox"])
	end).toThrow("ModuleScripts must return exactly one value")
end)

it("should not override module function environment for another runtime", function()
	local loadedModuleFns = {}
	local first = Runtime.new(JestConfig.projectDefaults, loadedModuleFns)
	local second = Runtime.new(JestConfig.projectDefaults, loadedModuleFns)
	local target = script.Parent["returnRequire.roblox"]

	local readFirst = first:requireModule(target)
	local firstRequire = readFirst()
	local prepared = loadedModuleFns[target]
	local readSecond = second:requireModule(target)

	expect(prepared).toBeDefined()
	expect(loadedModuleFns[target]).toBe(prepared)
	expect(readFirst()).toBe(firstRequire)
	expect(readSecond()).never.toBe(firstRequire)

	first:teardown()
	second:teardown()
	if prepared[3] then
		prepared[3]()
	end
end)

it("passes the runner's plans to the shared module cache", function()
	local target = script.Parent["returnRequire.roblox"]
	local hash = "3dddde8df63c404543f156b364d44655f6d2f693da1a590bf7563bce1d87e8ad"
	local plan = { globals = {}, positions = { (assert(target.Source:find("\n", 1, true))) } }
	local cache = {}
	local runtime = Runtime.new(JestConfig.projectDefaults, cache, { [hash] = plan })
	local read = runtime:requireModule(target)
	local prepared = cache[target]
	local cleanups = {}
	local readAgain = prepared[1](prepared[2], cleanups)
	expect(#cleanups).toBe(0)
	expect(readAgain()).never.toBe(read())
	runtime:teardown()
	prepared[3]()
end)

it("preserves script, varargs and private globals across isolation and reset", function()
	local target = script.Parent.isolatedGlobals
	local first = require(target)
	expect(first.owner).toBe(target)
	expect(first.arguments).toBe(0)
	first.write(7)
	JestGlobals.jest.isolateModules(function()
		local isolated = require(target)
		expect(isolated.read()).toBe(0)
		isolated.write(42)
	end)
	expect(first.read()).toBe(7)
	JestGlobals.jest.resetModules()
	expect(require(target).read()).toBe(0)
	expect(first.read()).toBe(7)
end)

describe("require by string", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local clone: Instance?

	beforeAll(function()
		clone = script.Parent.rbs_fixture:Clone()
		assert(clone, "failed to clone rbs_fixture")
		clone.Name = "RbsTestFixture"
		clone.Parent = ReplicatedStorage
	end)

	afterAll(function()
		if clone then
			clone:Destroy()
		end
	end)

	it("resolves calls made by a natively required helper", function()
		local call = require(script.Parent.test_rbs["callNative.global"])
		local actual, restore = call(JestGlobals.jest)
		expect(require(script.Parent.test_rbs.sibling).name).toBe("native mock")
		restore()
		expect(require(script.Parent.test_rbs.sibling)).toBe(actual)
		JestGlobals.jest.resetModules()
	end)

	it("keeps original line numbers after a license and a directive", function()
		local fail = require(script.Parent.sourceLine)
		local ok, message = pcall(fail :: FIXME_ANALYZE)
		expect(ok).toBe(false)
		expect(tostring(message)).toContain(":5:")
	end)

	it("keeps relative mock paths separate for identical modules with the same full name", function()
		local first = script.Parent.test_rbs:Clone()
		local second = script.Parent.test_rbs:Clone()
		local requireClone = require :: FIXME_ANALYZE
		local callFirst = requireClone(first.mockCaller)
		local callSecond = requireClone(second.mockCaller)
		local _, actualFirst = callFirst(JestGlobals.jest)
		local _, actualSecond = callSecond(JestGlobals.jest)
		expect(actualFirst).toBe(requireClone(first.sibling))
		expect(actualSecond).toBe(requireClone(second.sibling))
		expect(actualFirst).never.toBe(actualSecond)
		first:Destroy()
		second:Destroy()
	end)

	it("resolves mock, requireActual and unmock relative to the helper calling jest", function()
		local callFromHelper = require(script.Parent.test_rbs.mockCaller)
		local mocked, actual, restored = callFromHelper(JestGlobals.jest)
		expect(mocked.name).toBe("mock")
		expect(actual.location).toBe("test_rbs")
		expect(restored).toBe(actual)
	end)

	it("should resolve a sibling module via relative string path", function()
		local result = (require :: any)("./rbs_fixture")
		expect(result.name).toBe("rbs_fixture")
		expect(result.location).toBe("__tests__")
	end)

	it("should resolve a nested child via multi-part path", function()
		local result = (require :: any)("./test_rbs/sibling")
		expect(result.name).toBe("sibling")
		expect(result.location).toBe("test_rbs")
	end)

	it("should resolve a deeply nested module", function()
		local result = (require :: any)("./test_rbs/nested/deep")
		expect(result.name).toBe("deep")
		expect(result.location).toBe("test_rbs/nested")
	end)

	it("should resolve an ascending path via ../ prefix", function()
		local result = (require :: any)("../__tests__/rbs_fixture")
		expect(result.name).toBe("rbs_fixture")
		expect(result.location).toBe("__tests__")
	end)

	it("should resolve @self paths to a child of the calling script", function()
		local runtime = Runtime.new(JestConfig.projectDefaults)
		local result = runtime:requireModule(script.Parent.test_rbs.self_test)
		expect(result.name).toBe("self_child")
	end)

	it("should resolve @game paths from the game root", function()
		local result = (require :: any)("@game/ReplicatedStorage/RbsTestFixture")
		expect(result.name).toBe("rbs_fixture")
	end);

	(it.each :: FIXME_ANALYZE)({
		{ "@rbx/ThisWillNeverExist", rbsNativeErrors.rbx :: string },
		{ "@std/ThisWillNeverExist", rbsNativeErrors.std :: string },
	})("should pass %s through to native require", function(path, expectedError)
		expect(function()
			(require :: any)(path)
		end).toThrow(expectedError)
	end)

	it("should throw a resolution error for nonexistent paths", function()
		expect(function()
			(require :: any)("./nonExistentModule")
		end).toThrow("could not resolve")
	end)
end)
