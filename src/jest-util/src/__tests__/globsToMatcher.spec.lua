-- ROBLOX upstream: https://github.com/facebook/jest/tree/v28.0.0/packages/jest-util/src/__tests__/globsToMatcher.test.ts

--[[*
 * Copyright (c) Facebook, Inc. and its affiliates. All Rights Reserved.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 ]]

local CurrentModule = script.Parent.Parent
local Packages = CurrentModule.Parent
local JestGlobals = require(Packages.Dev.JestGlobals)
local expect = JestGlobals.expect
local it = JestGlobals.it

--[[
		ROBLOX deviation: not using micromatch. Inlining results of calls to micromatch
		original code:
		import micromatch = require('micromatch');
	]]

local globsToMatcher = require(CurrentModule.globsToMatcher).default

it("works like micromatch with only positive globs", function()
	local globs = { "**/*.test.js", "**/*.test.jsx" }
	local matcher = globsToMatcher(globs)

	expect(matcher("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js"], globs).length > 0
			]]
		false
	)
	expect(matcher("some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.test.js"], globs).length > 0
			]]
		true
	)
end)

it("works like micromatch with a mix of overlapping positive and negative globs", function()
	local globs = { "**/*.js", "!**/*.test.js", "**/*.test.js" }
	local matcher = globsToMatcher(globs)

	expect(matcher("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js"], globs).length > 0
			]]
		true
	)
	expect(matcher("some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.test.js"], globs).length > 0
			]]
		true
	)
	local globs2 = { "**/*.js", "!**/*.test.js", "**/*.test.js", "!**/*.test.js" }
	local matcher2 = globsToMatcher(globs2)

	expect(matcher2("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js" }, globs2).length > 0
			]]
		true
	)
	expect(matcher2("some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.test.js" }, globs2).length > 0
			]]
		false
	)
end)

it("works like micromatch with only negative globs", function()
	local globs = { "!**/*.test.js", "!**/*.test.jsx" }
	local matcher = globsToMatcher(globs)

	expect(matcher("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js"], globs).length > 0
			]]
		true
	)
	expect(matcher("some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.test.js"], globs).length > 0
			]]
		false
	)
end)

it("works like micromatch with empty globs", function()
	local globs = {}
	local matcher = globsToMatcher(globs)

	expect(matcher("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js"], globs).length > 0
			]]
		false
	)
	expect(matcher("some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.test.js"], globs).length > 0
			]]
		false
	)
end)

it("works like micromatch with pure negated extglobs", function()
	local globs = { "**/*.js", "!(some-module.test.js)" }
	local matcher = globsToMatcher(globs)

	expect(matcher("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js"], globs).length > 0
			]]
		true
	)
	expect(matcher("some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.test.js"], globs).length > 0
			]]
		false
	)
end)

it("works like micromatch with negated extglobs", function()
	local globs = { "**/*.js", "!(tests|coverage)/*.js" }
	local matcher = globsToMatcher(globs)

	expect(matcher("some-module.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["some-module.js"], globs).length > 0
			]]
		false
	)
	expect(matcher("tests/some-module.test.js")).toBe(
		--[[
				ROBLOX deviation: inline micromatch expected result
				original code:
				micromatch(["tests/some-module.test.js"], globs).length > 0
			]]
		false
	)
end)

-- ROBLOX deviation START: SearchSource appends an optional Lua extension to testMatch
JestGlobals.afterEach(function()
	JestGlobals.jest.restoreAllMocks()
end)

it("skips picomatch for unrelated literal test filenames", function()
	local picomatch = require(Packages.Picomatch)
	local matcher = globsToMatcher({ "**/alpha-beta.test?(.lua|.luau)", "**/tests/other_file-2.test?(.lua|.luau)" })
	local spy = JestGlobals.jest.spyOn(picomatch, "test")

	expect(matcher("alpha-beta.test")).toBe(true)
	expect(matcher("src/tests/unrelated.test.lua")).toBe(false)
	expect(spy).toHaveBeenCalledTimes(1)
end)

it("keeps the full path and optional Lua extension significant for literal test paths", function()
	local matcher = globsToMatcher({ "**/tests/nested/alpha-beta.test?(.lua|.luau)" })

	expect(matcher("src/tests/nested/alpha-beta.test")).toBe(true)
	expect(matcher("src/tests/nested/alpha-beta.test.lua")).toBe(true)
	expect(matcher("src/tests/nested/alpha-beta.test.luau")).toBe(true)
	expect(matcher("src/other/nested/alpha-beta.test")).toBe(false)
	expect(matcher("src/tests/nested/alpha-beta.test.bak")).toBe(false)
	expect(matcher("src/tests/nested/unrelated.test")).toBe(false)
end)

it("keeps pattern order when literal test paths are mixed with negated globs", function()
	local matcher = globsToMatcher({
		"**/ex?mple.test?(.lua|.luau)",
		"**/excluded.test?(.lua|.luau)",
		"!**/private/**",
		"!**/excluded.test?(.lua|.luau)",
		"**/private/included.test?(.lua|.luau)",
	})

	expect(matcher("src/public/example.test")).toBe(true)
	expect(matcher("src/public/excluded.test")).toBe(false)
	expect(matcher("src/private/example.test")).toBe(false)
	expect(matcher("src/private/included.test")).toBe(true)
end)
-- ROBLOX deviation END
