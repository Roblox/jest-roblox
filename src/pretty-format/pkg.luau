local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "pretty-format",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			ReactIs = root.common.dependencies.ReactIs,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
			Symbol = root.common.dependencies.Symbol,
		},
		metadata = root.common.metadata,
	},
}
