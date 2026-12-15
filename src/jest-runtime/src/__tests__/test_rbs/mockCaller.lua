-- ROBLOX NOTE: no upstream
return function(jest: any)
	jest.mock("./sibling", function()
		return { name = "mock" }
	end)
	local mocked = require(script.Parent.sibling)
	local actual = jest.requireActual("./sibling")
	jest.unmock("./sibling")
	return mocked, actual, require(script.Parent.sibling)
end
