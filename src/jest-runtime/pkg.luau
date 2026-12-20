local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-runtime",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			Expect = {
				sourceKind = "path",
				source = "../expect",
				version = "^" .. root.common.version,
			},
			JestFakeTimers = {
				sourceKind = "path",
				source = "../jest-fake-timers",
				version = "^" .. root.common.version,
			},
			JestMock = {
				sourceKind = "path",
				source = "../jest-mock",
				version = "^" .. root.common.version,
			},
			JestMockGenv = {
				sourceKind = "path",
				source = "../jest-mock-genv",
				version = "^" .. root.common.version,
			},
			JestSnapshot = {
				sourceKind = "path",
				source = "../jest-snapshot",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			Symbol = root.common.dependencies.Symbol,
		},
		metadata = root.common.metadata,
	},
}
