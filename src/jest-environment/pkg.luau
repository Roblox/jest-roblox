local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-environment",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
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
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
