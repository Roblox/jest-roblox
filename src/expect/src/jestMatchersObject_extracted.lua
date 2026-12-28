-- ROBLOX upstream: https://github.com/facebook/jest/blob/v28.0.0/packages/expect/src/jestMatchersObject.ts
-- ROBLOX NOTE: extracted from jestMatchersObject.lua to avoid circular dependencies
-- /**
--  * Copyright (c) Facebook, Inc. and its affiliates. All Rights Reserved.
--  *
--  * This source code is licensed under the MIT license found in the
--  * LICENSE file in the root directory of this source tree.
--  *
--  */

local CurrentModule = script.Parent

local Types = require(CurrentModule.types)
type MatcherState = Types.MatcherState

-- Global matchers object holds the list of available matchers and
-- the state, that can hold matcher specific values that change over time.
-- ROBLOX deviation START: _G is shared by all test files, so the object is local to this
-- module, which jest-runtime loads once for each test file
-- local JEST_MATCHERS_OBJECT = Symbol.for_("$$jest-matchers-object")
local matchersObject: any = {
	matchers = {},
	state = {
		assertionCalls = 0,
		expectedAssertionsNumber = nil, -- doesn't have significance in Lua but kept for translation
		isExpectingAssertions = false,
		suppressedErrors = {},
	},
}
-- ROBLOX deviation END

--[[
	ROBLOX TODO: add default generic param when possible
	original code:
	export const getState = <State extends MatcherState = MatcherState>(): State =>
]]
local function getState<State>(): State
	return matchersObject.state
end

return {
	matchersObject = matchersObject,
	getState = getState,
}
