-- ROBLOX NOTE: no upstream

-- A helper can call a jest object exported by a different test runtime. Track the
-- source of the calling closure across runtimes, including nested functions.
-- The cleanup callback keeps registrations alive for the lifetime of the cache.
local sources = setmetatable({} :: { [string]: { [ModuleScript]: number } }, { __mode = "v" })

local function register(source: string, moduleScript: ModuleScript): () -> ()
	local owners = sources[source] or {}
	sources[source] = owners
	owners[moduleScript] = (owners[moduleScript] or 0) + 1

	return function()
		owners[moduleScript] -= 1
		if owners[moduleScript] == 0 then
			owners[moduleScript] = nil
		end
		if next(owners) == nil then
			sources[source] = nil
		end
	end
end

local function resolve(source: string): ModuleScript?
	local owners = sources[source]
	if not owners then
		return nil
	end
	local first = next(owners)
	if next(owners, first) then
		error('Multiple modules share the source "' .. source .. '". Pass a ModuleScript instead of a string.')
	end
	return first
end

return { register = register, resolve = resolve }
