--[[
	* Copyright (c) Roblox Corporation. All rights reserved.
	* Licensed under the MIT License (the "License");
	* you may not use this file except in compliance with the License.
	* You may obtain a copy of the License at
	*
	*     https://opensource.org/licenses/MIT
	*
	* Unless required by applicable law or agreed to in writing, software
	* distributed under the License is distributed on an "AS IS" BASIS,
	* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
	* See the License for the specific language governing permissions and
	* limitations under the License.
]]

-- ROBLOX NOTE: no upstream

local CurrentModule = script.Parent.Parent
local Packages = CurrentModule.Parent

local JestGlobals = require(Packages.Dev.JestGlobals)
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it
local jest = JestGlobals.jest

expect.extend({
	toBeCustom = function()
		return { pass = true }
	end,
})

describe("shares state and matchers with a second copy of expect", function()
	it("after jest.resetModules", function()
		expect.assertions(2)
		local firstCopy = require(Packages.Expect)
		jest.resetModules()
		local secondCopy = require(Packages.Expect) :: any

		expect(secondCopy).never.toBe(firstCopy)
		secondCopy(1).toBeCustom()
	end)

	it("in jest.isolateModules", function()
		expect.assertions(2)
		local copy = require(Packages.Expect)
		local isolatedCopy: any
		jest.isolateModules(function()
			isolatedCopy = require(Packages.Expect)
		end)

		expect(isolatedCopy).never.toBe(copy)
		isolatedCopy(1).toBeCustom()
	end)
end)
