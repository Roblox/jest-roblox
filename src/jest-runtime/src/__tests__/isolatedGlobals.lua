--!nonstrict
--!nolint GlobalUsedAsLocal
-- ROBLOX NOTE: no upstream

-- Deliberately exercise a global rather than a local captured by the exported functions.
-- selene: allow(unscoped_variables)
jestPrivateValue = 0
return {
	owner = script,
	arguments = select("#", ...),
	read = function()
		return jestPrivateValue
	end,
	write = function(value)
		jestPrivateValue = value
	end,
}
