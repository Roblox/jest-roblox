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

local Packages = script.Parent.Parent.Parent.Parent
local Promise = require(Packages.Promise)
local typesModule = require(Packages.JestTypes)
type Circus_Event = typesModule.Circus_Event
type Circus_EventHandler = typesModule.Circus_EventHandler
type Circus_State = typesModule.Circus_State

local YIELD_INTERVAL_SECONDS = 1

type Options = {
	clock: (() -> number)?,
	delay: ((seconds: number, callback: () -> ()) -> ())?,
}

local TEST_EVENTS = {
	test_done = true,
	test_skip = true,
	test_todo = true,
}

local FILE_HOOKS = {
	afterAll = true,
	beforeAll = true,
}

local function isYieldPoint(event: Circus_Event): boolean
	if TEST_EVENTS[event.name] then
		return true
	end
	if event.name == "hook_success" or event.name == "hook_failure" then
		return FILE_HOOKS[(event :: any).hook.type] == true
	end
	return false
end

local function yieldToEngineIfNeeded(options: Options?): Circus_EventHandler
	local clock: () -> number = if options and options.clock then options.clock else os.clock
	local delay: (seconds: number, callback: () -> ()) -> () = if options and options.delay
		then options.delay
		else function(seconds, callback)
			task.delay(seconds, callback)
		end
	local lastYield = clock()

	return function(_self: any, event: Circus_Event, _state: Circus_State)
		if not isYieldPoint(event) or clock() - lastYield < YIELD_INTERVAL_SECONDS then
			return
		end
		return Promise.new(function(resolve)
			delay(0, resolve)
		end):andThen(function()
			lastYield = clock()
		end)
	end
end

return yieldToEngineIfNeeded
