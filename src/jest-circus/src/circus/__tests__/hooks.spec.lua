-- ROBLOX upstream: https://github.com/facebook/jest/blob/v28.0.0/packages/jest-circus/src/__tests__/hooks.test.ts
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
local it = JestGlobals.it

it("beforeEach is executed before each test in current/child describe blocks", function()
	local stdout = runTest(function(circus, log)
		circus.describe("describe", function()
			circus.beforeEach(function()
				return log("> describe beforeEach")
			end)
			circus.test("one", function() end)
			circus.test("two", function() end)
			circus.describe("2nd level describe", function()
				circus.beforeEach(function()
					return log("> 2nd level describe beforeEach")
				end)
				circus.test("2nd level test", function() end)

				circus.describe("3rd level describe", function()
					circus.test("3rd level test", function() end)
					circus.test("3rd level test#2", function() end)
				end)
			end)
		end)

		circus.describe("2nd describe", function()
			circus.beforeEach(function()
				log("> 2nd describe beforeEach that throws")
				error(Error.new("alabama"))
			end)
			circus.test("2nd describe test", function() end)
		end)
	end).stdout
	expect(stdout).toMatchSnapshot()
end)

it("multiple before each hooks in one describe are executed in the right order", function()
	local stdout = runTest(function(circus, log)
		circus.describe("describe 1", function()
			circus.beforeEach(function()
				log("before each 1")
			end)
			circus.beforeEach(function()
				log("before each 2")
			end)

			circus.describe("2nd level describe", function()
				circus.test("test", function() end)
			end)
		end)
	end).stdout
	expect(stdout).toMatchSnapshot()
end)

it("beforeAll is exectued correctly", function()
	local stdout = runTest(function(circus, log)
		circus.describe("describe 1", function()
			circus.beforeAll(function()
				return log("> beforeAll 1")
			end)
			circus.test("test 1", function()
				return log("> test 1")
			end)

			circus.describe("2nd level describe", function()
				circus.beforeAll(function()
					return log("> beforeAll 2")
				end)
				circus.test("test 2", function()
					return log("> test 2")
				end)
				circus.test("test 3", function()
					return log("> test 3")
				end)
			end)
		end)
	end).stdout
	expect(stdout).toMatchSnapshot()
end)
