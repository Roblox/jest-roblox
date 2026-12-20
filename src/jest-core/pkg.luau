local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-core",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestConfig = {
				sourceKind = "path",
				source = "../jest-config",
				version = "^" .. root.common.version,
			},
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
			JestReporters = {
				sourceKind = "path",
				source = "../jest-reporters",
				version = "^" .. root.common.version,
			},
			JestRunner = {
				sourceKind = "path",
				source = "../jest-runner",
				version = "^" .. root.common.version,
			},
			JestRuntime = {
				sourceKind = "path",
				source = "../jest-runtime",
				version = "^" .. root.common.version,
			},
			JestSnapshot = {
				sourceKind = "path",
				source = "../jest-snapshot",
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
			Promise = root.common.dependencies.Promise,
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
