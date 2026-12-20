local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-mock",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			JestMockGenv = {
				sourceKind = "path",
				source = "../jest-mock-genv",
				version = "^" .. root.common.version,
			},
			JestMockRbx = {
				sourceKind = "path",
				source = "../jest-mock-rbx",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			Promise = root.common.dependencies.Promise,
			Symbol = root.common.dependencies.Symbol,
		},
		metadata = root.common.metadata,
	},
}
