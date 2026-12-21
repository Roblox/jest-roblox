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
local jest = JestGlobals.jest

local createYieldToEngineIfNeeded =
	require(SrcModule["legacy-code-todo-rewrite"].yieldToEngineIfNeeded).createYieldToEngineIfNeeded

describe("yieldToEngineIfNeeded", function()
	local now: number
	local wait
	local handler

	local function dispatch(name: string)
		handler(nil, { name = name } :: any, {} :: any)
	end

	beforeEach(function()
		now = 100
		wait = jest.fn()
		handler = createYieldToEngineIfNeeded({
			clock = function()
				return now
			end,
			wait = wait,
		})
	end)

	it("does not yield before a second of work", function()
		now = 100.999
		dispatch("test_done")
		dispatch("test_done")
		expect(wait).never.toHaveBeenCalled()
	end)

	it.each({ "test_done", "test_skip", "test_todo", "hook_success", "hook_failure" })(
		"yields on %s after a second of work",
		function(name)
			now = 101
			dispatch(name)
			expect(wait).toHaveBeenCalledTimes(1)
		end
	)

	it.each({ "test_start", "test_fn_start", "hook_start", "run_start" })("does not yield on %s", function(name)
		now = 200
		dispatch(name)
		expect(wait).never.toHaveBeenCalled()
	end)

	it("counts the next second from the end of the yield", function()
		now = 101
		wait.mockImplementation(function()
			now = 105
		end)
		dispatch("test_done")
		now = 105.5
		dispatch("test_done")
		expect(wait).toHaveBeenCalledTimes(1)
		now = 106
		dispatch("test_done")
		expect(wait).toHaveBeenCalledTimes(2)
	end)

	it("keeps a separate clock for each handler", function()
		now = 101
		dispatch("test_done")
		local otherWait = jest.fn()
		createYieldToEngineIfNeeded({
			clock = function()
				return now
			end,
			wait = otherWait,
		})(nil, { name = "test_done" } :: any, {} :: any)
		expect(otherWait).never.toHaveBeenCalled()
	end)
end)

describe("yieldToEngineIfNeeded in a test file", function()
	local deferredThreadRan = false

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

	it("lets the engine resume other threads before the next test", function()
		expect(deferredThreadRan).toBe(true)
	end)
end)
