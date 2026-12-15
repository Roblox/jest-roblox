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
local prefix = ", __jestBind = function(" .. table.concat(bindings, ",") .. ") return { __jestRun = function(...) "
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

-- Studio shares code for identical chunks. A unique constant keeps the
-- source and counters distinct. The inner closure has its full local budget.
local function wrap(source: string): (string, number, number)
	serial += 1
	local start = bodyStart(source)
	local leading = source:sub(1, start - 1)
	local _, lines = leading:gsub("\n", "")
	return leading .. "return {" .. serial .. prefix .. source:sub(start) .. "\nend} end}", lines + 1, serial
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
