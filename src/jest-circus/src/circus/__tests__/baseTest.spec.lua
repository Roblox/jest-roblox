-- ROBLOX upstream: https://github.com/facebook/jest/blob/v28.0.0/packages/jest-circus/src/__tests__/baseTest.test.ts
--[[*
 * Copyright (c) Facebook, Inc. and its affiliates. All Rights Reserved.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 ]]

local CurrentModule = script.Parent
local SrcModule = CurrentModule.Parent
local Packages = SrcModule.Parent.Parent
local Error = require(Packages.LuauPolyfill).Error
local runTest = require(script.Parent.Parent.__mocks__.testUtils).runTest

local JestGlobals = require(Packages.Dev.JestGlobals)
local expect = JestGlobals.expect
local test = JestGlobals.test

test("simple test", function()
	local stdout = runTest(function(circus)
		circus.describe("describe", function()
			circus.beforeEach(function() end)
			circus.afterEach(function() end)
			circus.test("one", function() end)
			circus.test("two", function() end)
		end)
	end).stdout
	expect(stdout).toMatchSnapshot()
end)
-- ROBLOX deviation START: see if we can make this work later
-- test("function descriptors", function()
-- test.skip("function descriptors", function()
-- 	-- ROBLOX deviation END
-- 	local stdout = runTest([[
-- 		describe(function describer() end, function()
-- 			test(class One {}, function() end);
-- 		end)
--   	]]).stdout
-- 	expect(stdout).toMatchSnapshot()
-- end)
test("failures", function()
	local stdout = runTest(function(circus)
		circus.describe("describe", function()
			circus.beforeEach(function() end)
			circus.afterEach(function()
				error(Error.new("banana"))
			end)
			circus.test("one", function()
				error(Error.new("kentucky"))
			end)
			circus.test("two", function() end)
		end)
	end).stdout
	expect(stdout).toMatchSnapshot()
end)

test("a definition error does not leak tests or retry settings into the next run", function()
	local types, previousRetries
	expect(function()
		runTest(function(circus)
			types = require(SrcModule.types)
			previousRetries = _G[types.RETRY_TIMES]
			JestGlobals.jest.retryTimes(3)
			circus.test("abandoned", function() end)
			error("definition failed")
		end)
	end).toThrow("definition failed")
	expect(_G[types.STATE_SYM]).toBeNil()
	expect(_G[types.RETRY_TIMES]).toBe(previousRetries)

	local stdout = runTest(function(circus)
		circus.test("fresh", function() end)
	end).stdout
	expect(stdout).never.toContain("abandoned")
	expect(stdout).toContain("test_fn_success: fresh")
end)
