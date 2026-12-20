local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-runner",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestCircus = {
				sourceKind = "path",
				source = "../jest-circus",
				version = "^" .. root.common.version,
			},
			JestConsole = {
				sourceKind = "path",
				source = "../jest-console",
				version = "^" .. root.common.version,
			},
			JestEnvironment = {
				sourceKind = "path",
				source = "../jest-environment",
				version = "^" .. root.common.version,
			},
			JestRuntime = {
				sourceKind = "path",
				source = "../jest-runtime",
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
			Promise = root.common.dependencies.Promise,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
			Throat = {
				sourceKind = "path",
				source = "../throat",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
