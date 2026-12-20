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
local beforeEach = JestGlobals.beforeEach
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it
local jest = JestGlobals.jest

local Promise = require(Packages.Promise)

local mockRunTest = jest.fn()
jest.mock(CurrentModule.runTest, function()
	return mockRunTest
end)

local TestRunner = require(CurrentModule)

local function rejectWith(message: string)
	return Promise.reject({ message = message })
end

local function makeTests(count: number)
	local tests = {}
	for i = 1, count do
		table.insert(tests, { script = i, context = { config = {} } })
	end
	return tests
end

local function makeWatcher(interruptAfter: number?)
	local started = 0
	return {
		isInterrupted = function()
			started += 1
			return interruptAfter ~= nil and started > interruptAfter
		end,
	}
end

local function runInBand(tests, watcher, onStart, onResult, onFailure)
	return TestRunner.new({} :: any)
		:runTests(tests :: any, watcher :: any, onStart, onResult, onFailure, { serial = true })
		:awaitStatus()
end

describe("TestRunner", function()
	describe("in band", function()
		local events: { string }

		local function onStart(test)
			table.insert(events, "start " .. test.script)
			return Promise.resolve()
		end
		local function onResult(test, result)
			table.insert(events, "result " .. test.script .. " " .. tostring(result.id))
			return Promise.resolve()
		end
		local function onFailure(test, err)
			table.insert(events, "failure " .. test.script .. " " .. tostring(err.message))
			return Promise.resolve()
		end

		beforeEach(function()
			events = {}
			mockRunTest.mockReset()
			mockRunTest.mockImplementation(function(path)
				if path == 2 then
					return rejectWith("error 2")
				end
				return Promise.resolve({ id = path })
			end)
		end)

		it("reports each file in order", function()
			local status = runInBand(makeTests(3), makeWatcher(), onStart, onResult, onFailure)

			expect(status).toBe(Promise.Status.Resolved)
			expect(events).toEqual({
				"start 1",
				"result 1 1",
				"start 2",
				"failure 2 error 2",
				"start 3",
				"result 3 3",
			})
		end)

		it("runs without callbacks", function()
			local status = runInBand(makeTests(3), makeWatcher())

			expect(status).toBe(Promise.Status.Resolved)
			expect(mockRunTest).toHaveBeenCalledTimes(3)
		end)

		it("settles many synchronously failing files after a yielding one", function()
			local count = 1000
			mockRunTest.mockImplementation(function(path)
				if path == 1 then
					return Promise.new(function(resolve)
						task.wait()
						resolve({ id = path })
					end)
				end
				return rejectWith("load error")
			end)

			local status, err = runInBand(makeTests(count), makeWatcher(), onStart, onResult, onFailure)

			expect(err).toBeNil()
			expect(status).toBe(Promise.Status.Resolved)
			expect(#events).toBe(2 * count)
			expect(events[2 * count]).toBe("failure " .. count .. " load error")
		end)

		it("passes a rejected onStart to onFailure without running the file", function()
			local status = runInBand(makeTests(2), makeWatcher(), function(test)
				table.insert(events, "start " .. test.script)
				return if test.script == 1 then rejectWith("start error") else Promise.resolve()
			end, onResult, onFailure)

			expect(status).toBe(Promise.Status.Resolved)
			expect(mockRunTest).toHaveBeenCalledTimes(1)
			expect(events).toEqual({ "start 1", "failure 1 start error", "start 2", "failure 2 error 2" })
		end)

		it("passes a rejected onResult to onFailure for the same file", function()
			local status = runInBand(makeTests(3), makeWatcher(), onStart, function(test)
				table.insert(events, "result " .. test.script)
				return if test.script == 1 then rejectWith("result error") else Promise.resolve()
			end, onFailure)

			expect(status).toBe(Promise.Status.Resolved)
			expect(events).toEqual({
				"start 1",
				"result 1",
				"failure 1 result error",
				"start 2",
				"failure 2 error 2",
				"start 3",
				"result 3",
			})
		end)

		it("passes a rejected onFailure to the next file's onFailure without running it", function()
			local status = runInBand(makeTests(3), makeWatcher(), onStart, onResult, function(test, err)
				table.insert(events, "failure " .. test.script .. " " .. tostring(err.message))
				return if test.script == 2 then rejectWith("failure error") else Promise.resolve()
			end)

			expect(status).toBe(Promise.Status.Resolved)
			expect(mockRunTest).toHaveBeenCalledTimes(2)
			expect(events).toEqual({
				"start 1",
				"result 1 1",
				"start 2",
				"failure 2 error 2",
				"failure 3 failure error",
			})
		end)

		it("rejects with the last file's onFailure rejection", function()
			local status, err = runInBand(makeTests(2), makeWatcher(), onStart, onResult, function()
				return rejectWith("failure error")
			end)

			expect(status).toBe(Promise.Status.Rejected)
			expect(err.message).toBe("failure error")
		end)

		it("cancels the files after an interrupt", function()
			local status = runInBand(makeTests(3), makeWatcher(1), onStart, onResult, function(test, err)
				table.insert(events, "failure " .. test.script .. " " .. err.name)
				return Promise.resolve()
			end)

			expect(status).toBe(Promise.Status.Resolved)
			expect(mockRunTest).toHaveBeenCalledTimes(1)
			expect(events).toEqual({ "start 1", "result 1 1", "failure 2 CancelRun", "failure 3 CancelRun" })
		end)
	end)
end)
