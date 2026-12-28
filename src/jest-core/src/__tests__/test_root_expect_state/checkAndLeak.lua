local Packages = script.Parent.Parent.Parent.Parent
local JestGlobals = require(Packages.Dev.JestGlobals)
local afterAll = JestGlobals.afterAll
local expect = JestGlobals.expect
local it = JestGlobals.it

local currentTestName = expect.getState().currentTestName
local leakedMatcher = (expect(1) :: any).toBeFromTestFile

expect.extend({
	toBeFromTestFile = function()
		return { pass = true }
	end,
})

it("counts only its own assertions", function()
	expect.assertions(1)
	expect(1).toBe(1)
end)

it("starts without a current test", function()
	expect(currentTestName).toBeNil()
end)

it("has only the matchers from its setup files", function()
	expect(leakedMatcher).toBeNil();
	(expect(1) :: any).toBeFromSetup()
end)

afterAll(function()
	expect(1).toBe(1)
end)

return {}
