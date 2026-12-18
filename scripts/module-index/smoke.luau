-- Run in a freshly built test place with Studio's RunScript task.
_G.__DEV__ = true
_G.__ROACT_17_MOCK_SCHEDULER__ = true
_G.__ROACT_17_INLINE_ACT__ = true
local packages = game.ReplicatedStorage.Packages
for _, item in packages.TestRoot:GetChildren() do
	item.Parent = packages
end

local runtime = packages.JestRuntime
local target = runtime.__tests__["returnRequire.roblox"]
local wrapper = require(runtime.wrapModule)
local _, _, _, indexed = wrapper.wrap(target.Source)
assert(indexed, "Expected an indexed test module")
local Runtime = require(runtime)
local config = require(packages.JestConfig).projectDefaults
local cache = {}
local first = Runtime.new(config, cache)
local second = Runtime.new(config, cache)
local writes = 0
local write = wrapper.write
wrapper.write = function(...)
	writes += 1
	return write(...)
end
local ok, reason = pcall(function()
	local read = first:requireModule(target)
	local initial = read()
	local other = second:requireModule(target)
	assert(read() == initial and other() ~= initial, "require leaked between test files")
	assert(writes == 1, "Expected exactly one wrapper compilation")
end)
wrapper.write = write
first:teardown()
second:teardown()
if cache[target] then
	cache[target][3]()
end
assert(ok, tostring(reason))
print("Two independent imports, one compiled wrapper")

local jest = require(packages.Jest)
local status, result = jest.runCLI(packages, {
	ci = true,
	updateSnapshot = false,
	testPathPattern = "JestRuntime",
}, { packages }):awaitStatus()
assert(status == "Resolved", tostring(result))
local results = result.results
assert(results.success and results.numPassedTests > 0)
print("JestRuntime passed", results.numPassedTests)
