-- ROBLOX NOTE: no upstream
return function(jest: any)
	jest.mock("./sibling", function()
		return { name = "native mock" }
	end)
	local actual = jest.requireActual("./sibling")
	return actual, function()
		jest.unmock("./sibling")
	end
end
