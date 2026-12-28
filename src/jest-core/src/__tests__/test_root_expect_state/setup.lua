local Packages = script.Parent.Parent.Parent.Parent
local expect = require(Packages.Dev.JestGlobals).expect

expect.extend({
	toBeFromSetup = function()
		return { pass = true }
	end,
})

return {}
