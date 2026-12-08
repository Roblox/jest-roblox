local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-util",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			Picomatch = root.common.dependencies.Picomatch,
			Promise = root.common.dependencies.Promise,
			RegExp = root.common.dependencies.RegExp,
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
