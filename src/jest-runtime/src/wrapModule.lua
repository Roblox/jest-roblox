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
local run = "local __jestRun = function(...) "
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

-- A host may mount the index as JSON alongside the loader. Cache it only for
-- this version of the ModuleScript. The digest must match the live Source.
local index = if script and script.Parent then script.Parent:FindFirstChild("FactoryIndex") else nil
-- Each value stays under Studio's 200,000 byte property limit. Decode
-- only the buckets containing modules actually reached by this runner.
local generated: { [string]: Plans } = {}
local function bucket(key: string): Plans
	local prefix = key:sub(1, 2)
	if not generated[prefix] then
		local value = index and index:FindFirstChild(prefix)
		local plans = {}
		if value and value:IsA("StringValue") then
			local ok, result = pcall(function()
				return game:GetService("HttpService"):JSONDecode(value.Value)
			end)
			if ok and type(result) == "table" then
				plans = result
			end
		end
		generated[prefix] = plans
	end
	return generated[prefix]
end
local hex = {}
for value = 0, 255 do
	hex[string.char(value)] = string.format("%02x", value)
end

local function transform(source: string, start: number, plans: Plans?): (string?, string?)
	local digest = game:GetService("EncodingService"):ComputeStringHash(source, Enum.HashAlgorithm.Sha256)
	local key = if #digest == 32 then digest:gsub(".", hex) else string.lower(digest)
	local plan = (plans or bucket(key))[key]
	if
		plan
		and (
			source:find("__jestEvaluation", 1, true)
			or source:find("getfenv", 1, true)
			or source:find("setfenv", 1, true)
			or source:find("loadstring", 1, true)
			or source:find("loadmodule", 1, true)
		)
	then
		return nil, nil
	end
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
local function wrap(source: string, plans: Plans?, fresh: boolean?): (string, number, number, boolean)
	serial += 1
	local start = bodyStart(source)
	local leading = source:sub(1, start - 1)
	local _, lines = leading:gsub("\n", "")
	local body, checks
	if not fresh and (plans or index) then
		body, checks = transform(source, start, plans)
	end
	local binder = if body then factoryPrefix else prefix
	return leading
		.. (checks or "")
		.. "return {"
		.. serial
		.. binder
		.. (body or source:sub(start))
		.. "\nend return __jestRun end}",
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
