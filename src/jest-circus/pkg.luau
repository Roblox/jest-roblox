local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-circus",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			Expect = {
				sourceKind = "path",
				source = "../expect",
				version = "^" .. root.common.version,
			},
			JestEach = {
				sourceKind = "path",
				source = "../jest-each",
				version = "^" .. root.common.version,
			},
			JestEnvironment = {
				sourceKind = "path",
				source = "../jest-environment",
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
			PrettyFormat = {
				sourceKind = "path",
				source = "../pretty-format",
				version = "^" .. root.common.version,
			},
			Promise = root.common.dependencies.Promise,
			RegExp = root.common.dependencies.RegExp,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
			Symbol = root.common.dependencies.Symbol,
			Throat = {
				sourceKind = "path",
				source = "../throat",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
