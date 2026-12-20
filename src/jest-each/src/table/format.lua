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
-- ROBLOX comment: mostly ported from https://github.com/browserify/node-util/blob/master/util.js; %i, %f, %o and %O from https://github.com/nodejs/node/blob/v16.15.0/lib/internal/util/inspect.js#L2048-L2172
local Packages = script.Parent.Parent.Parent

local LuauPolyfill = require(Packages.LuauPolyfill)
local Number = LuauPolyfill.Number
local NaN = Number.NaN
local inspect = LuauPolyfill.util.inspect

local HttpService = game:GetService("HttpService")

-- ROBLOX deviation START: Number.parseInt and Number.parseFloat are not available, implement the parts util.format uses
local function toString(value: any): string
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

local function parseSign(value: any): (string, number)
	local str = toString(value):gsub("^%s+", "")
	local sign = str:sub(1, 1)
	if sign == "-" then
		return str:sub(2), -1
	elseif sign == "+" then
		return str:sub(2), 1
	end
	return str, 1
end

local function parseInt(value: any): number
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

local function parseFloat(value: any): number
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
-- ROBLOX deviation END

local format = function(...): any
	-- ROBLOX deviation: %c is not supported
	local formatRegExp = "%%[sdjifoO%%]"
	local i = 2
	local args = { ... }
	local f = args[1]
	local len = #args
	local ref = f:gsub(formatRegExp, function(x)
		if x == "%%" then
			return "%"
		end
		if i > len then
			return x
		end
		if x == "%s" then
			local returnValue
			if typeof(args[i]) == "function" then
				returnValue = "Function"
			else
				returnValue = tostring(args[i])
			end
			i = i + 1
			return returnValue
		elseif x == "%d" then
			local returnValue = tonumber(args[i]) or NaN
			i = i + 1
			return tostring(returnValue)
		elseif x == "%i" then
			local returnValue = parseInt(args[i])
			i = i + 1
			return tostring(returnValue)
		elseif x == "%f" then
			local returnValue = parseFloat(args[i])
			i = i + 1
			return tostring(returnValue)
		elseif x == "%O" then
			-- ROBLOX deviation: polyfill depth counts the top table, so Node depth N is depth N + 1
			local returnValue = inspect(args[i], { depth = 3 })
			i = i + 1
			return returnValue
		elseif x == "%o" then
			-- ROBLOX deviation: showHidden and showProxy have no Luau equivalent; depth is Node depth 4 + 1
			local returnValue = inspect(args[i], { depth = 5 })
			i = i + 1
			return returnValue
		elseif x == "%j" then
			local ok, result = pcall(function()
				local returnValue = HttpService:JSONEncode(args[i])
				i = i + 1
				return returnValue
			end)

			if not ok then
				i = i + 1
				return "[Circular]"
			end

			return result
		else
			return x
		end
	end)
	return ref
end
return format
