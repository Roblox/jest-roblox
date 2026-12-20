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

local helpersModule = require(CurrentModule.helpers)
local format = helpersModule.format
local formatWithOptions = helpersModule.formatWithOptions

describe("util.format placeholders", function()
	-- ROBLOX deviation START: BigInt, Symbol and numeric separators are not supported; the %s cases are not ported because %s prints through inspect
	it("formats %d", function()
		expect(format("%d")).toBe("%d")
		expect(format("%d", 42.0)).toBe("42")
		expect(format("%d", 42)).toBe("42")
		expect(format("%d", "42")).toBe("42")
		expect(format("%d", "42.0")).toBe("42")
		expect(format("%d", 1.5)).toBe("1.5")
		expect(format("%d", -0.5)).toBe("-0.5")
		expect(format("%d", -0.0)).toBe("-0")
		expect(format("%d", "")).toBe("0")
		expect(format("%d", " -0.000")).toBe("-0")
		expect(format("%d", math.huge)).toBe("Infinity")
		expect(format("%d", -math.huge)).toBe("-Infinity")
		expect(format("%d %d", 42, 43)).toBe("42 43")
		expect(format("%d %d", 42)).toBe("42 %d")
	end)

	it("formats %i", function()
		expect(format("%i")).toBe("%i")
		expect(format("%i", 42.0)).toBe("42")
		expect(format("%i", 42)).toBe("42")
		expect(format("%i", "42")).toBe("42")
		expect(format("%i", "42.0")).toBe("42")
		expect(format("%i", 1.5)).toBe("1")
		expect(format("%i", -0.5)).toBe("-0")
		expect(format("%i", "")).toBe("NaN")
		expect(format("%i", math.huge)).toBe("NaN")
		expect(format("%i", -math.huge)).toBe("NaN")
		expect(format("%i %i", 42, 43)).toBe("42 43")
		expect(format("%i %i", 42)).toBe("42 %i")
	end)

	it("formats %f", function()
		expect(format("%f")).toBe("%f")
		expect(format("%f", 42.0)).toBe("42")
		expect(format("%f", 42)).toBe("42")
		expect(format("%f", "42")).toBe("42")
		expect(format("%f", "-0.0")).toBe("-0")
		expect(format("%f", "42.0")).toBe("42")
		expect(format("%f", 1.5)).toBe("1.5")
		expect(format("%f", -0.5)).toBe("-0.5")
		expect(format("%f", math.pi)).toBe("3.141592653589793")
		expect(format("%f", "")).toBe("NaN")
		expect(format("%f", math.huge)).toBe("Infinity")
		expect(format("%f", -math.huge)).toBe("-Infinity")
		expect(format("%f %f", 42, 43)).toBe("42 43")
		expect(format("%f %f", 42)).toBe("42 %f")
	end)
	-- ROBLOX deviation END

	it("formats %j", function()
		expect(format("%j")).toBe("%j")
		expect(format("%j", 42)).toBe("42")
		expect(format("%j", "42")).toBe('"42"')
		expect(format("%j %j", 42, 43)).toBe("42 43")
		expect(format("%j %j", 42)).toBe("42 %j")
		local o = {}
		o.o = o
		expect(format("%j", o)).toBe("[Circular]")
	end)

	-- ROBLOX deviation START: strings print with double quotes, functions as [function name] and empty tables as []
	local function func() end
	local obj = { foo = "bar", foobar = 1, func = func }

	it("formats %o and %O", function()
		expect(format("%o")).toBe("%o")
		expect(format("%o", 42)).toBe("42")
		expect(format("%o", "foo")).toBe('"foo"')
		expect(format("%O %O", obj)).toBe('{ foo: "bar", foobar: 1, func: [function func] } %O')
		expect(format("o: %o, a: %O", {}, {})).toBe("o: [], a: []")
		expect(format("o: %o, a: %o", {})).toBe("o: [], a: %o")
		expect(format("o: %O, a: %O")).toBe("o: %O, a: %O")
	end)
	-- ROBLOX deviation END

	-- ROBLOX deviation: test not included in upstream
	it("prints %o 4 levels and %O 2 levels below the top table", function()
		expect(format("%o", { a = { b = { c = { d = { e = 1 } } } } })).toBe("{ a: { b: { c: { d: { e: 1 } } } } }")
		expect(format("%o", { a = { b = { c = { d = { e = { f = 1 } } } } } })).toBe(
			"{ a: { b: { c: { d: { e: [Object] } } } } }"
		)
		expect(format("%O", { a = { b = { c = 1 } } })).toBe("{ a: { b: { c: 1 } } }")
		expect(format("%O", { a = { b = { c = { d = 1 } } } })).toBe("{ a: { b: { c: [Object] } } }")
		expect(formatWithOptions({ depth = 5 }, "%O", { a = { b = { c = { d = 1 } } } })).toBe(
			"{ a: { b: { c: { d: 1 } } } }"
		)
	end)

	it("formats mixed placeholders", function()
		expect(format("%%s%s", "foo")).toBe("%sfoo")
		expect(format("%s:%s")).toBe("%s:%s")
		expect(format("%s:%s", "foo")).toBe("foo:%s")
		expect(format("%s:%i", "foo")).toBe("foo:%i")
		expect(format("%s:%f", "foo")).toBe("foo:%f")
		expect(format("%s:%s", "foo", "bar")).toBe("foo:bar")
		expect(format("%s:%s", "foo", "bar", "baz")).toBe("foo:bar baz")
		expect(format("%%%s%%", "hi")).toBe("%hi%")
		expect(format("%%%s%%%%", "hi")).toBe("%hi%%")
		expect(format("%sbc%%def", "a")).toBe("abc%def")
		expect(format("%d:%d", 12, 30)).toBe("12:30")
		expect(format("%d:%d", 12)).toBe("12:%d")
		expect(format("%d:%d")).toBe("%d:%d")
		expect(format("%i:%i", 12, 30)).toBe("12:30")
		expect(format("%i:%i", 12)).toBe("12:%i")
		expect(format("%i:%i")).toBe("%i:%i")
		expect(format("%f:%f", 12, 30)).toBe("12:30")
		expect(format("%f:%f", 12)).toBe("12:%f")
		expect(format("%f:%f")).toBe("%f:%f")
		-- ROBLOX deviation: empty tables encode as []
		expect(format("o: %j, a: %j", {}, {})).toBe("o: [], a: []")
		expect(format("o: %j, a: %j", {})).toBe("o: [], a: %j")
		expect(format("o: %j, a: %j")).toBe("o: %j, a: %j")
	end)

	it("leaves invalid placeholders as they are", function()
		expect(format("a% b", "x")).toBe("a% b x")
		expect(format("percent: %d%, fraction: %d", 10, 0.1)).toBe("percent: 10%, fraction: 0.1")
		expect(format("abc%", 1)).toBe("abc% 1")
	end)

	it("appends additional arguments", function()
		expect(format("%i", 1, "number")).toBe("1 number")
		-- ROBLOX deviation: functions print as [function name]
		expect(format("%i", 1, func)).toBe("1 [function func]")
	end)

	it("formats %c", function()
		expect(format("%c")).toBe("%c")
		expect(format("%cab")).toBe("%cab")
		expect(format("%cab", "color: blue")).toBe("ab")
		expect(format("%cab", "color: blue", "c")).toBe("ab c")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("formats each placeholder type", function()
		expect(format("%o", { a = 1 })).toBe("{ a: 1 }")
		expect(format("%O", { a = 1 })).toBe("{ a: 1 }")
		expect(format("%j", { a = 1 })).toBe('{"a":1}')
		expect(format("%c", "color: red")).toBe("")
		expect(format("%s %i %s", "a", 1, "b")).toBe("a 1 b")
		expect(format("%d", "abc")).toBe("NaN")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("keeps unknown placeholders and appends rest arguments", function()
		expect(format("%x", 1)).toBe("%x 1")
		expect(format("%s", "a", "b")).toBe("a b")
		expect(format("%s", "a", 1)).toBe("a 1")
		expect(format("%d", true)).toBe("1")
		expect(format("%d", " 12 ")).toBe("12")
		expect(format("%d", "0x1A")).toBe("26")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("parses numbers like util.format", function()
		expect(format("100%%")).toBe("100%%")
		expect(format("%i", -0)).toBe("0")
		expect(format("%f", -0)).toBe("0")
		expect(format("%i", "+7")).toBe("7")
		expect(format("%i", "  7")).toBe("7")
		expect(format("%f", "  1.5")).toBe("1.5")
		expect(format("%i", "0x1A")).toBe("26")
		expect(format("%i", "0x")).toBe("NaN")
		expect(format("%f", ".5")).toBe("0.5")
		expect(format("%f", "1e3")).toBe("1000")
		expect(format("%d %d", nil, 1)).toBe("NaN 1")
		expect(format("%d", {})).toBe("NaN")
		expect(format("%d", "  ")).toBe("0")
		expect(format("%d", "-Infinity")).toBe("-Infinity")
		expect(format("%d", "0b101")).toBe("5")
		expect(format("%d", "0o17")).toBe("15")
		expect(format("%d", "inf")).toBe("NaN")
		expect(format("%d", "infinity")).toBe("NaN")
		expect(format("%d", "-0x10")).toBe("NaN")
		expect(format("%d", "+0x10")).toBe("NaN")
		expect(format("%d", "0x1p4")).toBe("NaN")
		expect(format("%d", "0b2")).toBe("NaN")
		expect(format("%d", "1e")).toBe("NaN")
	end)

	-- ROBLOX deviation: test not included in upstream; Luau prints nil where Node prints undefined
	it("formats a nil argument in the middle", function()
		expect(format("%s %s", nil, "b")).toBe("nil b")
	end)

	-- ROBLOX deviation: test not included in upstream
	it("uses the inspect options for %s and %O", function()
		expect(format("%s", { a = { b = 1 } })).toBe("{ a: { b: 1 } }")
		expect(formatWithOptions({ depth = 1 }, "%s", { a = { b = 1 } })).toBe("{ a: [Object] }")
		local options = {}
		expect(formatWithOptions(options, "%O", { a = { b = { c = 1 } } })).toBe("{ a: { b: { c: 1 } } }")
		expect(formatWithOptions(options, "%o", { a = 1 })).toBe("{ a: 1 }")
		expect(options).toEqual({})
	end)
end)
