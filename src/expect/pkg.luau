local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-expect",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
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
			JestMessageUtil = {
				sourceKind = "path",
				source = "../jest-message-util",
				version = "^" .. root.common.version,
			},
			JestSnapshot = {
				sourceKind = "path",
				source = "../jest-snapshot",
				version = "^" .. root.common.version,
			},
			JestUtil = {
				sourceKind = "path",
				source = "../jest-util",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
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
