local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-reporters",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestConsole = {
				sourceKind = "path",
				source = "../jest-console",
				version = "^" .. root.common.version,
			},
			JestMessageUtil = {
				sourceKind = "path",
				source = "../jest-message-util",
				version = "^" .. root.common.version,
			},
			JestTestResult = {
				sourceKind = "path",
				source = "../jest-test-result",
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
			Path = {
				sourceKind = "path",
				source = "../path",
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
