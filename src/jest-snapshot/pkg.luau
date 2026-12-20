local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-snapshot",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestDiff = {
				sourceKind = "path",
				source = "../jest-diff",
				version = "^" .. root.common.version,
			},
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			JestMatcherUtils = {
				sourceKind = "path",
				source = "../jest-matcher-utils",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			PrettyFormat = {
				sourceKind = "path",
				source = "../pretty-format",
				version = "^" .. root.common.version,
			},
			Promise = root.common.dependencies.Promise,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
