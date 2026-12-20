-- ROBLOX upstream: https://github.com/nodejs/node/blob/v16.15.0/test/parallel/test-util-format.js
--[[
// Copyright Joyent, Inc. and other Node contributors.
//
// Permission is hereby granted, free of charge, to any person obtaining a
// copy of this software and associated documentation files (the
// "Software"), to deal in the Software without restriction, including
// without limitation the rights to use, copy, modify, merge, publish,
// distribute, sublicense, and/or sell copies of the Software, and to permit
// persons to whom the Software is furnished to do so, subject to the
// following conditions:
//
// The above copyright notice and this permission notice shall be included
// in all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
// OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN
// NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
// DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
// OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE
// USE OR OTHER DEALINGS IN THE SOFTWARE.
]]

local CurrentModule = script.Parent.Parent
local Packages = CurrentModule.Parent

local JestGlobals = require(Packages.Dev.JestGlobals)
local expect = JestGlobals.expect
local describe = JestGlobals.describe
local it = JestGlobals.it

local format = require(CurrentModule.table.format)

-- ROBLOX deviation START: BigInt, Symbol, numeric separators and trailing arguments are not supported; NaN prints as nan and Infinity as inf, like %d
describe("%i", function()
	it("formats like util.format", function()
		expect(format("%i")).toBe("%i")
		expect(format("%i", 42.0)).toBe("42")
		expect(format("%i", 42)).toBe("42")
		expect(format("%i", "42")).toBe("42")
		expect(format("%i", "42.0")).toBe("42")
		expect(format("%i", 1.5)).toBe("1")
		expect(format("%i", -0.5)).toBe("-0")
		expect(format("%i", "")).toBe("nan")
		expect(format("%i", math.huge)).toBe("nan")
		expect(format("%i", -math.huge)).toBe("nan")
		expect(format("%i %i", 42, 43)).toBe("42 43")
		expect(format("%i %i", 42)).toBe("42 %i")
		expect(format("%i:%i", 12, 30)).toBe("12:30")
		expect(format("%i:%i", 12)).toBe("12:%i")
		expect(format("%i:%i")).toBe("%i:%i")
		expect(format("%s:%i", "foo")).toBe("foo:%i")
		-- ROBLOX deviation: test not included in upstream
		expect(format("%i", -0)).toBe("0")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("parses like Number.parseInt", function()
		expect(format("%i", "0x1A")).toBe("26")
		expect(format("%i", "-0XfF")).toBe("-255")
		expect(format("%i", "0x")).toBe("nan")
		expect(format("%i", " \t\n+7")).toBe("7")
		expect(format("%i", "-0")).toBe("-0")
		expect(format("%i", "42px")).toBe("42")
		expect(format("%i", "1e3")).toBe("1")
		expect(format("%i", 1e21)).toBe("1")
		expect(format("%i", "Infinity")).toBe("nan")
		expect(format("%i", "abc")).toBe("nan")
		expect(format("%i", true)).toBe("nan")
		expect(format("%i", {})).toBe("nan")
	end)
end)

describe("%f", function()
	it("formats like util.format", function()
		expect(format("%f")).toBe("%f")
		expect(format("%f", 42.0)).toBe("42")
		expect(format("%f", 42)).toBe("42")
		expect(format("%f", "42")).toBe("42")
		expect(format("%f", "-0.0")).toBe("-0")
		expect(format("%f", "42.0")).toBe("42")
		expect(format("%f", 1.5)).toBe("1.5")
		expect(format("%f", -0.5)).toBe("-0.5")
		expect(format("%f", math.pi)).toBe("3.141592653589793")
		expect(format("%f", "")).toBe("nan")
		expect(format("%f", math.huge)).toBe("inf")
		expect(format("%f", -math.huge)).toBe("-inf")
		expect(format("%f %f", 42, 43)).toBe("42 43")
		expect(format("%f %f", 42)).toBe("42 %f")
		expect(format("%f:%f", 12, 30)).toBe("12:30")
		expect(format("%f:%f", 12)).toBe("12:%f")
		expect(format("%f:%f")).toBe("%f:%f")
		expect(format("%s:%f", "foo")).toBe("foo:%f")
		-- ROBLOX deviation: test not included in upstream
		expect(format("%f", -0)).toBe("0")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("parses like Number.parseFloat", function()
		expect(format("%f", ".5")).toBe("0.5")
		expect(format("%f", "-.5e-1")).toBe("-0.05")
		expect(format("%f", "1.5e1px")).toBe("15")
		expect(format("%f", "1e")).toBe("1")
		expect(format("%f", "1e+")).toBe("1")
		expect(format("%f", " \t+Infinity")).toBe("inf")
		expect(format("%f", "-Infinityx")).toBe("-inf")
		expect(format("%f", "42px")).toBe("42")
		expect(format("%f", "abc")).toBe("nan")
		expect(format("%f", ".")).toBe("nan")
	end)
end)
-- ROBLOX deviation END

-- ROBLOX deviation START: strings print with double quotes, functions as [function name], tables as [] or [1, 2] with at most 10 items on one line, %o shows no hidden properties, and nestedObj2 is not ported
local function func() end
local obj = { foo = "bar", foobar = 1, func = func }
local nestedObj = { foo = "bar", foobar = { foo = "bar", func = func } }

describe("%o", function()
	it("formats like util.format", function()
		expect(format("%o")).toBe("%o")
		expect(format("%o", 42)).toBe("42")
		expect(format("%o", "foo")).toBe('"foo"')
		expect(format("%o", obj)).toBe('{ foo: "bar", foobar: 1, func: [function func] }')
		expect(format("%o", nestedObj)).toBe('{ foo: "bar", foobar: { foo: "bar", func: [function func] } }')
		expect(format("%o %o", obj)).toBe('{ foo: "bar", foobar: 1, func: [function func] } %o')
		expect(format("o: %o, a: %O", {}, {})).toBe("o: [], a: []")
		expect(format("o: %o, a: %o", {})).toBe("o: [], a: %o")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("prints 5 levels deep", function()
		expect(format("%o", { a = { b = { c = { d = { e = 1 } } } } })).toBe("{ a: { b: { c: { d: { e: 1 } } } } }")
		expect(format("%o", { a = { b = { c = { d = { e = { f = 1 } } } } } })).toBe(
			"{ a: { b: { c: { d: { e: [Object] } } } } }"
		)
	end)
end)

describe("%O", function()
	it("formats like util.format", function()
		expect(format("%O")).toBe("%O")
		expect(format("%O", 42)).toBe("42")
		expect(format("%O", "foo")).toBe('"foo"')
		expect(format("%O", obj)).toBe('{ foo: "bar", foobar: 1, func: [function func] }')
		expect(format("%O", nestedObj)).toBe('{ foo: "bar", foobar: { foo: "bar", func: [function func] } }')
		expect(format("%O %O", obj, obj)).toBe(
			'{ foo: "bar", foobar: 1, func: [function func] } { foo: "bar", foobar: 1, func: [function func] }'
		)
		expect(format("%O %O", obj)).toBe('{ foo: "bar", foobar: 1, func: [function func] } %O')
		expect(format("o: %O, a: %O")).toBe("o: %O, a: %O")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("prints 3 levels deep", function()
		expect(format("%O", { a = { b = { c = 1 } } })).toBe("{ a: { b: { c: 1 } } }")
		expect(format("%O", { a = { b = { c = { d = 1 } } } })).toBe("{ a: { b: { c: [Object] } } }")
	end)
end)
-- ROBLOX deviation END

-- ROBLOX deviation: test not included in upstream
it("fills each placeholder with its own argument", function()
	expect(format("%i %f %o %O %s", "x", "y", 1, 2, "z")).toBe("nan nan 1 2 z")
	expect(format("%s %i %d %f %j", "a", 1.5, 2, "3.5", { 4 })).toBe("a 1 2 3.5 [4]")
end)
