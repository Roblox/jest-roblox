-- ROBLOX NOTE: no upstream

local bindings = {
	"require",
	"script",
	"game",
	"workspace",
	"plugin",
	"Game",
	"Workspace",
	"delay",
	"tick",
	"time",
	"DateTime",
	"os",
	"task",
	"math",
	"print",
	"warn",
}
local bind = ", __jestBind = function(" .. table.concat(bindings, ",") .. ") "
local run = "return { __jestRun = function(...) "
local prefix = bind .. run
local factoryPrefix = bind .. "local __jestEvaluation = table.create(0) " .. run
-- Capturing a fresh token prevents Luau from sharing pure closures between evaluations.
local capture = "if __jestEvaluation == nil then return end; "
local serial = 0

-- Preserve directives even when they follow a license or blank lines.
local function bodyStart(source: string): number
	local cursor = 1
	while true do
		local start = source:find("%S", cursor)
		if not start then
			return #source + 1
		end
		if source:sub(start, start + 1) ~= "--" then
			return start
		end
		local equals = source:match("^%[(=*)%[", start + 2)
		local close = if equals then "]" .. equals .. "]" else "\n"
		local _, last = source:find(close, start + (if equals then #equals + 4 else 2), true)
		if not last then
			return start
		end
		cursor = last + 1
	end
end

export type Plans = { [string]: { globals: { string }, positions: { number } } }

local function transform(source: string, start: number, plans: Plans): (string?, string?)
	local digest = game:GetService("EncodingService"):ComputeStringHash(source, Enum.HashAlgorithm.Sha256)
	if #digest == 32 then
		digest = digest:gsub(".", function(byte)
			return string.format("%02x", string.byte(byte))
		end)
	end
	local plan = plans[string.lower(digest)]
	if type(plan) ~= "table" or type(plan.globals) ~= "table" or type(plan.positions) ~= "table" then
		return nil, nil
	end

	local checks = {}
	local parts = { capture }
	if #plan.globals > 0 then
		for _, name in plan.globals do
			if type(name) ~= "string" or not string.match(name, "^[%a_][%w_]*$") then
				return nil, nil
			end
			table.insert(checks, "if " .. name .. " ~= nil then return false end; ")
		end

		local names = table.concat(plan.globals, ",")
		table.insert(parts, "local " .. names .. "=" .. names .. "; ")
	end

	local cursor = start
	for _, position in plan.positions do
		if type(position) ~= "number" or position < cursor or position > #source + 1 or position % 1 ~= 0 then
			return nil, nil
		end

		table.insert(parts, source:sub(cursor, position - 1))
		table.insert(parts, " " .. capture)
		cursor = position
	end

	table.insert(parts, source:sub(cursor))
	return table.concat(parts), table.concat(checks)
end

-- Studio shares code for identical chunks. A unique constant keeps the
-- source and counters distinct.
local function wrap(source: string, plans: Plans?): (string, number, number, boolean)
	serial += 1
	local start = bodyStart(source)
	local leading = source:sub(1, start - 1)
	local _, lines = leading:gsub("\n", "")
	local body, checks
	if plans then
		body, checks = transform(source, start, plans)
	end
	local binder = if body then factoryPrefix else prefix
	return leading .. (checks or "") .. "return {" .. serial .. binder .. (body or source:sub(start)) .. "\nend} end}",
		lines + 1,
		serial,
		body ~= nil
end

local function write(wrapper: ModuleScript, source: string)
	-- Studio rejects direct Source assignments at 200,000 bytes, including
	-- modules that only cross that boundary after adding the factory.
	if #source < 200000 then
		wrapper.Source = source
	else
		game:GetService("ScriptEditorService"):UpdateSourceAsync(wrapper, function()
			return source
		end)
	end
end

return { bindings = bindings, wrap = wrap, write = write }
