-- ROBLOX NOTE: no upstream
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
local CurrentModule = script.Parent.Parent
local Packages = CurrentModule.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Error = LuauPolyfill.Error

local Promise = require(Packages.Promise)

local JestGlobals = require(Packages.Dev.JestGlobals)
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it

local jestExpect = require(CurrentModule)

local function stripAnsi(text: string): string
	return (string.gsub(text, "\27%[%d+m", ""))
end

local function failureOf(fn: () -> ()): string
	local ok, err = pcall(fn :: any)
	expect(ok).toBe(false)
	return stripAnsi(if typeof(err) == "table" then tostring(err.message) else tostring(err))
end

local function awaitFailureOf(promise): string
	local ok, err = promise:await()
	expect(ok).toBe(false)
	return stripAnsi(if typeof(err) == "table" then tostring(err.message) else tostring(err))
end

describe("matchers built on access", function()
	it("passes and fails on the plain namespace", function()
		jestExpect(1).toBe(1)
		local message = failureOf(function()
			jestExpect(1).toBe(2)
		end)
		expect(message).toBe("expect(received).toBe(expected) -- Object.is equality\n\nExpected: 2\nReceived: 1")
	end)

	it("passes and fails on the never namespace", function()
		jestExpect(1).never.toBe(2)
		local message = failureOf(function()
			jestExpect(1).never.toBe(1)
		end)
		expect(message).toBe("expect(received).never.toBe(expected) -- Object.is equality\n\nExpected: never 1")
	end)

	it("passes and fails on the resolves namespace", function()
		expect(jestExpect(Promise.resolve(1)).resolves.toBe(1):await()).toBe(true)
		local message = awaitFailureOf(jestExpect(Promise.resolve(1)).resolves.toBe(2))
		expect(message).toBe(
			"expect(received).resolves.toBe(expected) -- Object.is equality\n\nExpected: 2\nReceived: 1"
		)
	end)

	it("passes and fails on the resolves.never namespace", function()
		expect(jestExpect(Promise.resolve(1)).resolves.never.toBe(2):await()).toBe(true)
		local message = awaitFailureOf(jestExpect(Promise.resolve(1)).resolves.never.toBe(1))
		expect(message).toBe(
			"expect(received).resolves.never.toBe(expected) -- Object.is equality\n\nExpected: never 1"
		)
	end)

	it("passes and fails on the rejects namespace", function()
		expect(jestExpect(Promise.reject(1)).rejects.toBe(1):await()).toBe(true)
		local message = awaitFailureOf(jestExpect(Promise.reject(1)).rejects.toBe(2))
		expect(message).toBe(
			"expect(received).rejects.toBe(expected) -- Object.is equality\n\nExpected: 2\nReceived: 1"
		)
	end)

	it("passes and fails on the rejects.never namespace", function()
		expect(jestExpect(Promise.reject(1)).rejects.never.toBe(2):await()).toBe(true)
		local message = awaitFailureOf(jestExpect(Promise.reject(1)).rejects.never.toBe(1))
		expect(message).toBe("expect(received).rejects.never.toBe(expected) -- Object.is equality\n\nExpected: never 1")
	end)

	it("uses the promise form of toThrow under rejects", function()
		jestExpect(Promise.reject(Error.new("boom"))).rejects.toThrow("boom"):expect()
	end)

	it("errors on an unknown matcher name", function()
		expect(function()
			local expectation: any = jestExpect(1)
			expectation.toBeSomethingUnknown(1)
		end).toThrow("attempt to call a nil value")
	end)

	it("builds each matcher once per expectation", function()
		local expectation = jestExpect(1)
		expect(expectation.toBe).toBe(expectation.toBe)
		expect(expectation.never.toBe).toBe(expectation.never.toBe)
	end)

	it("counts matcher calls, not accesses", function()
		local before = jestExpect.getState().assertionCalls
		local expectation = jestExpect(1)
		local _ = expectation.toBe
		local afterAccess = jestExpect.getState().assertionCalls
		expectation.toBe(1)
		local afterCall = jestExpect.getState().assertionCalls
		expect({ afterAccess - before, afterCall - before }).toEqual({ 0, 1 })
	end)

	it("uses a matcher added by extend before expect()", function()
		jestExpect.extend({
			toBeAddedBefore = function(_self, received)
				return {
					pass = received == 1,
					message = function()
						return "added before"
					end,
				}
			end,
		})
		local expectation: any = jestExpect(1)
		expectation.toBeAddedBefore()
	end)

	it("uses a matcher added by extend after expect() and before access", function()
		local expectation: any = jestExpect(1)
		jestExpect.extend({
			toBeAddedAfter = function(_self, received)
				return {
					pass = received == 1,
					message = function()
						return "added after"
					end,
				}
			end,
		})
		expectation.toBeAddedAfter()
		expect(failureOf(function()
			local other: any = jestExpect(2)
			other.toBeAddedAfter()
		end)).toBe("added after")
	end)
end)
