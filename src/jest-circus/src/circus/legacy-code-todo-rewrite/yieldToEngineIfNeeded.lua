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
-- ROBLOX upstream: no upstream

local Packages = script.Parent.Parent.Parent.Parent
local typesModule = require(Packages.JestTypes)
type Circus_Event = typesModule.Circus_Event
type Circus_State = typesModule.Circus_State

local YIELD_INTERVAL_SECONDS = 1

export type Options = {
	clock: (() -> number)?,
	wait: (() -> ())?,
}

local YIELD_EVENTS = {
	hook_failure = true,
	hook_success = true,
	test_done = true,
	test_skip = true,
	test_todo = true,
}

--[[
	Returns an event handler that yields to the engine with `task.wait()` once
	a second of work has passed since the handler was created or last yielded.
	The engine kills a thread that runs too long without yielding, so this lets
	a long synchronous test file finish. It checks only between tests and
	hooks, so it never splits one.
]]
local function createYieldToEngineIfNeeded(options: Options?)
	local clock: () -> number = if options and options.clock then options.clock else os.clock
	local wait: () -> () = if options and options.wait then options.wait else task.wait :: any
	local lastYield = clock()

	return function(_self: any, event: Circus_Event, _state: Circus_State): ()
		if YIELD_EVENTS[event.name] and clock() - lastYield >= YIELD_INTERVAL_SECONDS then
			wait()
			lastYield = clock()
		end
	end
end

return {
	createYieldToEngineIfNeeded = createYieldToEngineIfNeeded,
}
