local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-console",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestMessageUtil = {
				sourceKind = "path",
				source = "../jest-message-util",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			JestUtil = {
				sourceKind = "path",
				source = "../jest-util",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
