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
-- ROBLOX NOTE upstream: Added some utilities to support keeping the upstream code consistent

local CurrentModule = script.Parent
local Packages = CurrentModule.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local inspect = LuauPolyfill.util.inspect
local NaN = LuauPolyfill.Number.NaN
type Array<T> = LuauPolyfill.Array<T>

local typesModule = require(CurrentModule.types)
type InspectOptions = typesModule.InspectOptions

local RobloxShared = require(Packages.RobloxShared)
local JSON = RobloxShared.nodeUtils.JSON

function concatRestArgs(restArgs: Array<unknown>)
	local restStr = ""
	if #restArgs > 0 then
		restStr = " " .. table.concat(restArgs, " ")
	end
	return restStr
end

function getFormattedValue(value: unknown, inspectOptions: InspectOptions?)
	return if type(value) == "string" then value else inspect(value, inspectOptions)
end

function format(...)
	return formatter(nil, ...)
end

function formatWithOptions(inspectOptions: InspectOptions, fmt: unknown, ...)
	return formatter(inspectOptions, fmt, ...)
end

-- ROBLOX deviation START: LuauPolyfill.Number has no Number(value) conversion, Number.parseInt or Number.parseFloat; implement the parts util.format uses
local function toString(value: unknown): string
	if typeof(value) == "number" then
		if value == math.huge then
			return "Infinity"
		elseif value == -math.huge then
			return "-Infinity"
		elseif value == 0 then
			return "0"
		end
	end
	return tostring(value)
end

local function parseSign(value: unknown): (string, number)
	local str = toString(value):gsub("^%s+", "")
	local sign = str:sub(1, 1)
	if sign == "-" then
		return str:sub(2), -1
	elseif sign == "+" then
		return str:sub(2), 1
	end
	return str, 1
end

local function parseInt(value: unknown): number
	local str, sign = parseSign(value)
	local digits = str:match("^0[xX](%x+)")
	local result
	if digits ~= nil then
		result = tonumber(digits, 16)
	elseif str:match("^0[xX]") == nil then
		result = tonumber(str:match("^%d+"))
	end
	return if result == nil then NaN else sign * result
end

local function parseFloat(value: unknown): number
	local str, sign = parseSign(value)
	if str:sub(1, 8) == "Infinity" then
		return sign * math.huge
	end
	local mantissa = str:match("^%d+%.?%d*") or str:match("^%.%d+")
	if mantissa == nil then
		return NaN
	end
	local exponent = str:sub(#mantissa + 1):match("^[eE][+-]?%d+") or ""
	return sign * (tonumber(mantissa .. exponent) :: number)
end

local function toNumber(value: unknown): number
	if typeof(value) == "number" then
		return value
	elseif typeof(value) == "boolean" then
		return if value then 1 else 0
	elseif typeof(value) ~= "string" then
		return NaN
	end
	local str = value:match("^%s*(.-)%s*$") :: string
	if str == "" then
		return 0
	elseif str == "Infinity" or str == "+Infinity" then
		return math.huge
	elseif str == "-Infinity" then
		return -math.huge
	end
	local prefix, digits = str:match("^0([xXoObB])(%w+)$")
	if prefix ~= nil then
		local radix = ({ x = 16, o = 8, b = 2 })[prefix:lower()]
		return tonumber(digits, radix) or NaN
	end
	local mantissa = str:gsub("[eE][+-]?%d+$", "", 1)
	if mantissa:match("^[+-]?%d+%.?%d*$") == nil and mantissa:match("^[+-]?%.%d+$") == nil then
		return NaN
	end
	return tonumber(str) or NaN
end
-- ROBLOX deviation END

-- ROBLOX deviation: every encode error prints [Circular]; Node rethrows errors that are not circular
local function tryStringify(value: unknown): string
	local ok, result = pcall(JSON.stringify, value)
	return if ok then result else "[Circular]"
end

local function copyOptions(inspectOptions: InspectOptions?): InspectOptions
	return if inspectOptions then table.clone(inspectOptions) else {}
end

--[[
// Copyright Joyent, Inc. and other Node contributors.
//
// Permission is hereby granted, free of charge, to any person obtaining a
// copy of this software and associated documentation files (the
// "Software"), to deal in the Software without restriction, including
// without limitation the rights to use, copy, modify, merge, publish,
// distribute, sublicense, and/or sell copies of the Software, and to permit
// persons to whom the Software is furnished to do so, subject to the
// following conditions:
//
// The above copyright notice and this permission notice shall be included
// in all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
// OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN
// NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
// DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
// OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE
// USE OR OTHER DEALINGS IN THE SOFTWARE.
]]
-- ROBLOX comment: ported from https://github.com/nodejs/node/blob/v16.15.0/lib/internal/util/inspect.js#L2048-L2172
function formatter(inspectOptions: InspectOptions?, ...: unknown)
	local args = table.pack(...)
	local first = args[1]
	local a = 1
	local str = ""
	local join = ""

	if type(first) == "string" then
		if args.n == 1 then
			return first
		end
		local tempStr
		local lastPos = 0

		local i = 0
		while i < #first - 1 do
			if string.byte(first, i + 1) == 37 then -- '%'
				i += 1
				local nextChar = string.byte(first, i + 1)
				if a ~= args.n then
					local matched = true
					if nextChar == 115 then -- 's'
						a += 1
						-- ROBLOX deviation: inspect with the full inspectOptions; Node uses formatNumber or inspect at depth 0
						tempStr = getFormattedValue(args[a], inspectOptions)
					elseif nextChar == 106 then -- 'j'
						a += 1
						tempStr = tryStringify(args[a])
					elseif nextChar == 100 then -- 'd'
						a += 1
						tempStr = inspect(toNumber(args[a]))
					elseif nextChar == 79 then -- 'O'
						a += 1
						-- ROBLOX deviation: polyfill depth counts the top table, so Node depth N is depth N + 1
						local options = copyOptions(inspectOptions)
						options.depth = (options.depth or 2) + 1
						tempStr = inspect(args[a], options)
					elseif nextChar == 111 then -- 'o'
						a += 1
						-- ROBLOX deviation: showHidden and showProxy have no Luau equivalent; depth is Node depth 4 + 1
						local options = copyOptions(inspectOptions)
						options.depth = 5
						tempStr = inspect(args[a], options)
					elseif nextChar == 105 then -- 'i'
						a += 1
						tempStr = inspect(parseInt(args[a]))
					elseif nextChar == 102 then -- 'f'
						a += 1
						tempStr = inspect(parseFloat(args[a]))
					elseif nextChar == 99 then -- 'c'
						a += 1
						tempStr = ""
					elseif nextChar == 37 then -- '%'
						str ..= first:sub(lastPos + 1, i)
						lastPos = i + 1
						matched = false
					else
						matched = false
					end
					if matched then
						if lastPos ~= i - 1 then
							str ..= first:sub(lastPos + 1, i - 1)
						end
						str ..= tempStr
						lastPos = i + 1
					end
				elseif nextChar == 37 then
					str ..= first:sub(lastPos + 1, i)
					lastPos = i + 1
				end
			end
			i += 1
		end
		if lastPos ~= 0 then
			a += 1
			join = " "
			if lastPos < #first then
				str ..= first:sub(lastPos + 1)
			end
		end
	end

	while a <= args.n do
		str ..= join .. getFormattedValue(args[a], inspectOptions)
		join = " "
		a += 1
	end
	return str
end

return {
	format = format,
	formatWithOptions = formatWithOptions,
	concatRestArgs = concatRestArgs,
}
