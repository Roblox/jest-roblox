-- ROBLOX upstream: https://github.com/facebook/jest/blob/v28.0.0/packages/jest-circus/src/__mocks__/testEventHandler.ts
--[[*
 * Copyright (c) Facebook, Inc. and its affiliates. All Rights Reserved.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 ]]

local exports = {}
local CurrentModule = script.Parent
local SrcModule = CurrentModule.Parent
local Packages = SrcModule.Parent.Parent

local CircusModule = require(Packages.JestTypes)
type Circus_EventHandler = CircusModule.Circus_EventHandler

-- ROBLOX deviation: write events to the caller’s test log.
local function createTestEventHandler(log: (...any) -> ()): Circus_EventHandler
	local testEventHandler: Circus_EventHandler
	function testEventHandler(_self, event, state)
		if event.name == "start_describe_definition" or event.name == "finish_describe_definition" then
			log(
				event.name .. ":",
				-- ROBLOX FIXME Luau: Type should be narrowed here to allow for accessing `blockName` property
				(event :: any).blockName
			)
		elseif event.name == "run_describe_start" or event.name == "run_describe_finish" then
			log(event.name .. ":", event.describeBlock.name)
		elseif event.name == "test_start" or event.name == "test_retry" or event.name == "test_done" then
			log(event.name .. ":", event.test.name)
		elseif event.name == "add_test" then
			log(
				event.name .. ":",
				-- ROBLOX FIXME Luau: Type should be narrowed here to allow for accessing `testName` property
				(event :: any).testName
			)
		elseif event.name == "test_fn_start" or event.name == "test_fn_success" or event.name == "test_fn_failure" then
			log(event.name .. ":", event.test.name)
		elseif event.name == "add_hook" then
			log(
				event.name .. ":",
				-- ROBLOX FIXME Luau: Type should be narrowed here to allow for accessing `hookType` property
				(event :: any).hookType
			)
		elseif event.name == "hook_start" or event.name == "hook_success" or event.name == "hook_failure" then
			log(event.name .. ":", event.hook.type)
		else
			log(event.name)
		end

		if event.name == "run_finish" then
			log("")
			log(("unhandledErrors: %d"):format(#state.unhandledErrors))
		end
	end

	return testEventHandler
end

exports.default = createTestEventHandler
return exports
