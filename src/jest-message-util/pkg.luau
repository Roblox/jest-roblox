local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-message-util",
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
			PrettyFormat = {
				sourceKind = "path",
				source = "../pretty-format",
				version = "^" .. root.common.version,
			},
			RegExp = root.common.dependencies.RegExp,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
