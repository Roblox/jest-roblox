-- ROBLOX upstream: https://github.com/facebook/jest/blob/v28.0.0/packages/jest-circus/src/__mocks__/testUtils.ts
--[[*
 * Copyright (c) Facebook, Inc. and its affiliates. All Rights Reserved.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 ]]

local SrcModule = script.Parent.Parent
local Packages = SrcModule.Parent.Parent
local jest = require(Packages.Dev.JestGlobals).jest
local Array = require(Packages.LuauPolyfill).Array
local createTestEventHandler = require(script.Parent.testEventHandler).default

type Circus = typeof(require(SrcModule))
type Log = (...any) -> ()

-- ROBLOX deviation: define the suite inside an isolated module registry.
local function runTest(defineTests: (Circus, Log) -> ())
	local stdout = {}
	local function log(...: any)
		table.insert(stdout, Array.join({ ... }, " "))
	end

	jest.isolateModules(function()
		-- The module registry is isolated, but Circus stores state and retry options in _G.
		local types = require(SrcModule.types)
		local retryTimes = _G[types.RETRY_TIMES]
		local retryImmediately = _G[types.RETRY_IMMEDIATELY]
		local waitBeforeRetry = _G[types.WAIT_BEFORE_RETRY]
		local logErrorsBeforeRetry = _G[types.LOG_ERRORS_BEFORE_RETRY]

		local ok, err = pcall(function()
			local circus = require(SrcModule)
			require(SrcModule.state).addEventHandler(createTestEventHandler(log))
			defineTests(circus, log)
			require(SrcModule.run).default():expect()
		end)

		_G[types.STATE_SYM] = nil
		_G[types.RETRY_TIMES] = retryTimes
		_G[types.RETRY_IMMEDIATELY] = retryImmediately
		_G[types.WAIT_BEFORE_RETRY] = waitBeforeRetry
		_G[types.LOG_ERRORS_BEFORE_RETRY] = logErrorsBeforeRetry
		if not ok then
			error(err, 0)
		end
	end)

	return { stdout = Array.join(stdout, "\n") }
end

return { runTest = runTest }
