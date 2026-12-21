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

local CurrentModule = script.Parent
local SrcModule = CurrentModule.Parent
local Packages = SrcModule.Parent.Parent

local JestGlobals = require(Packages.Dev.JestGlobals)
local expect = JestGlobals.expect
local describe = JestGlobals.describe
local it = JestGlobals.it
local beforeEach = JestGlobals.beforeEach
local afterAll = JestGlobals.afterAll
local jest = JestGlobals.jest

local yieldToEngineIfNeeded = require(SrcModule["legacy-code-todo-rewrite"].yieldToEngineIfNeeded)

describe("yieldToEngineIfNeeded", function()
	local now: number
	local delay: any
	local handler

	local function createHandler()
		return yieldToEngineIfNeeded({
			clock = function()
				return now
			end,
			delay = delay,
		})
	end

	local function dispatch(event: { [string]: any }, eventHandler: any?)
		local result = (eventHandler or handler)(nil, event :: any, {} :: any)
		if result ~= nil then
			result:expect()
		end
		return result
	end

	beforeEach(function()
		now = 100
		delay = jest.fn(function(_seconds, callback)
			callback()
		end)
		handler = createHandler()
	end)

	it("does not yield before a second of work", function()
		now = 100.999
		expect(dispatch({ name = "test_done" })).toBeNil()
		expect(delay).never.toHaveBeenCalled()
	end)

	it.each({ "test_done", "test_skip", "test_todo" })("yields on %s after a second of work", function(name)
		now = 101
		expect(dispatch({ name = name })).never.toBeNil()
		expect(delay).toHaveBeenCalledTimes(1)
		expect(delay).toHaveBeenCalledWith(0, expect.any("function"))
	end)

	it.each({ "beforeAll", "afterAll" })("yields after a %s hook", function(hookType)
		for _, name in { "hook_success", "hook_failure" } do
			now += 1
			dispatch({ name = name, hook = { type = hookType } })
		end
		expect(delay).toHaveBeenCalledTimes(2)
	end)

	it.each({ "beforeEach", "afterEach" })("does not yield after a %s hook", function(hookType)
		now = 200
		dispatch({ name = "hook_success", hook = { type = hookType } })
		dispatch({ name = "hook_failure", hook = { type = hookType } })
		expect(delay).never.toHaveBeenCalled()
	end)

	it.each({
		"add_test",
		"start_describe_definition",
		"run_start",
		"test_start",
		"hook_start",
		"test_fn_start",
		"test_fn_success",
		"test_fn_failure",
		"test_retry",
		"run_describe_finish",
		"run_finish",
		"teardown",
	})("does not yield on %s", function(name)
		now = 200
		dispatch({ name = name })
		expect(delay).never.toHaveBeenCalled()
	end)

	it("counts the next second from the end of the yield", function()
		now = 101
		delay.mockImplementation(function(_seconds, callback)
			now = 105
			callback()
		end)
		dispatch({ name = "test_done" })
		now = 105.5
		dispatch({ name = "test_done" })
		expect(delay).toHaveBeenCalledTimes(1)
		now = 106
		dispatch({ name = "test_done" })
		expect(delay).toHaveBeenCalledTimes(2)
	end)

	it("keeps a separate clock for each handler", function()
		now = 100.5
		local other = createHandler()
		now = 101
		dispatch({ name = "test_done" })
		expect(delay).toHaveBeenCalledTimes(1)
		now = 101.2
		dispatch({ name = "test_done" }, other)
		expect(delay).toHaveBeenCalledTimes(1)
		now = 101.5
		dispatch({ name = "test_done" }, other)
		expect(delay).toHaveBeenCalledTimes(2)
	end)
end)

describe("yieldToEngineIfNeeded in a test file", function()
	local deferredThreadRan = false

	afterAll(function()
		expect(deferredThreadRan).toBe(true)
	end)

	it("runs a second of synchronous work", function()
		task.defer(function()
			deferredThreadRan = true
		end)
		local start = os.clock()
		local iterations = 0
		while os.clock() - start < 1 do
			iterations += 1
		end
		expect(iterations).toBeGreaterThan(0)
	end)
end)
