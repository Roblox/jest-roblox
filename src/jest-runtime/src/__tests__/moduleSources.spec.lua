-- ROBLOX NOTE: no upstream
local Packages = script.Parent.Parent.Parent
local JestGlobals = require(Packages.Dev.JestGlobals)
local expect = JestGlobals.expect
local it = JestGlobals.it
local sources = require(script.Parent.Parent.moduleSources)

it("keeps a source registered until both runtimes release it", function()
	local first = sources.register("shared", script)
	local second = sources.register("shared", script)
	first()
	expect(sources.resolve("shared")).toBe(script)
	second()
	expect(sources.resolve("shared")).toBeNil()
end)

it("never resolves an ambiguous source to an arbitrary module", function()
	local first = sources.register("duplicate", script)
	local second = sources.register("duplicate", script.Parent.rbs_fixture)
	expect(function()
		sources.resolve("duplicate")
	end).toThrow("Multiple modules")
	first()
	expect(sources.resolve("duplicate")).toBe(script.Parent.rbs_fixture)
	second()
end)

it("preserves compiler directives and keeps the module body in a separate closure", function()
	local wrap = require(script.Parent.Parent.wrapModule).wrap
	local leading = "--[=[Copyright]=]\n\n --!strict\n\t--!optimize 0\n"
	local source, first = wrap(leading .. "return 1")
	expect(source:sub(1, #leading)).toBe(leading)
	expect(first).toBe(5)
	expect(source).toContain("function(...) return 1")
end)

it("binds every global supported by JestMockGenv", function()
	local bindings = require(script.Parent.Parent.wrapModule).bindings
	for name in require(Packages.JestMockGenv).MOCKABLE_GLOBALS do
		expect(bindings).toContain(name)
	end
end)
